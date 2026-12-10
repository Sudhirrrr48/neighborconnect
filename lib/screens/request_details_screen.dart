import 'dart:io';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../session/user_session.dart';
import '../theme/app_theme.dart';
import 'helper_details_screen.dart';

class RequestDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> request;

  const RequestDetailsScreen({
    super.key,
    required this.request,
  });

  // ================= DOWNLOAD IMAGE HELPER =================
  Future<void> _downloadImage(BuildContext context, String sourcePath) async {
    try {
      final sourceFile = File(sourcePath);
      if (!await sourceFile.exists()) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Original image file could not be found.'),
          ),
        );
        return;
      }

      // Extract extension or default to .jpg
      final ext = sourcePath.contains('.')
          ? '.${sourcePath.split('.').last}'
          : '.jpg';
      final fileName =
          'NeighborConnect_${DateTime.now().millisecondsSinceEpoch}$ext';

      Directory? targetDir;

      if (Platform.isAndroid) {
        final publicDownloadDir = Directory('/storage/emulated/0/Download');
        if (await publicDownloadDir.exists()) {
          targetDir = publicDownloadDir;
        }
      }

      // Fallback to system temp/documents parent directory if needed
      targetDir ??= Directory.systemTemp;

      final savedPath = '${targetDir.path}/$fileName';
      await sourceFile.copy(savedPath);

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            Platform.isAndroid
                ? 'Image saved to Downloads ($fileName)'
                : 'Image saved: $fileName',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to download image. Please check storage permissions.'),
        ),
      );
    }
  }

  // ================= OPEN FULL SCREEN VIEWER =================
  void _openFullScreenImage(BuildContext context, String imagePath) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenImageViewer(
          imagePath: imagePath,
          onDownload: () => _downloadImage(context, imagePath),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isNeedHelp = request['type'] == 'Need Help';

    final bool isOwner =
        UserSession.userId != null && request['userId'] == UserSession.userId;

    final bool isAcceptedHelper = UserSession.userId != null &&
        request['acceptedHelperId'] == UserSession.userId;

    final bool isOpen = request['status'] == 'OPEN';

    final String? imagePath = request['imagePath'];
    final bool hasImage = imagePath != null && imagePath.isNotEmpty;

    final int requestId = request['id'];
    final String status = request['status'] ?? 'OPEN';

    final statusStyle = _getStatusStyle(status);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Request Details'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppTheme.border, height: 1),
        ),
      ),

      // ================= DOCKED ACTION BAR =================
      bottomNavigationBar: (!isOwner && isNeedHelp && isOpen)
          ? Container(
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
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HelperDetailsScreen(request: request),
                  ),
                );
              },
              icon: const Icon(Icons.volunteer_activism_outlined, size: 20),
              label: const Text('Offer to Help'),
            ),
          ),
        ),
      )
          : null,

      body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
      // ================= HEADER CARD =================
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
          // Category & Status Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.primary.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.category_outlined,
                      size: 14,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      request['category'] ?? 'Other',
                      style: const TextStyle(
                        color: AppTheme.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusStyle.bg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusStyle.label,
                  style: TextStyle(
                    color: statusStyle.fg,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Title
          Text(
            request['title'] ?? 'No title',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              height: 1.25,
              letterSpacing: -0.4,
            ),
          ),

          const SizedBox(height: 16),
          const Divider(height: 1, color: AppTheme.border),
          const SizedBox(height: 14),

          // Description Section
          const Text(
            'DESCRIPTION',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            request['description'] ?? 'No description provided.',
            style: const TextStyle(
              fontSize: 15,
              height: 1.55,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    ),

    const SizedBox(height: 16),

    // ================= ATTACHED IMAGE (TAPPABLE + DOWNLOAD) =================
    if (hasImage) ...[
    _detailCard(
    title: 'Attached Reference',
    icon: Icons.image_outlined,
    trailing: InkWell(
    onTap: () => _downloadImage(context, imagePath),
    borderRadius: BorderRadius.circular(8),
    child: Container(
    padding: const EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 5,
    ),
    decoration: BoxDecoration(
    color: AppTheme.primaryLight,
    borderRadius: BorderRadius.circular(8),
    border: Border.all(
    color: AppTheme.primary.withOpacity(0.25),
    ),
    ),
    child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
    Icon(
    Icons.download_rounded,
    size: 15,
    color: AppTheme.primary,
    ),
    SizedBox(width: 5),
    Text(
    'Download',
    style: TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppTheme.primary,
    ),
    ),
    ],
    ),
    ),
    ),
    child: GestureDetector(
    onTap: () => _openFullScreenImage(context, imagePath),
    child: Stack(
    children: [
    Hero(
    tag: 'request_image_$imagePath',
    child: ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Container(
    color: AppTheme.background,
    child: Image.file(
    File(imagePath),
    width: double.infinity,
    height: 240,
    fit: BoxFit.contain,
    errorBuilder: (context, error, stackTrace) {
    return Container(
    height: 180,
    alignment: Alignment.center,
    decoration: BoxDecoration(
    color: AppTheme.background,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppTheme.border),
    ),
    child: const Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
    Icon(
    Icons.broken_image_outlined,
    size: 36,
    color: AppTheme.textMuted,
    ),
    SizedBox(height: 8),
    Text(
    'Image could not be loaded.',
    style: TextStyle(
    color: AppTheme.textSecondary,
    fontSize: 13,
    ),
    ),
    ],
    ),
    );
    },
    ),
    ),
    ),
    ),
    // Subtle Expand Hint Badge
    Positioned(
    right: 10,
    bottom: 10,
    child: Container(
    padding: const EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 6,
    ),
    decoration: BoxDecoration(
    color: AppTheme.navy.withOpacity(0.8),
    borderRadius: BorderRadius.circular(8),
    ),
    child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
    Icon(
    Icons.fullscreen_rounded,
    color: Colors.white,
    size: 16,
    ),
    SizedBox(width: 4),
    Text(
    'Tap to expand',
    style: TextStyle(
    color: Colors.white,
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    ),
    ),
    ],
    ),
    ),
    ),
    ],
    ),
    ),
    ),
    const SizedBox(height: 16),
    ],

    // ================= LOCATION CARD =================
    _detailCard(
    title: 'Location & Privacy',
    icon: Icons.location_on_outlined,
    child: (isOwner || isAcceptedHelper)
    ? Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    const Icon(
    Icons.place_outlined,
    size: 19,
    color: AppTheme.primary,
    ),
    const SizedBox(width: 8),
    Expanded(
    child: Text(
    request['location'] ?? 'No location',
    style: const TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppTheme.textPrimary,
    height: 1.4,
    ),
    ),
    ),
    ],
    )
        : Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
    color: AppTheme.background,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: AppTheme.border),
    ),
    child: const Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    Icon(
    Icons.lock_outline_rounded,
    size: 19,
    color: AppTheme.warningText,
    ),
    SizedBox(width: 10),
    Expanded(
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    Text(
    'Location protected',
    style: TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w600,
    color: AppTheme.textPrimary,
    ),
    ),
    SizedBox(height: 3),
    Text(
    'Exact location details are shared once the requester accepts your help offer.',
    style: TextStyle(
    fontSize: 13,
    height: 1.4,
    color: AppTheme.textSecondary,
    ),
    ),
    ],
    ),
    ),
    ],
    ),
    ),
    ),

    // ================= REQUESTER CONTACT (FOR ACCEPTED HELPER) =================
    if (isAcceptedHelper && request['status'] == 'ACCEPTED') ...[
    const SizedBox(height: 16),
    FutureBuilder(
    future: DatabaseHelper.getUserById(request['userId']),
    builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
    return _detailCard(
    title: 'Requester Contact',
    icon: Icons.person_outline_rounded,
    child: const Padding(
    padding: EdgeInsets.symmetric(vertical: 16),
    child: Center(
    child: CircularProgressIndicator(
    color: AppTheme.primary,
    strokeWidth: 2.5,
    ),
    ),
    ),
    );
    }

    final requester = snapshot.data;

    if (requester == null) {
    return _detailCard(
    title: 'Requester Contact',
    icon: Icons.person_outline_rounded,
    child: const Text(
    'Requester contact details are unavailable.',
    style: TextStyle(color: AppTheme.textSecondary),
    ),
    );
    }

    return _detailCard(
    title: 'Requester Contact',
    icon: Icons.person_outline_rounded,
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    _contactRow(
    Icons.person_outline_rounded,
    'Full Name',
    requester['name'] ?? 'Not available',
    ),
    const Padding(
    padding: EdgeInsets.symmetric(vertical: 10),
    child: Divider(height: 1, color: AppTheme.border),
    ),
    _contactRow(
    Icons.mail_outline_rounded,
    'Email Address',
    requester['email'] ?? 'Not available',
    ),
    const SizedBox(height: 14),
    Container(
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
    color: AppTheme.infoBg.withOpacity(0.6),
    borderRadius: BorderRadius.circular(10),
    ),
    child: const Row(
    children: [
    Icon(
    Icons.info_outline_rounded,
    size: 17,
    color: AppTheme.infoText,
    ),
    SizedBox(width: 8),
    Expanded(
    child: Text(
    'Contact details unlocked for coordination.',
    style: TextStyle(
    color: AppTheme.infoText,
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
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
    ],

    // ================= HELPER CONTACT (FOR OWNER) =================
    if (isOwner && request['status'] == 'ACCEPTED') ...[
    const SizedBox(height: 16),
    FutureBuilder(
    future: DatabaseHelper.getAcceptedHelpOffer(requestId),
    builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
    return _detailCard(
    title: 'Assigned Helper',
    icon: Icons.volunteer_activism_outlined,
    child: const Padding(
    padding: EdgeInsets.symmetric(vertical: 16),
    child: Center(
    child: CircularProgressIndicator(
    color: AppTheme.primary,
    strokeWidth: 2.5,
    ),
    ),
    ),
    );
    }

    final offer = snapshot.data;

    if (offer == null) {
    return _detailCard(
    title: 'Assigned Helper',
    icon: Icons.volunteer_activism_outlined,
    child: const Text(
    'Accepted helper contact details are unavailable.',
    style: TextStyle(color: AppTheme.textSecondary),
    ),
    );
    }

    return _detailCard(
    title: 'Assigned Helper',
    icon: Icons.volunteer_activism_outlined,
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    _contactRow(
    Icons.person_outline_rounded,
    'Helper Name',
    offer['helperName'] ?? 'Not available',
    ),
    const Padding(
    padding: EdgeInsets.symmetric(vertical: 10),
    child: Divider(height: 1, color: AppTheme.border),
    ),
    _contactRow(
    Icons.phone_outlined,
    'Phone Number',
    offer['helperPhone'] ?? 'Not available',
    ),
    const Padding(
    padding: EdgeInsets.symmetric(vertical: 10),
    child: Divider(height: 1, color: AppTheme.border),
    ),
    _contactRow(
    Icons.mail_outline_rounded,
    'Email Address',
    offer['helperEmail'] ?? 'Not available',
    ),
    const SizedBox(height: 14),
    Container(
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
    color: AppTheme.successBg.withOpacity(0.65),
    borderRadius: BorderRadius.circular(10),
    ),
    child: const Row(
    children: [
    Icon(
    Icons.check_circle_outline_rounded,
    size: 17,
    color: AppTheme.successText,
    ),
    SizedBox(width: 8),
    Expanded(
    child: Text(
    'This neighbor has been accepted for your request.',
    style: TextStyle(
    color: AppTheme.successText,
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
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
    ],

    // ================= STATUS CALLOUTS FOR HELPER =================
    if (request['status'] == 'ACCEPTED' && isAcceptedHelper) ...[
    const SizedBox(height: 16),
    Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
    color: AppTheme.successBg.withOpacity(0.75),
    borderRadius: BorderRadius.circular(14),
    border: Border.all(
    color: AppTheme.successText.withOpacity(0.25),
    ),
    ),
    child: const Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    Icon(
    Icons.check_circle_rounded,
    color: AppTheme.successText,
    size: 20,
    ),
    SizedBox(width: 10),
    Expanded(
    child: Text(
    'Your help offer was accepted. The requester will contact you shortly.',
    style: TextStyle(
    color: AppTheme.successText,
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    height: 1.4,
    ),
    ),
    ),
    ],
    ),
    ),
    ],

    if (request['status'] == 'HELP_ACQUIRED' && isAcceptedHelper) ...[
    const SizedBox(height: 16),
    Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
    color: AppTheme.infoBg.withOpacity(0.75),
    borderRadius: BorderRadius.circular(14),
    border: Border.all(
    color: AppTheme.infoText.withOpacity(0.25),
    ),
    ),
    child: const Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    Icon(
    Icons.task_alt_rounded,
    color: AppTheme.infoText,
    size: 20,
    ),
    SizedBox(width: 10),
    Expanded(
    child: Text(
    'The requester has marked this request as completed. Thank you for helping!',
    style: TextStyle(
    color: AppTheme.infoText,
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    height: 1.4,
    ),
    ),
    ),
    ],
    ),
    ),
    ],
    ],
    ),
    );
    }

  Widget _contactRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppTheme.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.border),
          ),
          child: Icon(icon, size: 18, color: AppTheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailCard({
    required String title,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primary, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  _StatusStyle _getStatusStyle(String? status) {
    switch (status) {
      case 'ACCEPTED':
        return _StatusStyle(
          label: 'Accepted',
          bg: AppTheme.infoBg,
          fg: AppTheme.infoText,
        );
      case 'HELP_ACQUIRED':
        return _StatusStyle(
          label: 'Completed',
          bg: AppTheme.successBg,
          fg: AppTheme.successText,
        );
      case 'CLOSED':
        return _StatusStyle(
          label: 'Closed',
          bg: AppTheme.border,
          fg: AppTheme.textSecondary,
        );
      default:
        return _StatusStyle(
          label: 'Open',
          bg: AppTheme.warningBg,
          fg: AppTheme.warningText,
        );
    }
  }
}

class _StatusStyle {
  final String label;
  final Color bg;
  final Color fg;

  _StatusStyle({
    required this.label,
    required this.bg,
    required this.fg,
  });
}

// ================= FULL SCREEN INTERACTIVE IMAGE VIEWER =================
class _FullScreenImageViewer extends StatelessWidget {
  final String imagePath;
  final VoidCallback onDownload;

  const _FullScreenImageViewer({
    required this.imagePath,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Reference Image',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: onDownload,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text(
                'Download',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 4.5,
          child: Hero(
            tag: 'request_image_$imagePath',
            child: Image.file(
              File(imagePath),
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            'Pinch with two fingers to zoom in or out',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.65),
              fontSize: 12.5,
            ),
          ),
        ),
      ),
    );
  }
}