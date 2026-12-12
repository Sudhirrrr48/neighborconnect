import 'dart:async';
import 'dart:convert';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

typedef DbRow = Map<String, dynamic>;

class DatabaseHelper {
  static Database? database;

  // ================= MULTI-IMAGE SERIALIZATION HELPERS =================
  static String? encodeImagePaths(List<String> paths) {
    final cleaned = paths
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .take(10)
        .toList();
    if (cleaned.isEmpty) return null;
    return jsonEncode(cleaned);
  }

  static List<String> parseImagePaths(dynamic rawImagePath) {
    if (rawImagePath == null) return [];
    final str = rawImagePath.toString().trim();
    if (str.isEmpty) return [];

    if (str.startsWith('[')) {
      try {
        final decoded = jsonDecode(str);
        if (decoded is List) {
          return decoded
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList();
        }
      } catch (_) {}
    }
    return [str];
  }

  // ================= ENSURE SCHEMA COLUMNS =================
  static Future<void> _ensureSchema(Database db) async {
    final cols = await db.rawQuery('PRAGMA table_info(requests)');
    final existing = cols.map((c) => c['name'].toString()).toSet();

    if (!existing.contains('userId')) {
      await db.execute('ALTER TABLE requests ADD COLUMN userId INTEGER');
    }
    if (!existing.contains('acceptedHelperId')) {
      await db
          .execute('ALTER TABLE requests ADD COLUMN acceptedHelperId INTEGER');
    }
    if (!existing.contains('imagePath')) {
      await db.execute('ALTER TABLE requests ADD COLUMN imagePath TEXT');
    }
    if (!existing.contains('imagePublic')) {
      await db.execute(
          'ALTER TABLE requests ADD COLUMN imagePublic INTEGER DEFAULT 1');
    }
    if (!existing.contains('nearbyLocation')) {
      await db.execute('ALTER TABLE requests ADD COLUMN nearbyLocation TEXT');
    }
    if (!existing.contains('isPaid')) {
      await db
          .execute('ALTER TABLE requests ADD COLUMN isPaid INTEGER DEFAULT 0');
    }
    if (!existing.contains('rewardAmount')) {
      await db.execute('ALTER TABLE requests ADD COLUMN rewardAmount TEXT');
    }
  }

  // ================= GET DATABASE =================
  static Future<Database> getDatabase() async {
    if (database != null) {
      return database!;
    }

    String path = join(
      await getDatabasesPath(),
      'neighborconnect.db',
    );

    database = await openDatabase(
      path,
      version: 10,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            email TEXT UNIQUE,
            password TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE requests (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER,
            title TEXT,
            description TEXT,
            category TEXT,
            location TEXT,
            nearbyLocation TEXT,
            type TEXT,
            status TEXT,
            acceptedHelperId INTEGER,
            imagePath TEXT,
            imagePublic INTEGER DEFAULT 1,
            isPaid INTEGER DEFAULT 0,
            rewardAmount TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE help_offers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            requestId INTEGER,
            helperId INTEGER,
            helperName TEXT,
            helperPhone TEXT,
            helperEmail TEXT,
            status TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE notifications (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER,
            requestId INTEGER,
            offerId INTEGER,
            message TEXT,
            isRead INTEGER
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS help_offers (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              requestId INTEGER,
              helperId INTEGER,
              helperName TEXT,
              helperPhone TEXT,
              helperEmail TEXT,
              status TEXT
            )
          ''');

          await db.execute('''
            CREATE TABLE IF NOT EXISTS notifications (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              userId INTEGER,
              requestId INTEGER,
              message TEXT,
              isRead INTEGER
            )
          ''');
        }

        if (oldVersion == 4) {
          try {
            await db.execute(
                'ALTER TABLE help_offers ADD COLUMN helperName TEXT');
          } catch (_) {}

          try {
            await db.execute(
                'ALTER TABLE help_offers ADD COLUMN helperPhone TEXT');
          } catch (_) {}

          try {
            await db.execute(
                'ALTER TABLE help_offers ADD COLUMN helperEmail TEXT');
          } catch (_) {}
        }

        if (oldVersion < 6) {
          try {
            await db.execute(
                'ALTER TABLE notifications ADD COLUMN offerId INTEGER');
          } catch (_) {}
        }

        await _ensureSchema(db);
      },
      onOpen: (db) async {
        await _ensureSchema(db);
      },
    );

    return database!;
  }

  // ================= SAVE REQUEST =================
  static Future<void> saveRequest(int userId,
      String title,
      String description,
      String category,
      String location,
      String type, {
        String? nearbyLocation,
        String? imagePath,
        List<String>? imagePaths,
        bool showImagesBeforeAcceptance = true,
        bool isPaid = false,
        String? rewardAmount,
      }) async {
    final db = await getDatabase();
    await _ensureSchema(db);

    String? storedImages;
    if (imagePaths != null) {
      storedImages = encodeImagePaths(imagePaths);
    } else if (imagePath != null && imagePath
        .trim()
        .isNotEmpty) {
      storedImages = encodeImagePaths([imagePath]);
    }

    await db.insert(
      'requests',
      {
        'userId': userId,
        'title': title,
        'description': description,
        'category': category,
        'location': location,
        'nearbyLocation':
        (nearbyLocation != null && nearbyLocation
            .trim()
            .isNotEmpty)
            ? nearbyLocation.trim()
            : null,
        'type': type,
        'status': 'OPEN',
        'acceptedHelperId': null,
        'imagePath': storedImages,
        'imagePublic': showImagesBeforeAcceptance ? 1 : 0,
        'isPaid': isPaid ? 1 : 0,
        'rewardAmount': (isPaid &&
            rewardAmount != null &&
            rewardAmount
                .trim()
                .isNotEmpty)
            ? rewardAmount.trim()
            : null,
      },
    );
  }

  // ================= GET ALL REQUESTS =================
  static Future<List<DbRow>> getRequests() async {
    final db = await getDatabase();

    return await db.query(
      'requests',
      orderBy: 'id DESC',
    );
  }

  // ================= GET SINGLE REQUEST =================
  static Future<DbRow?> getRequest(int requestId,) async {
    final db = await getDatabase();

    final result = await db.query(
      'requests',
      where: 'id = ?',
      whereArgs: [requestId],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  // ================= SEARCH REQUESTS =================
  static Future<List<DbRow>> searchRequests(String searchText,) async {
    final db = await getDatabase();

    return await db.query(
      'requests',
      where: '''
        title LIKE ?
        OR category LIKE ?
        OR type LIKE ?
        OR nearbyLocation LIKE ?
      ''',
      whereArgs: [
        '%$searchText%',
        '%$searchText%',
        '%$searchText%',
        '%$searchText%',
      ],
      orderBy: 'id DESC',
    );
  }

  // ================= GET USER REQUESTS =================
  static Future<List<DbRow>> getUserRequests(int userId,) async {
    final db = await getDatabase();

    return await db.query(
      'requests',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }

  // ================= SAVE USER =================
  static Future<void> saveUser(String name,
      String email,
      String password,) async {
    final db = await getDatabase();

    await db.insert(
      'users',
      {
        'name': name,
        'email': email,
        'password': password,
      },
    );
  }

  // ================= LOGIN USER =================
  static Future<DbRow?> loginUser(String email,
      String password,) async {
    final db = await getDatabase();

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [
        email,
        password,
      ],
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  // ================= GET USER BY ID =================
  static Future<DbRow?> getUserById(int userId,) async {
    final db = await getDatabase();

    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  // ================= DELETE REQUEST =================
  static Future<void> deleteRequest(int requestId,) async {
    final db = await getDatabase();

    await db.delete(
      'requests',
      where: 'id = ?',
      whereArgs: [requestId],
    );
  }

  // ================= UPDATE REQUEST =================
  static Future<void> updateRequest(int requestId,
      String title,
      String description,
      String location, {
        String? nearbyLocation,
        bool clearNearbyLocation = false,
        String? category,
        List<String>? imagePaths,
        bool? showImagesBeforeAcceptance,
        bool? isPaid,
        String? rewardAmount,
      }) async {
    final db = await getDatabase();
    await _ensureSchema(db);

    final DbRow values = {
      'title': title,
      'description': description,
      'location': location,
    };

    if (clearNearbyLocation) {
      values['nearbyLocation'] = null;
    } else if (nearbyLocation != null) {
      values['nearbyLocation'] =
      nearbyLocation
          .trim()
          .isNotEmpty ? nearbyLocation.trim() : null;
    }

    if (category != null) {
      values['category'] = category;
    }

    if (imagePaths != null) {
      values['imagePath'] = encodeImagePaths(imagePaths);
    }

    if (showImagesBeforeAcceptance != null) {
      values['imagePublic'] = showImagesBeforeAcceptance ? 1 : 0;
    }

    if (isPaid != null) {
      values['isPaid'] = isPaid ? 1 : 0;
      values['rewardAmount'] = (isPaid &&
          rewardAmount != null &&
          rewardAmount
              .trim()
              .isNotEmpty)
          ? rewardAmount.trim()
          : null;
    }

    await db.update(
      'requests',
      values,
      where: 'id = ?',
      whereArgs: [requestId],
    );
  }

  // ================= CREATE HELP OFFER =================
  static Future<int?> createHelpOffer(int requestId,
      int helperId,
      String helperName,
      String helperPhone,
      String helperEmail,) async {
    final db = await getDatabase();

    final existing = await db.query(
      'help_offers',
      where: '''
        requestId = ?
        AND helperId = ?
        AND status = ?
      ''',
      whereArgs: [
        requestId,
        helperId,
        'PENDING',
      ],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      return null;
    }

    final int offerId = await db.insert(
      'help_offers',
      {
        'requestId': requestId,
        'helperId': helperId,
        'helperName': helperName,
        'helperPhone': helperPhone,
        'helperEmail': helperEmail,
        'status': 'PENDING',
      },
    );

    return offerId;
  }

  // ================= CREATE NOTIFICATION =================
  static Future<void> createNotification(int userId,
      int requestId,
      String message, {
        int? offerId,
      }) async {
    final db = await getDatabase();

    await db.insert(
      'notifications',
      {
        'userId': userId,
        'requestId': requestId,
        'offerId': offerId,
        'message': message,
        'isRead': 0,
      },
    );
  }

  // ================= GET USER NOTIFICATIONS =================
  static Future<List<DbRow>> getNotifications(int userId,) async {
    final db = await getDatabase();

    return await db.query(
      'notifications',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }

  // ================= GET UNREAD COUNT =================
  static Future<int> getUnreadNotificationCount(int userId,) async {
    final db = await getDatabase();

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) AS count
      FROM notifications
      WHERE userId = ?
      AND isRead = 0
      ''',
      [userId],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ================= MARK NOTIFICATIONS AS READ =================
  static Future<void> markNotificationsAsRead(int userId,) async {
    final db = await getDatabase();

    await db.update(
      'notifications',
      {
        'isRead': 1,
      },
      where: 'userId = ? AND isRead = 0',
      whereArgs: [userId],
    );
  }

  // ================= GET HELP OFFER =================
  static Future<DbRow?> getHelpOffer(int requestId,) async {
    final db = await getDatabase();

    final result = await db.query(
      'help_offers',
      where: 'requestId = ? AND status = ?',
      whereArgs: [
        requestId,
        'PENDING',
      ],
      orderBy: 'id DESC',
      limit: 1,
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  // ================= GET HELP OFFER BY ID =================
  static Future<DbRow?> getHelpOfferById(int offerId,) async {
    final db = await getDatabase();

    final result = await db.query(
      'help_offers',
      where: 'id = ?',
      whereArgs: [offerId],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  // ================= GET ACCEPTED HELP OFFER =================
  static Future<DbRow?> getAcceptedHelpOffer(int requestId,) async {
    final db = await getDatabase();

    final result = await db.query(
      'help_offers',
      where: 'requestId = ? AND status = ?',
      whereArgs: [
        requestId,
        'ACCEPTED',
      ],
      orderBy: 'id DESC',
      limit: 1,
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  // ================= ACCEPT HELP OFFER =================
  static Future<void> acceptHelpOffer(int offerId,
      int requestId,
      int helperId,) async {
    final db = await getDatabase();

    await db.update(
      'help_offers',
      {
        'status': 'ACCEPTED',
      },
      where: 'id = ?',
      whereArgs: [offerId],
    );

    await db.update(
      'requests',
      {
        'acceptedHelperId': helperId,
        'status': 'ACCEPTED',
      },
      where: 'id = ?',
      whereArgs: [requestId],
    );
  }

  // ================= HELP ACQUIRED =================
  static Future<void> helpAcquired(int offerId,
      int requestId,) async {
    final db = await getDatabase();

    await db.update(
      'help_offers',
      {
        'status': 'HELP_ACQUIRED',
      },
      where: 'id = ?',
      whereArgs: [offerId],
    );

    await db.update(
      'requests',
      {
        'status': 'HELP_ACQUIRED',
      },
      where: 'id = ?',
      whereArgs: [requestId],
    );
  }
}