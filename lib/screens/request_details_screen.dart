import 'dart:io';

import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../session/user_session.dart';
import 'helper_details_screen.dart';

class RequestDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> request;

  const RequestDetailsScreen({
    super.key,
    required this.request,
  });

  @override
  Widget build(BuildContext context) {

    final bool isNeedHelp =
        request['type'] == 'Need Help';

    final bool isOwner =
        UserSession.userId != null &&
            request['userId'] == UserSession.userId;

    final bool isAcceptedHelper =
        UserSession.userId != null &&
            request['acceptedHelperId'] ==
                UserSession.userId;

    final bool isOpen =
        request['status'] == 'OPEN';

    final String? imagePath =
    request['imagePath'];

    final bool hasImage =
        imagePath != null &&
            imagePath.isNotEmpty;

    final int requestId =
    request['id'];

    return Scaffold(
      backgroundColor:
      const Color(0xFFF6F7FB),

      appBar: AppBar(
        title: const Text(
          'Request Details',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        backgroundColor:
        Colors.indigo,

        foregroundColor:
        Colors.white,
      ),

      body: ListView(
        padding:
        const EdgeInsets.all(20),

        children: [

          // ================= TITLE =================

          Text(
            request['title'] ?? 'No title',

            style: const TextStyle(
              fontSize: 25,
              fontWeight:
              FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          // ================= CATEGORY =================

          Container(
            padding:
            const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),

            decoration:
            BoxDecoration(
              color:
              Colors.indigo.shade50,

              borderRadius:
              BorderRadius.circular(20),
            ),

            child: Row(
              mainAxisSize:
              MainAxisSize.min,

              children: [

                const Icon(
                  Icons.category_outlined,
                  size: 18,
                  color: Colors.indigo,
                ),

                const SizedBox(width: 7),

                Text(
                  request['category'] ??
                      'Other',

                  style:
                  const TextStyle(
                    color: Colors.indigo,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ================= DESCRIPTION =================

          _detailCard(
            title: 'Description',
            icon: Icons.description_outlined,

            child: Text(
              request['description'] ??
                  'No description provided.',

              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ),

          const SizedBox(height: 15),

          // ================= IMAGE =================

          if (hasImage) ...[

            _detailCard(
              title: 'Attached Image',
              icon: Icons.image_outlined,

              child: ClipRRect(
                borderRadius:
                BorderRadius.circular(12),

                child: Image.file(
                  File(imagePath!),

                  width:
                  double.infinity,

                  height: 250,

                  fit: BoxFit.contain,

                  errorBuilder:
                      (
                      context,
                      error,
                      stackTrace,
                      ) {

                    return Container(
                      height: 200,

                      alignment:
                      Alignment.center,

                      decoration:
                      BoxDecoration(
                        color:
                        Colors.grey.shade100,

                        borderRadius:
                        BorderRadius.circular(
                          12,
                        ),
                      ),

                      child: const Column(
                        mainAxisAlignment:
                        MainAxisAlignment.center,

                        children: [

                          Icon(
                            Icons
                                .broken_image_outlined,
                            size: 45,
                            color:
                            Colors.grey,
                          ),

                          SizedBox(
                            height: 10,
                          ),

                          Text(
                            'Image could not be loaded.',
                            style:
                            TextStyle(
                              color:
                              Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 15),
          ],

          // ================= LOCATION =================

          _detailCard(
            title: 'Location',
            icon:
            Icons.location_on_outlined,

            child: Text(
              isOwner ||
                  isAcceptedHelper
                  ? request['location'] ??
                  'No location'
                  : '🔒 Location hidden\n\n'
                  'The location will be available after the requester accepts your help offer.',

              style: TextStyle(
                fontSize: 15,

                height: 1.5,

                color:
                isOwner ||
                    isAcceptedHelper
                    ? Colors.black87
                    : Colors.grey.shade700,
              ),
            ),
          ),

          const SizedBox(height: 15),

          // ================= STATUS =================

          _detailCard(
            title: 'Status',
            icon:
            Icons.info_outline,

            child: Row(
              children: [

                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),

                  decoration:
                  BoxDecoration(
                    color:
                    _getStatusColor(
                      request['status'],
                    ).withOpacity(
                      0.12,
                    ),

                    borderRadius:
                    BorderRadius.circular(
                      20,
                    ),
                  ),

                  child: Text(
                    request['status'] ??
                        'OPEN',

                    style:
                    TextStyle(
                      color:
                      _getStatusColor(
                        request['status'],
                      ),

                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // ================= REQUESTER CONTACT =================
          //
          // Only the accepted helper can see
          // the requester's contact details.

          if (isAcceptedHelper &&
              request['status'] == 'ACCEPTED')

            FutureBuilder<Map<String, dynamic>?>(
              future:
              DatabaseHelper.getUserById(
                request['userId'],
              ),

              builder:
                  (context, snapshot) {

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {

                  return _detailCard(
                    title: 'Requester Contact',
                    icon:
                    Icons.person_outline,

                    child: const Center(
                      child:
                      CircularProgressIndicator(),
                    ),
                  );
                }

                final requester =
                    snapshot.data;

                if (requester == null) {

                  return _detailCard(
                    title: 'Requester Contact',
                    icon:
                    Icons.person_outline,

                    child: const Text(
                      'Requester contact details are unavailable.',
                    ),
                  );
                }

                return _detailCard(
                  title: 'Requester Contact',
                  icon:
                  Icons.person_outline,

                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [

                      _contactRow(
                        Icons.person,
                        'Name',
                        requester['name'] ??
                            'Not available',
                      ),

                      const SizedBox(height: 12),

                      _contactRow(
                        Icons.email_outlined,
                        'Email',
                        requester['email'] ??
                            'Not available',
                      ),

                      const SizedBox(height: 10),

                      Container(
                        padding:
                        const EdgeInsets.all(10),

                        decoration:
                        BoxDecoration(
                          color:
                          Colors.blue.shade50,

                          borderRadius:
                          BorderRadius.circular(
                            10,
                          ),
                        ),

                        child: const Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            Icon(
                              Icons.info_outline,
                              size: 18,
                              color: Colors.blue,
                            ),

                            SizedBox(width: 8),

                            Expanded(
                              child: Text(
                                'Above are the details of Requester.',
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

          // ================= HELPER CONTACT =================
          //
          // The requester can see the accepted
          // helper's contact details.

          if (isOwner &&
              request['status'] == 'ACCEPTED')

            FutureBuilder<Map<String, dynamic>?>(
              future:
              DatabaseHelper.getAcceptedHelpOffer(
                requestId,
              ),

              builder:
                  (context, snapshot) {

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {

                  return _detailCard(
                    title: 'Helper Contact',
                    icon:
                    Icons.volunteer_activism,

                    child: const Center(
                      child:
                      CircularProgressIndicator(),
                    ),
                  );
                }

                final offer =
                    snapshot.data;

                if (offer == null) {

                  return _detailCard(
                    title: 'Helper Contact',
                    icon:
                    Icons.volunteer_activism,

                    child: const Text(
                      'Accepted helper contact details are unavailable.',
                    ),
                  );
                }

                return _detailCard(
                  title: 'Helper Contact',
                  icon:
                  Icons.volunteer_activism,

                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [

                      _contactRow(
                        Icons.person,
                        'Name',
                        offer['helperName'] ??
                            'Not available',
                      ),

                      const SizedBox(height: 12),

                      _contactRow(
                        Icons.phone_outlined,
                        'Phone',
                        offer['helperPhone'] ??
                            'Not available',
                      ),

                      const SizedBox(height: 12),

                      _contactRow(
                        Icons.email_outlined,
                        'Email',
                        offer['helperEmail'] ??
                            'Not available',
                      ),

                      const SizedBox(height: 10),

                      Container(
                        padding:
                        const EdgeInsets.all(10),

                        decoration:
                        BoxDecoration(
                          color:
                          Colors.green.shade50,

                          borderRadius:
                          BorderRadius.circular(
                            10,
                          ),
                        ),

                        child: const Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            Icon(
                              Icons.check_circle_outline,
                              size: 18,
                              color: Colors.green,
                            ),

                            SizedBox(width: 8),

                            Expanded(
                              child: Text(
                                'This helper has been accepted for your request.',
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

          const SizedBox(height: 25),

          // ================= I CAN HELP =================

          if (!isOwner &&
              isNeedHelp &&
              isOpen)

            SizedBox(
              height: 55,

              child:
              ElevatedButton.icon(

                onPressed: () {

                  Navigator.push(
                    context,

                    MaterialPageRoute(
                      builder: (_) =>
                          HelperDetailsScreen(
                            request: request,
                          ),
                    ),
                  );
                },

                icon: const Icon(
                  Icons.volunteer_activism,
                ),

                label: const Text(
                  'I CAN HELP',

                  style: TextStyle(
                    fontSize: 16,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                style:
                ElevatedButton.styleFrom(
                  backgroundColor:
                  Colors.indigo,

                  foregroundColor:
                  Colors.white,

                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(
                      15,
                    ),
                  ),
                ),
              ),
            ),

          // ================= ACCEPTED MESSAGE =================

          if (request['status'] ==
              'ACCEPTED' &&
              isAcceptedHelper)

            Container(
              margin:
              const EdgeInsets.only(
                top: 15,
              ),

              padding:
              const EdgeInsets.all(
                16,
              ),

              decoration:
              BoxDecoration(
                color:
                Colors.green.shade50,

                borderRadius:
                BorderRadius.circular(
                  15,
                ),

                border:
                Border.all(
                  color:
                  Colors.green.shade200,
                ),
              ),

              child: const Row(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  Icon(
                    Icons.check_circle,
                    color: Colors.green,
                  ),

                  SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      'Your help offer was accepted. The requester will contact you shortly.',
                      style: TextStyle(
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // ================= HELP ACQUIRED MESSAGE =================

          if (request['status'] ==
              'HELP_ACQUIRED' &&
              isAcceptedHelper)

            Container(
              margin:
              const EdgeInsets.only(
                top: 15,
              ),

              padding:
              const EdgeInsets.all(
                16,
              ),

              decoration:
              BoxDecoration(
                color:
                Colors.blue.shade50,

                borderRadius:
                BorderRadius.circular(
                  15,
                ),

                border:
                Border.all(
                  color:
                  Colors.blue.shade200,
                ),
              ),

              child: const Row(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  Icon(
                    Icons.handshake,
                    color: Colors.blue,
                  ),

                  SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      'The requester has marked the help as acquired.',
                      style: TextStyle(
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ================= CONTACT ROW =================

  Widget _contactRow(
      IconData icon,
      String label,
      String value,
      ) {

    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,

      children: [

        Icon(
          icon,
          size: 21,
          color: Colors.indigo,
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              Text(
                label,

                style:
                const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight:
                  FontWeight.w500,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                value,

                style:
                const TextStyle(
                  fontSize: 15,
                  fontWeight:
                  FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ================= DETAIL CARD =================

  Widget _detailCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {

    return Container(
      width: double.infinity,

      padding:
      const EdgeInsets.all(16),

      decoration:
      BoxDecoration(
        color: Colors.white,

        borderRadius:
        BorderRadius.circular(16),

        boxShadow: [
          BoxShadow(
            color:
            Colors.black.withOpacity(
              0.04,
            ),

            blurRadius: 8,

            offset:
            const Offset(0, 3),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          Row(
            children: [

              Icon(
                icon,
                color: Colors.indigo,
              ),

              const SizedBox(width: 10),

              Text(
                title,

                style:
                const TextStyle(
                  fontSize: 16,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          child,
        ],
      ),
    );
  }

  // ================= STATUS COLOR =================

  Color _getStatusColor(
      String? status,
      ) {

    switch (status) {

      case 'ACCEPTED':
        return Colors.green;

      case 'HELP_ACQUIRED':
        return Colors.blue;

      case 'CLOSED':
        return Colors.grey;

      default:
        return Colors.orange;
    }
  }
}