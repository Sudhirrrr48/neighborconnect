import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../session/user_session.dart';
import 'request_details_screen.dart';

class NotificationsScreen extends StatefulWidget {

  const NotificationsScreen({
    super.key,
  });

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState
    extends State<NotificationsScreen> {

  late Future<List<Map<String, dynamic>>> notifications;

  @override
  void initState() {
    super.initState();

    loadNotifications();
    markNotificationsRead();
  }

  // ================= LOAD NOTIFICATIONS =================

  void loadNotifications() {

    notifications =
        DatabaseHelper.getNotifications(
          UserSession.userId!,
        );
  }

  // ================= MARK AS READ =================

  Future<void> markNotificationsRead() async {

    if (UserSession.userId == null) {
      return;
    }

    await DatabaseHelper.markNotificationsAsRead(
      UserSession.userId!,
    );
  }

  // ================= ACCEPT HELP =================

  Future<void> acceptHelp(
      Map<String, dynamic> notification,
      ) async {

    final int requestId =
    notification['requestId'];

    final int? offerId =
    notification['offerId'];

    if (offerId == null) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'This notification does not contain a help offer.',
          ),
        ),
      );

      return;
    }

    final offer =
    await DatabaseHelper.getHelpOfferById(
      offerId,
    );

    if (offer == null ||
        offer['status'] != 'PENDING') {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'This help offer is no longer pending.',
          ),
        ),
      );

      setState(() {
        loadNotifications();
      });

      return;
    }

    // Accept this specific helper
    await DatabaseHelper.acceptHelpOffer(
      offerId,
      requestId,
      offer['helperId'],
    );

    // Notify the helper
    final String requesterName =
        UserSession.userName ?? 'The requester';

    await DatabaseHelper.createNotification(
      offer['helperId'],
      requestId,
      '$requesterName has accepted your help offer.',
      offerId: offerId,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          'Helper accepted successfully!',
        ),
      ),
    );

    setState(() {
      loadNotifications();
    });
  }

  // ================= HELP ACQUIRED =================

  Future<void> markHelpAcquired(
      Map<String, dynamic> notification,
      ) async {

    final int requestId =
    notification['requestId'];

    final int? offerId =
    notification['offerId'];

    if (offerId == null) {
      return;
    }

    final offer =
    await DatabaseHelper.getHelpOfferById(
      offerId,
    );

    if (offer == null ||
        offer['status'] != 'PENDING') {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'This help offer is no longer pending.',
          ),
        ),
      );

      setState(() {
        loadNotifications();
      });

      return;
    }

    await DatabaseHelper.helpAcquired(
      offerId,
      requestId,
    );

    // Notify helper
    await DatabaseHelper.createNotification(
      offer['helperId'],
      requestId,
      'The requester has marked the help as acquired. '
          'Thank you for offering your help.',
      offerId: offerId,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          'Request marked as Help Acquired.',
        ),
      ),
    );

    setState(() {
      loadNotifications();
    });
  }

  // ================= OPEN REQUEST =================

  Future<void> openRequest(
      Map<String, dynamic> notification,
      ) async {

    final int requestId =
    notification['requestId'];

    final request =
    await DatabaseHelper.getRequest(
      requestId,
    );

    if (request == null) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'This request is no longer available.',
          ),
        ),
      );

      return;
    }

    if (!mounted) return;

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

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor:
      const Color(0xFFF6F7FB),

      appBar: AppBar(
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: FutureBuilder<
          List<Map<String, dynamic>>>(
        future: notifications,

        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {

            return const Center(
              child:
              CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {

            return const Center(
              child: Text(
                'Unable to load notifications.',
              ),
            );
          }

          final data =
              snapshot.data ?? [];

          if (data.isEmpty) {

            return const Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,

                children: [

                  Icon(
                    Icons.notifications_none,
                    size: 70,
                    color: Colors.grey,
                  ),

                  SizedBox(height: 15),

                  Text(
                    'No notifications yet.',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding:
            const EdgeInsets.all(20),

            itemCount: data.length,

            itemBuilder:
                (context, index) {

              final notification =
              data[index];

              return notificationCard(
                notification,
              );
            },
          );
        },
      ),
    );
  }

  // ================= NOTIFICATION CARD =================

  Widget notificationCard(
      Map<String, dynamic> notification,
      ) {

    final int? offerId =
    notification['offerId'];

    final bool isUnread =
        notification['isRead'] == 0;

    return FutureBuilder<
        Map<String, dynamic>?>(
      future: offerId != null
          ? DatabaseHelper.getHelpOfferById(
        offerId,
      )
          : null,

      builder: (context, snapshot) {

        final offer =
            snapshot.data;

        final bool canTakeAction =
            offer != null &&
                offer['status'] == 'PENDING' &&
                notification['userId'] ==
                    UserSession.userId;

        return GestureDetector(

          onTap: () {
            openRequest(notification);
          },

          child: Container(

            margin:
            const EdgeInsets.only(
              bottom: 15,
            ),

            padding:
            const EdgeInsets.all(18),

            decoration: BoxDecoration(
              color: Colors.white,

              borderRadius:
              BorderRadius.circular(
                18,
              ),

              border: isUnread
                  ? Border.all(
                color:
                Colors.indigo.shade100,
                width: 1.5,
              )
                  : null,
            ),

            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                // ================= MESSAGE =================

                Row(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Stack(
                      children: [

                        CircleAvatar(
                          backgroundColor:
                          Colors.indigo.shade50,

                          child: const Icon(
                            Icons
                                .volunteer_activism,
                            color:
                            Colors.indigo,
                          ),
                        ),

                        if (isUnread)

                          Positioned(
                            right: 0,
                            top: 0,

                            child: Container(
                              width: 10,
                              height: 10,

                              decoration:
                              const BoxDecoration(
                                color: Colors.red,
                                shape:
                                BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(width: 15),

                    Expanded(
                      child: Text(
                        notification[
                        'message'] ??
                            'New notification',

                        style:
                        TextStyle(
                          fontSize: 16,

                          fontWeight:
                          isUnread
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                    ),

                    const Icon(
                      Icons
                          .arrow_forward_ios,
                      size: 15,
                      color: Colors.grey,
                    ),
                  ],
                ),

                // ================= HELPER DETAILS =================

                if (offer != null &&
                    offer['status'] ==
                        'PENDING') ...[

                  const SizedBox(height: 18),

                  const Divider(),

                  const SizedBox(height: 10),

                  const Text(
                    'Helper Details',

                    style: TextStyle(
                      fontSize: 17,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  detailRow(
                    Icons.person_outline,
                    offer['helperName'] ??
                        'Unknown',
                  ),

                  detailRow(
                    Icons.phone_outlined,
                    offer['helperPhone'] ??
                        'Not provided',
                  ),

                  detailRow(
                    Icons.email_outlined,
                    offer['helperEmail'] ??
                        'Not provided',
                  ),

                  const SizedBox(height: 15),

                  // ================= ACCEPT =================

                  SizedBox(
                    width:
                    double.infinity,

                    height: 48,

                    child:
                    ElevatedButton.icon(
                      onPressed:
                      canTakeAction
                          ? () {
                        acceptHelp(
                          notification,
                        );
                      }
                          : null,

                      icon:
                      const Icon(
                        Icons.check,
                      ),

                      label:
                      const Text(
                        'ACCEPT',
                        style: TextStyle(
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      style:
                      ElevatedButton
                          .styleFrom(
                        backgroundColor:
                        Colors.indigo,

                        foregroundColor:
                        Colors.white,

                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            12,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ================= HELP ACQUIRED =================

                  SizedBox(
                    width:
                    double.infinity,

                    height: 48,

                    child:
                    OutlinedButton.icon(
                      onPressed:
                      canTakeAction
                          ? () {
                        markHelpAcquired(
                          notification,
                        );
                      }
                          : null,

                      icon:
                      const Icon(
                        Icons.done_all,
                      ),

                      label:
                      const Text(
                        'HELP ACQUIRED',
                        style: TextStyle(
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      style:
                      OutlinedButton
                          .styleFrom(
                        foregroundColor:
                        Colors.indigo,

                        side:
                        const BorderSide(
                          color:
                          Colors.indigo,
                        ),

                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                            12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],

                // ================= OPEN REQUEST HINT =================

                if (offer == null ||
                    offer['status'] !=
                        'PENDING') ...[

                  const SizedBox(height: 12),

                  const Text(
                    'Tap this notification to open the request.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  // ================= DETAIL ROW =================

  Widget detailRow(
      IconData icon,
      String value,
      ) {

    return Padding(
      padding:
      const EdgeInsets.only(
        bottom: 10,
      ),

      child: Row(
        children: [

          Icon(
            icon,
            size: 20,
            color: Colors.indigo,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              value,

              style:
              const TextStyle(
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}