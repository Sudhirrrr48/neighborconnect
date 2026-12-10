import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../session/user_session.dart';
import '../theme/app_theme.dart';

class HelperDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> request;

  const HelperDetailsScreen({
    super.key,
    required this.request,
  });

  @override
  State<HelperDetailsScreen> createState() => _HelperDetailsScreenState();
}

class _HelperDetailsScreenState extends State<HelperDetailsScreen> {
  final TextEditingController phoneController = TextEditingController();

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  Future<void> submitHelpOffer() async {
    if (phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your phone number'),
        ),
      );
      return;
    }

    final int? offerId = await DatabaseHelper.createHelpOffer(
      widget.request['id'],
      UserSession.userId!,
      UserSession.userName ?? '',
      phoneController.text.trim(),
      UserSession.userEmail ?? '',
    );

    if (offerId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You have already offered to help with this request.',
          ),
        ),
      );
      return;
    }

    final int requesterId = widget.request['userId'];
    final String requestTitle = widget.request['title'] ?? 'your request';
    final String helperName = UserSession.userName ?? 'Someone';

    await DatabaseHelper.createNotification(
      requesterId,
      widget.request['id'],
      '$helperName wants to help with your request "$requestTitle".',
      offerId: offerId,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Help offer sent successfully!'),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Offer Assistance'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppTheme.border, height: 1),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          border: Border(
            top: BorderSide(color: AppTheme.border, width: 1),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: ElevatedButton.icon(
              onPressed: submitHelpOffer,
              icon: const Icon(Icons.handshake_outlined, size: 20),
              label: const Text('Send Help Offer'),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Center(
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppTheme.primary.withOpacity(0.25),
                ),
              ),
              child: const Icon(
                Icons.volunteer_activism_outlined,
                size: 32,
                color: AppTheme.primary,
              ),
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'Confirm your contact details',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              letterSpacing: -0.4,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Your contact information will only be shared if the requester accepts your offer.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Full name',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: TextEditingController(
                    text: UserSession.userName ?? '',
                  ),
                  readOnly: true,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppTheme.textSecondary,
                  ),
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: AppTheme.background,
                    prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'Email address',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: TextEditingController(
                    text: UserSession.userEmail ?? '',
                  ),
                  readOnly: true,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppTheme.textSecondary,
                  ),
                  decoration: const InputDecoration(
                    filled: true,
                    fillColor: AppTheme.background,
                    prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'Phone number',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Enter your contact number',
                    prefixIcon: Icon(Icons.phone_outlined, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}