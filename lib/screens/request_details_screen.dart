import 'dart:io';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../session/user_session.dart';
import '../theme/app_theme.dart';
import 'helper_details_screen.dart';

class RequestDetailsScreen extends StatefulWidget {
  final DbRow request;

  const RequestDetailsScreen({
    super.key,
    required this.request,
  });

  @override
  State<RequestDetailsScreen> createState() => _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends State<RequestDetailsScreen> {
  final PageController _pageController = PageController();
  int _currentImageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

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
          content:
          Text('Unable to download image. Please check storage permissions.'),
        ),
      );
    }
  }

  // ================= OPEN SWIPEABLE FULL SCREEN VIEWER =================
  void _openFullScreenGallery(
      BuildContext context,
      List<String> imagePaths,
      int initialIndex,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenImageGalleryViewer(
          imagePaths: imagePaths,
          initialIndex: initialIndex,
          onDownload: (path) => _downloadImage(context, path),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final bool isNeedHelp = request['type'] == 'Need Help';

    final bool isOwner =
        UserSession.userId != null && request['userId'] == UserSession.userId;

    final bool isAcceptedHelper = UserSession.userId != null &&
        request['acceptedHelperId'] == UserSession.userId;

    final bool isOpen = request['status'] == 'OPEN';

    final List<String> imagePaths =
    DatabaseHelper.parseImagePaths(request['imagePath']);
    final bool hasImages = imagePaths.isNotEmpty;

    final rawImagePublic = request['imagePublic'];
    final bool isImagePublic =
        rawImagePublic == null || rawImagePublic == 1 || rawImagePublic == true;
    final bool canSeeImages = isImagePublic || isOwner || isAcceptedHelper;

    final rawIsPaid = request['isPaid'];
    final bool isPaid = rawIsPaid == 1 || rawIsPaid == true;
    final String rewardAmount = (request['rewardAmount'] ?? '').toString().trim();

    final String exactLocation = (request['location'] ?? '').toString().trim();
    final String nearbyLocation =
    (request['nearbyLocation'] ?? '').toString().trim();
    final bool isRemoteRequest =
        exactLocation.startsWith('Remote') || exactLocation.isEmpty;

    final int safeIndex = imagePaths.isEmpty
        ? 0
        : _currentImageIndex.clamp(0, imagePaths.length - 1);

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

          // ================= HELPER REWARD CARD (VISIBLE TO ALL) =================
          _detailCard(
            title: 'Helper Reward',
            icon: Icons.payments_outlined,
            trailing: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: isPaid ? AppTheme.successBg : AppTheme.infoBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isPaid ? 'Paid' : 'Voluntary',
                style: TextStyle(
                  color: isPaid ? AppTheme.successText : AppTheme.infoText,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            child: isPaid
                ? Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.successBg.withOpacity(0.55),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.successText.withOpacity(0.25),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.currency_rupee_rounded,
                    size: 22,
                    color: AppTheme.successText,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '₹$rewardAmount Reward Offered',
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.successText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'The requester is offering this reward upon helping with the request.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
                : const Row(
              children: [
                Icon(
                  Icons.volunteer_activism_outlined,
                  size: 19,
                  color: AppTheme.primary,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Community / Voluntary Help (No monetary payment attached)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ================= ATTACHED IMAGES (PUBLIC OR UNLOCKED) =================
          if (hasImages && canSeeImages) ...[
            _detailCard(
              title: imagePaths.length > 1
                  ? 'Attached Images (${safeIndex + 1}/${imagePaths.length})'
                  : 'Attached Reference',
              icon: Icons.collections_outlined,
              trailing: InkWell(
                onTap: () => _downloadImage(context, imagePaths[safeIndex]),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isOwner && !isImagePublic) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.warningBg.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 15,
                            color: AppTheme.warningText,
                          ),
                          SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              'Private images — only visible after you accept a helper.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.warningText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 245,
                      width: double.infinity,
                      color: AppTheme.background,
                      child: Stack(
                        children: [
                          PageView.builder(
                            controller: _pageController,
                            itemCount: imagePaths.length,
                            onPageChanged: (index) {
                              setState(() {
                                _currentImageIndex = index;
                              });
                            },
                            itemBuilder: (context, index) {
                              final path = imagePaths[index];
                              return GestureDetector(
                                onTap: () => _openFullScreenGallery(
                                  context,
                                  imagePaths,
                                  index,
                                ),
                                child: Hero(
                                  tag: 'request_image_${index}_$path',
                                  child: Image.file(
                                    File(path),
                                    width: double.infinity,
                                    height: 245,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        alignment: Alignment.center,
                                        child: const Column(
                                          mainAxisAlignment:
                                          MainAxisAlignment.center,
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
                              );
                            },
                          ),

                          if (imagePaths.length > 1)
                            Positioned(
                              left: 10,
                              top: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.navy.withOpacity(0.75),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.swipe_rounded,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Swipe',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          Positioned(
                            right: 10,
                            bottom: 10,
                            child: GestureDetector(
                              onTap: () => _openFullScreenGallery(
                                context,
                                imagePaths,
                                safeIndex,
                              ),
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
                                      'Expand',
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
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (imagePaths.length > 1) ...[
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(imagePaths.length, (index) {
                        final bool isActive = index == safeIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: isActive ? 18 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppTheme.primary
                                : AppTheme.border,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        );
                      }),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ] else if (hasImages) ...[
            _detailCard(
              title: 'Attached Images (${imagePaths.length})',
              icon: Icons.collections_outlined,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 19,
                      color: AppTheme.warningText,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Images protected',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${imagePaths.length} attached ${imagePaths.length == 1 ? 'image is' : 'images are'} hidden until the requester accepts your help offer.',
                            style: const TextStyle(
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
            const SizedBox(height: 16),
          ],

          // ================= LOCATION CARD (NEARBY PUBLIC + EXACT PROTECTED) =================
          _detailCard(
            title: 'Location & Privacy',
            icon: Icons.location_on_outlined,
            child: isRemoteRequest
                ? const Row(
              children: [
                Icon(
                  Icons.language_rounded,
                  size: 19,
                  color: AppTheme.successText,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Remote - No physical location required',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ],
            )
                : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // NEARBY AREA (ALWAYS VISIBLE TO ALL USERS)
                if (nearbyLocation.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.infoBg.withOpacity(0.55),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: AppTheme.infoText.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.explore_outlined,
                          size: 19,
                          color: AppTheme.infoText,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Nearby Area / Landmark',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.infoText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                nearbyLocation,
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
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // EXACT LOCATION (ONLY OWNER OR ACCEPTED HELPER)
                if (isOwner || isAcceptedHelper)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.place_outlined,
                        size: 19,
                        color: AppTheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Exact Location',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              exactLocation,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  Container(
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
                                'Exact location protected',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Full address details are shared once the requester accepts your help offer.',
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
              ],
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

// ================= SWIPEABLE FULL SCREEN INTERACTIVE GALLERY =================
class _FullScreenImageGalleryViewer extends StatefulWidget {
  final List<String> imagePaths;
  final int initialIndex;
  final void Function(String path) onDownload;

  const _FullScreenImageGalleryViewer({
    required this.imagePaths,
    required this.initialIndex,
    required this.onDownload,
  });

  @override
  State<_FullScreenImageGalleryViewer> createState() =>
      _FullScreenImageGalleryViewerState();
}

class _FullScreenImageGalleryViewerState
    extends State<_FullScreenImageGalleryViewer> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.imagePaths.length > 1
              ? 'Image ${_currentIndex + 1} of ${widget.imagePaths.length}'
              : 'Reference Image',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () =>
                  widget.onDownload(widget.imagePaths[_currentIndex]),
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
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.imagePaths.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final path = widget.imagePaths[index];
          return Center(
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.5,
              child: Hero(
                tag: 'request_image_${index}_$path',
                child: Image.file(
                  File(path),
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            widget.imagePaths.length > 1
                ? 'Swipe left or right for next image • Pinch to zoom'
                : 'Pinch with two fingers to zoom in or out',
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