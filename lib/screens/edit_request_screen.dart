import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../database/database_helper.dart';
import '../theme/app_theme.dart';

class EditRequestScreen extends StatefulWidget {
  final DbRow request;

  const EditRequestScreen({
    super.key,
    required this.request,
  });

  @override
  State<EditRequestScreen> createState() => _EditRequestScreenState();
}

class _EditRequestScreenState extends State<EditRequestScreen> {
  static const int maxImages = 10;

  late String selectedCategory;
  late bool includeLocation;
  late bool showImagesBeforeAcceptance;
  late bool isPaidRequest;
  bool _isSaving = false;

  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController nearbyLocationController;
  late TextEditingController locationController;
  late TextEditingController rewardAmountController;

  final ImagePicker _imagePicker = ImagePicker();
  late List<String> imagePaths;

  final List<String> categories = [
    'Household',
    'Shopping',
    'Repair',
    'Transport',
    'Study Help',
    'Technical Help',
    'Information',
    'Item / Resource',
    'Other',
  ];

  @override
  void initState() {
    super.initState();

    final rawCategory =
    (widget.request['category'] ?? 'Household').toString().trim();
    selectedCategory =
    categories.contains(rawCategory) ? rawCategory : 'Other';

    titleController = TextEditingController(
      text: (widget.request['title'] ?? '').toString(),
    );

    descriptionController = TextEditingController(
      text: (widget.request['description'] ?? '').toString(),
    );

    final existingLocation = (widget.request['location'] ?? '').toString();
    final existingNearby =
    (widget.request['nearbyLocation'] ?? '').toString();
    final isRemoteLocation =
        existingLocation.startsWith('Remote') || existingLocation.trim().isEmpty;

    includeLocation = !isRemoteLocation;

    nearbyLocationController = TextEditingController(
      text: isRemoteLocation ? '' : existingNearby,
    );

    locationController = TextEditingController(
      text: isRemoteLocation ? '' : existingLocation,
    );

    imagePaths = DatabaseHelper.parseImagePaths(widget.request['imagePath']);

    final rawImagePublic = widget.request['imagePublic'];
    showImagesBeforeAcceptance = rawImagePublic == null ||
        rawImagePublic == 1 ||
        rawImagePublic == '1' ||
        rawImagePublic == true;

    final rawIsPaid = widget.request['isPaid'];
    isPaidRequest =
        rawIsPaid == 1 || rawIsPaid == '1' || rawIsPaid == true;

    rewardAmountController = TextEditingController(
      text: isPaidRequest
          ? (widget.request['rewardAmount'] ?? '').toString()
          : '',
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    nearbyLocationController.dispose();
    locationController.dispose();
    rewardAmountController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {int seconds = 3}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: Duration(seconds: seconds),
        ),
      );
  }

  IconData getCategoryIcon() {
    switch (selectedCategory) {
      case 'Household':
        return Icons.home_outlined;
      case 'Shopping':
        return Icons.shopping_cart_outlined;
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
        return Icons.handshake_outlined;
    }
  }

  Future<void> pickMoreImages() async {
    final int remainingSlots = maxImages - imagePaths.length;
    if (remainingSlots <= 0) {
      _showSnack('Maximum 10 images allowed per request.');
      return;
    }

    try {
      final List<XFile> picked = await _imagePicker.pickMultiImage(
        imageQuality: 80,
      );

      if (picked.isEmpty) return;

      final List<String> newPaths =
      picked.take(remainingSlots).map((x) => x.path).toList();

      if (!mounted) return;
      setState(() {
        imagePaths = [...imagePaths, ...newPaths];
      });

      if (picked.length > remainingSlots) {
        _showSnack('Only up to 10 images can be attached.');
      } else {
        _showSnack(
          '${newPaths.length} ${newPaths.length == 1 ? 'image' : 'images'} added (${imagePaths.length}/$maxImages)',
        );
      }
    } catch (_) {
      _showSnack('Unable to select images.');
    }
  }

  Future<void> updateRequest() async {
    if (_isSaving) return;
    FocusManager.instance.primaryFocus?.unfocus();

    if (titleController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty) {
      _showSnack('Please fill the title and description.');
      return;
    }

    if (includeLocation) {
      if (nearbyLocationController.text.trim().isEmpty) {
        _showSnack(
          'Please enter a nearby location or landmark visible to neighbors.',
        );
        return;
      }

      if (locationController.text.trim().isEmpty) {
        _showSnack(
          'Please enter the exact location where help is required.',
        );
        return;
      }
    }

    if (isPaidRequest) {
      final rawAmt = rewardAmountController.text.trim();
      final parsedAmt = double.tryParse(rawAmt);
      if (rawAmt.isEmpty || parsedAmt == null || parsedAmt <= 0) {
        _showSnack('Please enter a valid reward amount.');
        return;
      }
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final int requestId = int.parse(widget.request['id'].toString());

      await DatabaseHelper.updateRequest(
        requestId,
        titleController.text.trim(),
        descriptionController.text.trim(),
        includeLocation
            ? locationController.text.trim()
            : 'Remote - No location required',
        nearbyLocation:
        includeLocation ? nearbyLocationController.text.trim() : null,
        clearNearbyLocation: !includeLocation,
        category: selectedCategory,
        imagePaths: List<String>.from(imagePaths),
        showImagesBeforeAcceptance: showImagesBeforeAcceptance,
        isPaid: isPaidRequest,
        rewardAmount: isPaidRequest ? rewardAmountController.text.trim() : null,
      );

      if (!mounted) return;

      _showSnack('Request updated successfully');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
      });
      _showSnack('Error updating request: $e', seconds: 5);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Edit Request'),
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
            child: _primaryButton(
              label: _isSaving ? 'Saving...' : 'Save Changes',
              icon: Icons.check_rounded,
              onTap: updateRequest,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Update details',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Edit any details, reward, location, or attached images.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 22),

            // ================= MAIN DETAILS CARD =================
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
                    'Category',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          getCategoryIcon(),
                          color: AppTheme.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedCategory,
                              isExpanded: true,
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                              ),
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                              items: categories.map((category) {
                                return DropdownMenuItem<String>(
                                  value: category,
                                  child: Text(category),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value == null) return;
                                setState(() {
                                  selectedCategory = value;
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // TITLE
                  const Text(
                    'Request title',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: titleController,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppTheme.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Enter request title',
                    ),
                  ),

                  const SizedBox(height: 20),

                  // DESCRIPTION
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descriptionController,
                    maxLines: 4,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppTheme.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Describe your request',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // ================= HELPER REWARD / PAYMENT CARD =================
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
                  const Row(
                    children: [
                      Icon(
                        Icons.payments_outlined,
                        color: AppTheme.primary,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Helper Reward / Payment',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Visible to all users so neighbors can decide whether to offer help.',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _modeOption(
                          label: 'Voluntary / Free',
                          icon: Icons.volunteer_activism_outlined,
                          isSelected: !isPaidRequest,
                          onTap: () {
                            setState(() {
                              isPaidRequest = false;
                              rewardAmountController.clear();
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _modeOption(
                          label: 'Paid Reward',
                          icon: Icons.currency_rupee_rounded,
                          isSelected: isPaidRequest,
                          onTap: () {
                            setState(() {
                              isPaidRequest = true;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  if (isPaidRequest) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Reward Amount (₹)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: rewardAmountController,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'e.g., 200',
                        prefixIcon: Icon(Icons.currency_rupee_rounded, size: 20),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 18),

            // ================= MANAGE IMAGES & VISIBILITY CARD =================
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
                  Row(
                    children: [
                      const Icon(
                        Icons.collections_outlined,
                        color: AppTheme.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Reference Images',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${imagePaths.length} / $maxImages',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Add, remove, or replace attached images (up to 10 total).',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),

                  if (imagePaths.isNotEmpty) ...[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(imagePaths.length, (index) {
                          final path = imagePaths[index];
                          return Padding(
                            padding: EdgeInsets.only(
                              right: index == imagePaths.length - 1 ? 0 : 10,
                            ),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    File(path),
                                    width: 124,
                                    height: 124,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 124,
                                      height: 124,
                                      color: AppTheme.background,
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.broken_image_outlined,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 6,
                                  bottom: 6,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.65),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${index + 1}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 6,
                                  right: 6,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        final updated =
                                        List<String>.from(imagePaths);
                                        updated.removeAt(index);
                                        imagePaths = updated;
                                      });
                                    },
                                    child: Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.72),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close_rounded,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  Row(
                    children: [
                      if (imagePaths.length < maxImages)
                        Expanded(
                          child: _outlineButton(
                            label: imagePaths.isEmpty
                                ? 'Add Images (Max 10)'
                                : 'Add More Images',
                            icon: Icons.add_photo_alternate_outlined,
                            onTap: pickMoreImages,
                          ),
                        ),
                      if (imagePaths.isNotEmpty) ...[
                        if (imagePaths.length < maxImages)
                          const SizedBox(width: 10),
                        _outlineButton(
                          label: 'Clear All',
                          icon: Icons.delete_outline_rounded,
                          isDanger: true,
                          onTap: () {
                            setState(() {
                              imagePaths = [];
                            });
                          },
                        ),
                      ],
                    ],
                  ),

                  if (imagePaths.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: AppTheme.border),
                    const SizedBox(height: 14),
                    const Text(
                      'Image Visibility',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _modeOption(
                            label: 'Show Before Accept',
                            icon: Icons.public_rounded,
                            isSelected: showImagesBeforeAcceptance == true,
                            onTap: () {
                              setState(() {
                                showImagesBeforeAcceptance = true;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _modeOption(
                            label: 'After Accepting',
                            icon: Icons.lock_outline_rounded,
                            isSelected: showImagesBeforeAcceptance == false,
                            onTap: () {
                              setState(() {
                                showImagesBeforeAcceptance = false;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 18),

            // ================= LOCATION & PRIVACY CARD =================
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
                    'Location & Privacy',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _modeOption(
                          label: 'Add Location',
                          icon: Icons.location_on_outlined,
                          isSelected: includeLocation,
                          onTap: () {
                            setState(() {
                              includeLocation = true;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _modeOption(
                          label: 'No Location',
                          icon: Icons.laptop_mac_outlined,
                          isSelected: !includeLocation,
                          onTap: () {
                            setState(() {
                              includeLocation = false;
                              nearbyLocationController.clear();
                              locationController.clear();
                            });
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  if (includeLocation) ...[
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Nearby Location / Area',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.infoBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Visible to all',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.infoText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nearbyLocationController,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppTheme.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'e.g., Sector 15, Panvel / Near Orion Mall',
                        prefixIcon: Icon(Icons.explore_outlined, size: 20),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Exact Location / Address',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.warningBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Protected',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.warningText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: locationController,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppTheme.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'e.g., Building A, Apt 203',
                        prefixIcon: Icon(Icons.location_on_outlined, size: 20),
                      ),
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.successBg.withOpacity(0.65),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.language_rounded,
                            color: AppTheme.successText,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'No location attached—neighbors can help remotely.',
                              style: TextStyle(
                                color: AppTheme.successText,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _primaryButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppTheme.primary,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _outlineButton({
    required String label,
    IconData? icon,
    bool isDanger = false,
    required VoidCallback onTap,
  }) {
    final Color fg = isDanger ? AppTheme.dangerText : AppTheme.primary;
    final Color borderColor =
    isDanger ? AppTheme.dangerText.withOpacity(0.35) : AppTheme.border;

    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: fg,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modeOption({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryLight : AppTheme.background,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppTheme.primary : AppTheme.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}