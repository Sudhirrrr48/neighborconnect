import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../session/user_session.dart';
import '../theme/app_theme.dart';
import 'request_details_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List> notifications;

  @override
  void initState() {
    super.initState();
    loadNotifications();
    markNotificationsRead();
  }

  void loadNotifications() {
    notifications = DatabaseHelper.getNotifications(
      UserSession.userId!,
    );
  }

  Future<void> markNotificationsRead() async {
    if (UserSession.userId == null) return;
    await DatabaseHelper.markNotificationsAsRead(
      UserSession.userId!,
    );
  }

  Future<void> acceptHelp(Map<String, dynamic> notification) async {
    final int requestId = notification['requestId'];
    final int? offerId = notification['offerId'];

    if (offerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This notification does not contain a help offer.'),
        ),
      );
      return;
    }

    final offer = await DatabaseHelper.getHelpOfferById(offerId);

    if (offer == null || offer['status'] != 'PENDING') {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This help offer is no longer pending.'),
        ),
      );
      setState(() {
        loadNotifications();
      });
      return;
    }

    await DatabaseHelper.acceptHelpOffer(
      offerId,
      requestId,
      offer['helperId'],
    );

    final String requesterName = UserSession.userName ?? 'The requester';

    await DatabaseHelper.createNotification(
      offer['helperId'],
      requestId,
      '$requesterName has accepted your help offer.',
      offerId: offerId,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Helper accepted successfully!'),
      ),
    );

    setState(() {
      loadNotifications();
    });
  }

  Future<void> markHelpAcquired(Map<String, dynamic> notification) async {
    final int requestId = notification['requestId'];
    final int? offerId = notification['offerId'];

    if (offerId == null) return;

    final offer = await DatabaseHelper.getHelpOfferById(offerId);

    if (offer == null || offer['status'] != 'PENDING') {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This help offer is no longer pending.'),
        ),
      );
      setState(() {
        loadNotifications();
      });
      return;
    }

    await DatabaseHelper.helpAcquired(offerId, requestId);

    await DatabaseHelper.createNotification(
      offer['helperId'],
      requestId,
      'The requester has marked the help as acquired. Thank you for offering your help.',
      offerId: offerId,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Request marked as Help Acquired.'),
      ),
    );

    setState(() {
      loadNotifications();
    });
  }

  Future<void> openRequest(Map<String, dynamic> notification) async {
    final int requestId = notification['requestId'];
    final request = await DatabaseHelper.getRequest(requestId);

    if (request == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This request is no longer available.'),
        ),
      );
      return;
    }

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RequestDetailsScreen(request: request),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppTheme.border, height: 1),
        ),
      ),
      body: FutureBuilder<List>(
      future: notifications,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppTheme.primary,
              strokeWidth: 2.5,
            ),
          );
        }

        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Unable to load notifications.',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          );
        }

        final data = snapshot.data ?? [];

        if (data.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      size: 30,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'All caught up',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'You have no notifications yet. Updates on your requests and help offers will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          itemCount: data.length,
          itemBuilder: (context, index) {
            return notificationCard(data[index]);
          },
        );
      },
      ),
    );
  }

  Widget notificationCard(Map<String, dynamic> notification) {
    final int? offerId = notification['offerId'];
    final bool isUnread = notification['isRead'] == 0;

    return FutureBuilder(
    future: offerId != null ? DatabaseHelper.getHelpOfferById(offerId) : null,
    builder: (context, snapshot) {
    final offer = snapshot.data;

    final bool canTakeAction = offer != null &&
    offer['status'] == 'PENDING' &&
    notification['userId'] == UserSession.userId;

    return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
    color: AppTheme.surface,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: () => openRequest(notification),
    child: Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(14),
    border: Border.all(
    color: isUnread
    ? AppTheme.primary.withOpacity(0.45)
        : AppTheme.border,
    width: isUnread ? 1.4 : 1,
    ),
    ),
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    // ================= MESSAGE HEADER =================
    Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    Stack(
    children: [
    Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
    color: AppTheme.primaryLight,
    borderRadius: BorderRadius.circular(11),
    ),
    child: const Icon(
    Icons.volunteer_activism_outlined,
    color: AppTheme.primary,
    size: 20,
    ),
    ),
    if (isUnread)
    Positioned(
    right: 0,
    top: 0,
    child: Container(
    width: 9,
    height: 9,
    decoration: BoxDecoration(
    color: AppTheme.primary,
    shape: BoxShape.circle,
    border: Border.all(
    color: Colors.white,
    width: 1.5,
    ),
    ),
    ),
    ),
    ],
    ),
    const SizedBox(width: 12),
    Expanded(
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    Text(
    notification['message'] ?? 'New notification',
    style: TextStyle(
    fontSize: 14.5,
    height: 1.4,
    color: AppTheme.textPrimary,
    fontWeight: isUnread
    ? FontWeight.w600
        : FontWeight.w500,
    ),
    ),
    if (offer == null || offer['status'] != 'PENDING') ...[
    const SizedBox(height: 6),
    const Text(
    'Tap to view request details →',
    style: TextStyle(
    color: AppTheme.primary,
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    ),
    ),
    ],
    ],
    ),
    ),
    const SizedBox(width: 6),
    const Icon(
    Icons.chevron_right_rounded,
    size: 20,
    color: AppTheme.textMuted,
    ),
    ],
    ),

    // ================= HELPER DETAILS & ACTIONS =================
    if (offer != null && offer['status'] == 'PENDING') ...[
    const SizedBox(height: 14),
    Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
    color: AppTheme.background,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppTheme.border),
    ),
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    const Text(
    'HELPER CONTACT DETAILS',
    style: TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppTheme.textMuted,
    letterSpacing: 0.6,
    ),
    ),
    const SizedBox(height: 10),
    detailRow(
    Icons.person_outline_rounded,
    offer['helperName'] ?? 'Unknown',
    ),
    detailRow(
    Icons.phone_outlined,
    offer['helperPhone'] ?? 'Not provided',
    ),
    detailRow(
    Icons.mail_outline_rounded,
    offer['helperEmail'] ?? 'Not provided',
    isLast: true,
    ),
    ],
    ),
    ),
    const SizedBox(height: 12),
    Row(
    children: [
    Expanded(
    child: ElevatedButton.icon(
    onPressed: canTakeAction
    ? () => acceptHelp(notification)
        : null,
    style: ElevatedButton.styleFrom(
    minimumSize: const Size(0, 44),
    padding: const EdgeInsets.symmetric(
    horizontal: 12,
    ),
    ),
    icon: const Icon(Icons.check_rounded, size: 18),
    label: const Text(
    'Accept',
    style: TextStyle(fontSize: 13.5),
    ),
    ),
    ),
    const SizedBox(width: 10),
    Expanded(
    child: OutlinedButton.icon(
    onPressed: canTakeAction
    ? () => markHelpAcquired(notification)
        : null,
    style: OutlinedButton.styleFrom(
    minimumSize: const Size(0, 44),
    foregroundColor: AppTheme.primary,
    side: const BorderSide(
    color: AppTheme.primary,
    width: 1.2,
    ),
    padding: const EdgeInsets.symmetric(
    horizontal: 10,
    ),
    ),
    icon: const Icon(Icons.done_all_rounded, size: 18),
    label: const Text(
    'Help Acquired',
    style: TextStyle(fontSize: 13),
    ),
    ),
    ),
    ],
    ),
    ],
    ],
    ),
    ),
    ),
    ),
    );
    },
    );
  }

  Widget detailRow(IconData icon, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        children: [
          Icon(icon, size: 17, color: AppTheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}