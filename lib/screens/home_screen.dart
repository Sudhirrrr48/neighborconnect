import 'package:flutter/material.dart';

import 'post_help_screen.dart';
import 'my_activity_screen.dart';
import 'login_screen.dart';
import 'request_details_screen.dart';
import 'notifications_screen.dart';

import '../session/user_session.dart';
import '../database/database_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late Future<List<Map<String, dynamic>>> requests;

  final searchController = TextEditingController();

  int unreadNotificationCount = 0;

  // ================= ANIMATION =================

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Animation Controller
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Fade Tween: 0.0 -> 1.0
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );

    // Slide Tween: slightly below -> original position
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    // Start animation
    _animationController.forward();

    loadRequests();
    loadUnreadNotificationCount();
  }

  @override
  void dispose() {
    searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void loadRequests() {
    requests = DatabaseHelper.getRequests();
  }

  Future<void> loadUnreadNotificationCount() async {
    if (UserSession.userId == null) {
      return;
    }

    final count =
    await DatabaseHelper.getUnreadNotificationCount(
      UserSession.userId!,
    );

    if (!mounted) return;

    setState(() {
      unreadNotificationCount = count;
    });
  }

  void searchRequests(String text) {
    if (text.isEmpty) {
      setState(() {
        loadRequests();
      });
    } else {
      setState(() {
        requests =
            DatabaseHelper.searchRequests(text);
      });
    }
  }

  void openPostHelp() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PostHelpScreen(),
      ),
    ).then((value) {
      setState(() {
        loadRequests();
      });
    });
  }

  void openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
        const NotificationsScreen(),
      ),
    ).then((_) {
      loadUnreadNotificationCount();
    });
  }

  void openMyActivity() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
        const MyActivityScreen(),
      ),
    );
  }

  void logout() {
    UserSession.userId = null;
    UserSession.userName = null;
    UserSession.userEmail = null;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String userName =
        UserSession.userName ?? 'Neighbor';

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),

      // ================= APP BAR =================

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.indigo,
        elevation: 0,
        surfaceTintColor: Colors.transparent,

        titleSpacing: 20,

        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFE8EAF6),
                borderRadius:
                BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.people_alt_outlined,
                color: Colors.indigo,
                size: 23,
              ),
            ),

            const SizedBox(width: 10),

            const Text(
              'NeighborConnect',
              style: TextStyle(
                color: Colors.indigo,
                fontSize: 19,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),

        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  size: 27,
                ),
                tooltip: 'Notifications',
                onPressed: openNotifications,
              ),

              if (unreadNotificationCount > 0)
                Positioned(
                  right: 8,
                  top: 7,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          IconButton(
            icon: const Icon(
              Icons.logout_rounded,
              size: 23,
            ),
            tooltip: 'Logout',
            onPressed: logout,
          ),

          const SizedBox(width: 8),
        ],
      ),

      // ================= BOTTOM BUTTON =================

      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            20,
            10,
            20,
            10,
          ),
          color: const Color(0xFFF6F7FB),

          child: SizedBox(
            height: 55,

            child: ElevatedButton.icon(
              onPressed: openMyActivity,

              icon: const Icon(
                Icons.person_outline,
              ),

              label: const Text(
                'MY ACTIVITY',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                elevation: 2,

                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ),
      ),

      // ================= BODY =================

      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            loadRequests();
          });

          await loadUnreadNotificationCount();
        },

        child: ListView(
          padding: const EdgeInsets.all(20),

          children: [
            // ================= WELCOME BANNER =================

            FadeTransition(
              opacity: _fadeAnimation,

              child: SlideTransition(
                position: _slideAnimation,

                child: Container(
                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Colors.indigo,
                        Color(0xFF3949AB),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),

                    borderRadius:
                    BorderRadius.circular(22),

                    boxShadow: [
                      BoxShadow(
                        color:
                        Colors.indigo.withOpacity(0.18),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
                      Text(
                        'Hello, $userName 👋',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Let’s make our community\nstronger together.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          height: 1.2,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Ask for help or lend a helping hand.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 22),

            // ================= SEARCH =================

            TextField(
              controller: searchController,
              onChanged: searchRequests,

              decoration: InputDecoration(
                hintText: 'Search requests...',

                prefixIcon: const Icon(
                  Icons.search,
                  color: Colors.indigo,
                ),

                suffixIcon:
                searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(
                    Icons.clear,
                  ),
                  onPressed: () {
                    searchController.clear();
                    searchRequests('');
                    setState(() {});
                  },
                )
                    : null,

                filled: true,
                fillColor: Colors.white,

                contentPadding:
                const EdgeInsets.symmetric(
                  vertical: 16,
                ),

                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 22),

            // ================= NEED HELP =================

            GestureDetector(
              onTap: openPostHelp,

              child: Container(
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Colors.indigo,
                  borderRadius:
                  BorderRadius.circular(20),

                  boxShadow: [
                    BoxShadow(
                      color:
                      Colors.indigo.withOpacity(0.18),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),

                child: const Row(
                  children: [
                    CircleAvatar(
                      radius: 27,
                      backgroundColor:
                      Colors.white24,

                      child: Icon(
                        Icons.handshake_outlined,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),

                    SizedBox(width: 15),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [
                          Text(
                            'Need Help?',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 5),

                          Text(
                            'Ask your neighbors for assistance',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white70,
                      size: 17,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            // ================= COMMUNITY ACTIVITY =================

            Container(
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.circular(20),

                border: Border.all(
                  color: Colors.grey.shade200,
                ),

                boxShadow: [
                  BoxShadow(
                    color:
                    Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,

                        decoration: BoxDecoration(
                          color:
                          const Color(0xFFE8EAF6),
                          borderRadius:
                          BorderRadius.circular(14),
                        ),

                        child: const Icon(
                          Icons.people_alt_outlined,
                          color: Colors.indigo,
                          size: 27,
                        ),
                      ),

                      const SizedBox(width: 14),

                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [
                            Text(
                              'Be a Good Neighbor',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),

                            SizedBox(height: 4),

                            Text(
                              'Small acts of help can make a big difference.',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding:
                    const EdgeInsets.all(14),

                    decoration: BoxDecoration(
                      color:
                      const Color(0xFFF6F7FB),
                      borderRadius:
                      BorderRadius.circular(14),
                    ),

                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor:
                                Colors.indigo.shade100,

                                child: const Icon(
                                  Icons.edit_note,
                                  color: Colors.indigo,
                                  size: 20,
                                ),
                              ),

                              const SizedBox(height: 7),

                              const Text(
                                'Post',
                                style: TextStyle(
                                  fontWeight:
                                  FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Icon(
                          Icons.arrow_forward,
                          color:
                          Colors.grey.shade400,
                          size: 18,
                        ),

                        Expanded(
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor:
                                Colors.indigo.shade100,

                                child: const Icon(
                                  Icons.handshake_outlined,
                                  color: Colors.indigo,
                                  size: 20,
                                ),
                              ),

                              const SizedBox(height: 7),

                              const Text(
                                'Connect',
                                style: TextStyle(
                                  fontWeight:
                                  FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Icon(
                          Icons.arrow_forward,
                          color:
                          Colors.grey.shade400,
                          size: 18,
                        ),

                        Expanded(
                          child: Column(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor:
                                Colors.indigo.shade100,

                                child: const Icon(
                                  Icons.volunteer_activism,
                                  color: Colors.indigo,
                                  size: 20,
                                ),
                              ),

                              const SizedBox(height: 7),

                              const Text(
                                'Help',
                                style: TextStyle(
                                  fontWeight:
                                  FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ================= RECENT REQUESTS HEADER =================

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Recent Requests',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(8),

                  decoration: BoxDecoration(
                    color: const Color(0xFFE8EAF6),
                    borderRadius:
                    BorderRadius.circular(10),
                  ),

                  child: Icon(
                    Icons.people_alt_outlined,
                    color: Colors.indigo.shade400,
                    size: 20,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // ================= REQUEST LIST =================

            FutureBuilder<
                List<Map<String, dynamic>>>(
              future: requests,

              builder:
                  (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding:
                      EdgeInsets.all(20),

                      child:
                      CircularProgressIndicator(),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Container(
                    padding:
                    const EdgeInsets.all(16),

                    decoration:
                    BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                      BorderRadius.circular(15),
                    ),

                    child: const Text(
                      'Unable to load requests.',
                      style: TextStyle(
                        color: Colors.red,
                      ),
                    ),
                  );
                }

                final data =
                    snapshot.data ?? [];

                if (data.isEmpty) {
                  return Container(
                    padding:
                    const EdgeInsets.all(25),

                    decoration:
                    BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                      BorderRadius.circular(18),

                      border: Border.all(
                        color: Colors.grey.shade200,
                      ),
                    ),

                    child: Column(
                      children: [
                        Container(
                          width: 65,
                          height: 65,

                          decoration: BoxDecoration(
                            color:
                            const Color(0xFFF0F1F8),
                            shape: BoxShape.circle,
                          ),

                          child: Icon(
                            Icons.inbox_outlined,
                            size: 34,
                            color:
                            Colors.grey.shade400,
                          ),
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'No matching requests found.',
                          textAlign:
                          TextAlign.center,

                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                            fontWeight:
                            FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          'Community requests will appear here.',
                          textAlign:
                          TextAlign.center,

                          style: TextStyle(
                            color:
                            Colors.grey.shade400,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    ...data.map(
                          (request) =>
                          requestCard(request),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ================= REQUEST CARD =================

  Widget requestCard(
      Map<String, dynamic> request) {
    final bool isOwner =
        UserSession.userId != null &&
            request['userId'] ==
                UserSession.userId;

    final bool isAcceptedHelper =
        UserSession.userId != null &&
            request['acceptedHelperId'] ==
                UserSession.userId;

    final String title =
        request['title'] ?? 'Untitled';

    final String category =
        request['category'] ?? 'Other';

    final String status =
        request['status'] ?? 'OPEN';

    final bool canSeeLocation =
        isOwner || isAcceptedHelper;

    final String location =
        request['location'] ??
            'Unknown location';

    // ================= CATEGORY ICON =================

    IconData categoryIcon;

    switch (category) {
      case 'Household':
        categoryIcon = Icons.home_outlined;
        break;

      case 'Shopping':
        categoryIcon =
            Icons.shopping_bag_outlined;
        break;

      case 'Repair':
        categoryIcon = Icons.build_outlined;
        break;

      case 'Transport':
        categoryIcon =
            Icons.directions_car_outlined;
        break;

      case 'Study Help':
        categoryIcon =
            Icons.menu_book_outlined;
        break;

      case 'Technical Help':
        categoryIcon =
            Icons.computer_outlined;
        break;

      case 'Information':
        categoryIcon =
            Icons.info_outline;
        break;

      case 'Item / Resource':
        categoryIcon =
            Icons.inventory_2_outlined;
        break;

      default:
        categoryIcon =
            Icons.help_outline;
    }

    // ================= STATUS DESIGN =================

    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (status) {
      case 'ACCEPTED':
        statusColor = Colors.blue;
        statusIcon =
            Icons.check_circle_outline;
        statusText = 'ACCEPTED';
        break;

      case 'HELP_ACQUIRED':
        statusColor = Colors.green;
        statusIcon = Icons.task_alt;
        statusText = 'HELP ACQUIRED';
        break;

      default:
        statusColor = Colors.orange;
        statusIcon = Icons.access_time;
        statusText = 'OPEN';
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                RequestDetailsScreen(
                  request: request,
                ),
          ),
        );
      },

      child: Container(
        margin:
        const EdgeInsets.only(bottom: 14),

        padding:
        const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
          BorderRadius.circular(19),

          border: Border.all(
            color: Colors.grey.shade200,
          ),

          boxShadow: [
            BoxShadow(
              color:
              Colors.black.withOpacity(0.035),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Row(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [
            // ================= ICON =================

            Container(
              width: 52,
              height: 52,

              decoration: BoxDecoration(
                color:
                const Color(0xFFE8EAF6),
                borderRadius:
                BorderRadius.circular(15),
              ),

              child: Icon(
                categoryIcon,
                color: Colors.indigo,
                size: 26,
              ),
            ),

            const SizedBox(width: 14),

            // ================= CONTENT =================

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [
                  // TITLE + STATUS

                  Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow:
                          TextOverflow.ellipsis,

                          style: const TextStyle(
                            fontWeight:
                            FontWeight.bold,
                            fontSize: 16,
                            height: 1.25,
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      Container(
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),

                        decoration: BoxDecoration(
                          color: statusColor
                              .withOpacity(0.10),

                          borderRadius:
                          BorderRadius.circular(20),
                        ),

                        child: Row(
                          mainAxisSize:
                          MainAxisSize.min,

                          children: [
                            Icon(
                              statusIcon,
                              color:
                              statusColor,
                              size: 13,
                            ),

                            const SizedBox(width: 4),

                            Text(
                              statusText,
                              style: TextStyle(
                                color:
                                statusColor,
                                fontSize: 9,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 9),

                  // CATEGORY

                  Row(
                    children: [
                      Icon(
                        Icons.category_outlined,
                        color:
                        Colors.grey.shade500,
                        size: 15,
                      ),

                      const SizedBox(width: 5),

                      Expanded(
                        child: Text(
                          category,
                          maxLines: 1,
                          overflow:
                          TextOverflow.ellipsis,

                          style: TextStyle(
                            color:
                            Colors.grey.shade600,
                            fontSize: 12,
                            fontWeight:
                            FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 7),

                  // LOCATION / PRIVACY

                  Row(
                    children: [
                      Icon(
                        canSeeLocation
                            ? Icons.location_on_outlined
                            : Icons.lock_outline,
                        color: canSeeLocation
                            ? Colors.grey.shade600
                            : Colors.orange.shade700,
                        size: 15,
                      ),

                      const SizedBox(width: 5),

                      Expanded(
                        child: Text(
                          canSeeLocation
                              ? location
                              : 'Location hidden for privacy',
                          maxLines: 1,
                          overflow:
                          TextOverflow.ellipsis,

                          style: TextStyle(
                            color: canSeeLocation
                                ? Colors.grey.shade600
                                : Colors.orange.shade700,

                            fontSize: 12,

                            fontWeight: canSeeLocation
                                ? FontWeight.normal
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 7),

            // ================= ARROW =================

            Padding(
              padding:
              const EdgeInsets.only(top: 18),

              child: Icon(
                Icons.chevron_right_rounded,
                size: 24,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}