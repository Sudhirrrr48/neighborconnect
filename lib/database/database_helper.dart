import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {

  static Database? database;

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

      // Database version
      version: 7,

      // ================= CREATE DATABASE =================

      onCreate: (db, version) async {

        // USERS TABLE
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            email TEXT UNIQUE,
            password TEXT
          )
        ''');

        // REQUESTS TABLE
        await db.execute('''
          CREATE TABLE requests (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER,
            title TEXT,
            description TEXT,
            category TEXT,
            location TEXT,
            type TEXT,
            status TEXT,
            acceptedHelperId INTEGER,
            imagePath TEXT
          )
        ''');

        // HELP OFFERS TABLE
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

        // NOTIFICATIONS TABLE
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

        print('Database created!');
      },

      // ================= DATABASE UPGRADE =================

      onUpgrade: (db, oldVersion, newVersion) async {

        // Add userId if upgrading from an older database
        if (oldVersion < 3) {

          try {
            await db.execute('''
              ALTER TABLE requests
              ADD COLUMN userId INTEGER
            ''');
          } catch (e) {
            print('userId already exists.');
          }
        }

        // Add acceptedHelperId
        if (oldVersion < 4) {

          try {
            await db.execute('''
              ALTER TABLE requests
              ADD COLUMN acceptedHelperId INTEGER
            ''');
          } catch (e) {
            print('acceptedHelperId already exists.');
          }
        }

        // Create HELP OFFERS table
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
        }

        // Create NOTIFICATIONS table
        if (oldVersion < 4) {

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

        // If help_offers already existed from version 4,
        // add the helper information columns.
        if (oldVersion == 4) {

          try {
            await db.execute('''
              ALTER TABLE help_offers
              ADD COLUMN helperName TEXT
            ''');
          } catch (e) {
            print('helperName already exists.');
          }

          try {
            await db.execute('''
              ALTER TABLE help_offers
              ADD COLUMN helperPhone TEXT
            ''');
          } catch (e) {
            print('helperPhone already exists.');
          }

          try {
            await db.execute('''
              ALTER TABLE help_offers
              ADD COLUMN helperEmail TEXT
            ''');
          } catch (e) {
            print('helperEmail already exists.');
          }
        }

        // Version 5 → Version 6
        // Add offerId to notifications
        if (oldVersion < 6) {

          try {
            await db.execute('''
              ALTER TABLE notifications
              ADD COLUMN offerId INTEGER
            ''');
          } catch (e) {
            print('offerId already exists.');
          }
        }

        // Version 6 → Version 7
        // Add image support to requests
        if (oldVersion < 7) {

          try {
            await db.execute('''
              ALTER TABLE requests
              ADD COLUMN imagePath TEXT
            ''');
          } catch (e) {
            print('imagePath already exists.');
          }
        }

        print(
          'Database upgraded to version $newVersion',
        );
      },
    );

    return database!;
  }


  // ================= SAVE REQUEST =================

  static Future<void> saveRequest(
      int userId,
      String title,
      String description,
      String category,
      String location,
      String type, {
        String? imagePath,
      }) async {

    final db = await getDatabase();

    await db.insert(
      'requests',
      {
        'userId': userId,
        'title': title,
        'description': description,
        'category': category,
        'location': location,
        'type': type,
        'status': 'OPEN',
        'acceptedHelperId': null,
        'imagePath': imagePath,
      },
    );
  }


  // ================= GET ALL REQUESTS =================

  static Future<List<Map<String, dynamic>>> getRequests() async {

    final db = await getDatabase();

    return await db.query(
      'requests',
      orderBy: 'id DESC',
    );
  }


  // ================= GET SINGLE REQUEST =================

  static Future<Map<String, dynamic>?> getRequest(
      int requestId,
      ) async {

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

  static Future<List<Map<String, dynamic>>> searchRequests(
      String searchText,
      ) async {

    final db = await getDatabase();

    return await db.query(
      'requests',
      where: '''
        title LIKE ?
        OR category LIKE ?
        OR type LIKE ?
      ''',
      whereArgs: [
        '%$searchText%',
        '%$searchText%',
        '%$searchText%',
      ],
      orderBy: 'id DESC',
    );
  }


  // ================= GET USER REQUESTS =================

  static Future<List<Map<String, dynamic>>> getUserRequests(
      int userId,
      ) async {

    final db = await getDatabase();

    return await db.query(
      'requests',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }


  // ================= SAVE USER =================

  static Future<void> saveUser(
      String name,
      String email,
      String password,
      ) async {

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

  static Future<Map<String, dynamic>?> loginUser(
      String email,
      String password,
      ) async {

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

  static Future<Map<String, dynamic>?> getUserById(
      int userId,
      ) async {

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

  static Future<void> deleteRequest(
      int requestId,
      ) async {

    final db = await getDatabase();

    await db.delete(
      'requests',
      where: 'id = ?',
      whereArgs: [requestId],
    );
  }


  // ================= UPDATE REQUEST =================

  static Future<void> updateRequest(
      int requestId,
      String title,
      String description,
      String location,
      ) async {

    final db = await getDatabase();

    await db.update(
      'requests',
      {
        'title': title,
        'description': description,
        'location': location,
      },
      where: 'id = ?',
      whereArgs: [requestId],
    );
  }


  // ================= CREATE HELP OFFER =================

  static Future<int?> createHelpOffer(
      int requestId,
      int helperId,
      String helperName,
      String helperPhone,
      String helperEmail,
      ) async {

    final db = await getDatabase();

    // Check if this helper has already
    // offered help for this request.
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

    // Duplicate offer
    if (existing.isNotEmpty) {
      return null;
    }

    // Insert new offer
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

  static Future<void> createNotification(
      int userId,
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

  static Future<List<Map<String, dynamic>>> getNotifications(
      int userId,
      ) async {

    final db = await getDatabase();

    return await db.query(
      'notifications',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }


  // ================= GET UNREAD COUNT =================

  static Future<int> getUnreadNotificationCount(
      int userId,
      ) async {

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

  static Future<void> markNotificationsAsRead(
      int userId,
      ) async {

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

  static Future<Map<String, dynamic>?> getHelpOffer(
      int requestId,
      ) async {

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

  static Future<Map<String, dynamic>?> getHelpOfferById(
      int offerId,
      ) async {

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

  static Future<Map<String, dynamic>?> getAcceptedHelpOffer(
      int requestId,
      ) async {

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

  static Future<void> acceptHelpOffer(
      int offerId,
      int requestId,
      int helperId,
      ) async {

    final db = await getDatabase();

    // Mark this helper as accepted
    await db.update(
      'help_offers',
      {
        'status': 'ACCEPTED',
      },
      where: 'id = ?',
      whereArgs: [offerId],
    );

    // Store accepted helper and update request status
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

  static Future<void> helpAcquired(
      int offerId,
      int requestId,
      ) async {

    final db = await getDatabase();

    // Mark the help offer as no longer needed
    await db.update(
      'help_offers',
      {
        'status': 'HELP_ACQUIRED',
      },
      where: 'id = ?',
      whereArgs: [offerId],
    );

    // Close the request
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