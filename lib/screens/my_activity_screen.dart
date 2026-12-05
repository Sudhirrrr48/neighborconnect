import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../session/user_session.dart';
import 'edit_request_screen.dart';
import 'request_details_screen.dart';

class MyActivityScreen extends StatefulWidget {
  const MyActivityScreen({super.key});

  @override
  State<MyActivityScreen> createState() => _MyActivityScreenState();
}

class _MyActivityScreenState extends State<MyActivityScreen> {
  late Future<List<Map<String, dynamic>>> requests;

  @override
  void initState() {
    super.initState();
    loadRequests();
  }

  // ================= LOAD USER REQUESTS =================

  void loadRequests() {
    if (UserSession.userId != null) {
      requests = DatabaseHelper.getUserRequests(
        UserSession.userId!,
      );
    } else {
      requests = Future.value([]);
    }
  }

  // ================= DELETE REQUEST =================

  Future<void> deleteRequest(int requestId) async {
    await DatabaseHelper.deleteRequest(requestId);

    setState(() {
      loadRequests();
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Request deleted successfully',
        ),
      ),
    );
  }

  // ================= CONFIRM DELETE =================

  void confirmDelete(int requestId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),

          title: const Row(
            children: [
              Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
              SizedBox(width: 10),
              Text(
                'Delete Request?',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          content: const Text(
            'Are you sure you want to delete this help request? '
                'This action cannot be undone.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'CANCEL',
              ),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                deleteRequest(requestId);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,

                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(10),
                ),
              ),

              child: const Text(
                'DELETE',
              ),
            ),
          ],
        );
      },
    );
  }

  // ================= OPEN EDIT SCREEN =================

  Future<void> editRequest(
      Map<String, dynamic> request,
      ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            EditRequestScreen(
              request: request,
            ),
      ),
    );

    setState(() {
      loadRequests();
    });
  }

  // ================= OPEN REQUEST DETAILS =================

  void openRequestDetails(
      Map<String, dynamic> request,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            RequestDetailsScreen(
              request: request,
            ),
      ),
    );
  }

  // ================= STATUS COLOR =================

  Color getStatusColor(String status) {
    switch (status) {
      case 'ACCEPTED':
        return Colors.blue;

      case 'HELP_ACQUIRED':
        return Colors.green;

      case 'COMPLETED':
        return Colors.green;

      case 'OPEN':
        return Colors.orange;

      default:
        return Colors.grey;
    }
  }

  // ================= STATUS ICON =================

  IconData getStatusIcon(String status) {
    switch (status) {
      case 'ACCEPTED':
        return Icons.person_add_alt_1;

      case 'HELP_ACQUIRED':
        return Icons.check_circle_outline;

      case 'COMPLETED':
        return Icons.check_circle;

      case 'OPEN':
        return Icons.access_time;

      default:
        return Icons.info_outline;
    }
  }

  // ================= CATEGORY ICON =================

  IconData getCategoryIcon(String category) {
    switch (category) {
      case 'Household':
        return Icons.home_outlined;

      case 'Shopping':
        return Icons.shopping_bag_outlined;

      case 'Repair':
        return Icons.build_outlined;

      case 'Transport':
        return Icons.directions_car_outlined;

      case 'Study Help':
        return Icons.menu_book_outlined;

      case 'Technical Help':
        return Icons.computer_outlined;

      case 'Information':
        return Icons.info_outline;

      case 'Item / Resource':
        return Icons.inventory_2_outlined;

      default:
        return Icons.help_outline;
    }
  }

  // ================= CATEGORY COLOR =================

  Color getCategoryBackground(String category) {
    switch (category) {
      case 'Study Help':
        return const Color(0xFFE8EAF6);

      case 'Technical Help':
        return const Color(0xFFE3F2FD);

      case 'Transport':
        return const Color(0xFFE8F5E9);

      case 'Shopping':
        return const Color(0xFFFFF3E0);

      case 'Repair':
        return const Color(0xFFFCE4EC);

      default:
        return const Color(0xFFE8EAF6);
    }
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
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
                Icons.person_outline,
                color: Colors.indigo,
                size: 23,
              ),
            ),

            const SizedBox(width: 10),

            const Text(
              'My Activity',
              style: TextStyle(
                color: Colors.indigo,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),

      // ================= BODY =================

      body: FutureBuilder<
          List<Map<String, dynamic>>>(
        future: requests,

        builder: (context, snapshot) {
          // ================= LOADING =================

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // ================= ERROR =================

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding:
                const EdgeInsets.all(30),

                child: Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,

                  children: [
                    Container(
                      width: 70,
                      height: 70,

                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        shape: BoxShape.circle,
                      ),

                      child: const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 35,
                      ),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'Something went wrong',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 7),

                    const Text(
                      'Unable to load your requests.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final data =
              snapshot.data ?? [];

          // ================= NO REQUESTS =================

          if (data.isEmpty) {
            return Center(
              child: Padding(
                padding:
                const EdgeInsets.all(30),

                child: Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,

                  children: [
                    Container(
                      width: 90,
                      height: 90,

                      decoration: BoxDecoration(
                        color:
                        const Color(0xFFE8EAF6),
                        shape: BoxShape.circle,
                      ),

                      child: const Icon(
                        Icons.inbox_outlined,
                        size: 45,
                        color: Colors.indigo,
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'No Requests Yet',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'You have not posted any help requests yet.\n'
                          'Your requests will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // ================= REQUEST LIST =================

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                loadRequests();
              });

              await requests;
            },

            child: ListView(
              padding:
              const EdgeInsets.fromLTRB(
                20,
                20,
                20,
                30,
              ),

              children: [
                // ================= HEADER =================

                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [
                          Text(
                            'My Requests',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 5),

                          Text(
                            'Manage the help requests you have posted.',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      padding:
                      const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),

                      decoration: BoxDecoration(
                        color:
                        const Color(0xFFE8EAF6),
                        borderRadius:
                        BorderRadius.circular(12),
                      ),

                      child: Column(
                        children: [
                          Text(
                            '${data.length}',
                            style: const TextStyle(
                              color: Colors.indigo,
                              fontSize: 18,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),

                          const Text(
                            'POSTED',
                            style: TextStyle(
                              color: Colors.indigo,
                              fontSize: 8,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // ================= CARDS =================

                ...data.map(
                      (request) {
                    return activityCard(
                      request,
                      request['type'] == 'Need Help'
                          ? Icons.help_outline
                          : Icons.volunteer_activism,
                      request['title'] ??
                          'Untitled',
                      request['status'] ??
                          'OPEN',
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ================= ACTIVITY CARD =================

  Widget activityCard(
      Map<String, dynamic> request,
      IconData icon,
      String title,
      String status,
      ) {
    final String category =
        request['category'] ?? 'Other';

    final String location =
        request['location'] ??
            'No location';

    final Color statusColor =
    getStatusColor(status);

    final IconData categoryIcon =
    getCategoryIcon(category);

    final Color categoryBackground =
    getCategoryBackground(category);

    return GestureDetector(
      onTap: () {
        openRequestDetails(request);
      },

      child: Container(
        margin:
        const EdgeInsets.only(bottom: 15),

        padding:
        const EdgeInsets.all(17),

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
              Colors.black.withOpacity(0.035),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Column(
          children: [
            // ================= TOP =================

            Row(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                // CATEGORY ICON

                Container(
                  width: 54,
                  height: 54,

                  decoration: BoxDecoration(
                    color: categoryBackground,
                    borderRadius:
                    BorderRadius.circular(16),
                  ),

                  child: Icon(
                    categoryIcon,
                    color: Colors.indigo,
                    size: 27,
                  ),
                ),

                const SizedBox(width: 14),

                // TITLE / CATEGORY / LOCATION

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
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
                                fontSize: 16,
                                fontWeight:
                                FontWeight.bold,
                                height: 1.25,
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          Icon(
                            Icons.chevron_right_rounded,
                            color:
                            Colors.grey.shade400,
                            size: 22,
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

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

                      // LOCATION

                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color:
                            Colors.grey.shade500,
                            size: 15,
                          ),

                          const SizedBox(width: 5),

                          Expanded(
                            child: Text(
                              location,
                              maxLines: 1,
                              overflow:
                              TextOverflow.ellipsis,

                              style: TextStyle(
                                color:
                                Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // ================= DIVIDER =================

            Divider(
              height: 1,
              color: Colors.grey.shade200,
            ),

            const SizedBox(height: 12),

            // ================= BOTTOM =================

            Row(
              children: [
                // STATUS

                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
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
                        getStatusIcon(status),
                        size: 15,
                        color: statusColor,
                      ),

                      const SizedBox(width: 5),

                      Text(
                        status.replaceAll(
                          '_',
                          ' ',
                        ),

                        style: TextStyle(
                          color: statusColor,
                          fontWeight:
                          FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // EDIT BUTTON

                Material(
                  color:
                  const Color(0xFFE8EAF6),
                  borderRadius:
                  BorderRadius.circular(10),

                  child: InkWell(
                    borderRadius:
                    BorderRadius.circular(10),

                    onTap: () {
                      editRequest(request);
                    },

                    child: const Padding(
                      padding:
                      EdgeInsets.all(9),

                      child: Icon(
                        Icons.edit_outlined,
                        color: Colors.indigo,
                        size: 19,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // DELETE BUTTON

                Material(
                  color:
                  const Color(0xFFFFEBEE),
                  borderRadius:
                  BorderRadius.circular(10),

                  child: InkWell(
                    borderRadius:
                    BorderRadius.circular(10),

                    onTap: () {
                      confirmDelete(
                        request['id'],
                      );
                    },

                    child: const Padding(
                      padding:
                      EdgeInsets.all(9),

                      child: Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}