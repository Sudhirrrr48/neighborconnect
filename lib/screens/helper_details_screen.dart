import 'package:flutter/material.dart';
import '../session/user_session.dart';
import '../database/database_helper.dart';

class HelperDetailsScreen extends StatefulWidget {

  final Map<String, dynamic> request;

  const HelperDetailsScreen({
    super.key,
    required this.request,
  });

  @override
  State<HelperDetailsScreen> createState() =>
      _HelperDetailsScreenState();
}

class _HelperDetailsScreenState
    extends State<HelperDetailsScreen> {

  final TextEditingController phoneController =
  TextEditingController();

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  // ================= SUBMIT HELP OFFER =================

  Future<void> submitHelpOffer() async {

    if (phoneController.text.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter your phone number',
          ),
        ),
      );

      return;
    }

    // ================= SAVE HELP OFFER =================

    final int? offerId =
    await DatabaseHelper.createHelpOffer(
      widget.request['id'],
      UserSession.userId!,
      UserSession.userName ?? '',
      phoneController.text.trim(),
      UserSession.userEmail ?? '',
    );

    // ================= DUPLICATE CHECK =================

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

    // ================= CREATE NOTIFICATION =================

    final int requesterId =
    widget.request['userId'];

    final String requestTitle =
        widget.request['title'] ??
            'your request';

    final String helperName =
        UserSession.userName ??
            'Someone';

    await DatabaseHelper.createNotification(
      requesterId,
      widget.request['id'],
      '$helperName wants to help with your request "$requestTitle".',
      offerId: offerId,
    );

    // ================= SUCCESS =================

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Help offer sent successfully!',
        ),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),

      appBar: AppBar(
        title: const Text(
          'I Can Help',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [

          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.indigo.shade50,

            child: const Icon(
              Icons.volunteer_activism,
              size: 45,
              color: Colors.indigo,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Offer Your Help',
            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            'Enter your details so the requester '
                'can contact you if they accept your help.',
            textAlign: TextAlign.center,

            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 25),

          // ================= NAME =================

          TextField(
            controller: TextEditingController(
              text: UserSession.userName ?? '',
            ),
            readOnly: true,

            decoration: InputDecoration(
              labelText: 'Full Name',

              prefixIcon: const Icon(
                Icons.person_outline,
              ),

              filled: true,
              fillColor: Colors.white,

              border: OutlineInputBorder(
                borderRadius:
                BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 15),

          // ================= EMAIL =================

          TextField(
            controller: TextEditingController(
              text: UserSession.userEmail ?? '',
            ),
            readOnly: true,

            decoration: InputDecoration(
              labelText: 'Email',

              prefixIcon: const Icon(
                Icons.email_outlined,
              ),

              filled: true,
              fillColor: Colors.white,

              border: OutlineInputBorder(
                borderRadius:
                BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 15),

          // ================= PHONE =================

          TextField(
            controller: phoneController,

            keyboardType:
            TextInputType.phone,

            decoration: InputDecoration(
              labelText: 'Phone Number',
              hintText: 'Enter your phone number',

              prefixIcon: const Icon(
                Icons.phone_outlined,
              ),

              filled: true,
              fillColor: Colors.white,

              border: OutlineInputBorder(
                borderRadius:
                BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 30),

          // ================= SUBMIT =================

          SizedBox(
            height: 55,

            child: ElevatedButton.icon(
              onPressed: submitHelpOffer,

              icon: const Icon(
                Icons.handshake,
              ),

              label: const Text(
                'SUBMIT HELP OFFER',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,

                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}