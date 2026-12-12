import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../database/database_helper.dart';
import '../session/user_session.dart';
import '../theme/app_theme.dart';

class PostHelpScreen extends StatefulWidget {
  const PostHelpScreen({super.key});

  @override
  State<PostHelpScreen> createState() => _PostHelpScreenState();
}

class _PostHelpScreenState extends State<PostHelpScreen> {
  static const int maxImages = 10;

  // ================= FORM DATA =================
  String selectedCategory = 'Household';
  bool includeLocation = true;
  bool isPaidRequest = false;
  bool _isSubmitting = false;

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final nearbyLocationController = TextEditingController();
  final locationController = TextEditingController();
  final rewardAmountController = TextEditingController();

  // ================= MULTI-IMAGE STATE =================
  final ImagePicker _imagePicker = ImagePicker();
  List<String> selectedImagePaths = [];

  // ================= CATEGORIES =================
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

  Future<void> pickImages() async {
    final int remainingSlots = maxImages - selectedImagePaths.length;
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
        selectedImagePaths = [...selectedImagePaths, ...newPaths];
      });

      if (picked.length > remainingSlots) {
        _showSnack('Only the first 10 images were added.');
      } else {
        _showSnack(
          '${newPaths.length} ${newPaths.length == 1
              ? 'image'
              : 'images'} attached (${selectedImagePaths.length}/$maxImages)',
        );
      }
    } catch (_) {
      _showSnack('Unable to select images.');
    }
  }

  /// Bottom sheet shown ONLY when images are attached and user taps Submit Request.
  /// Uses a modal bottom sheet instead of AlertDialog to avoid button intrinsic layout crashes.
  Future<bool?> _askImageVisibilitySheet() {
    bool showBeforeAcceptance = true;

    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppTheme.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.visibility_outlined,
                            color: AppTheme.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Image Privacy',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'You attached ${selectedImagePaths
                          .length} ${selectedImagePaths.length == 1
                          ? 'image'
                          : 'images'}. Who should be able to view ${selectedImagePaths
                          .length == 1 ? 'it' : 'them'}?',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _visibilityChoiceTile(
                      title: 'Show before acceptance',
                      subtitle:
                      'All neighbors can preview your images to better understand the request before offering help.',
                      icon: Icons.public_rounded,
                      isSelected: showBeforeAcceptance == true,
                      onTap: () {
                        setSheetState(() {
                          showBeforeAcceptance = true;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    _visibilityChoiceTile(
                      title: 'Only show after accepting',
                      subtitle:
                      'Images remain hidden until you accept a neighbor\'s help offer (same as your exact location).',
                      icon: Icons.lock_outline_rounded,
                      isSelected: showBeforeAcceptance == false,
                      onTap: () {
                        setSheetState(() {
                          showBeforeAcceptance = false;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _outlineButton(
                            label: 'Cancel',
                            onTap: () => Navigator.of(sheetContext).pop(null),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: _primaryButton(
                            label: 'Post Request',
                            icon: Icons.send_rounded,
                            onTap: () =>
                                Navigator.of(sheetContext)
                                    .pop(showBeforeAcceptance),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _visibilityChoiceTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryLight : AppTheme.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color:
                      isSelected ? AppTheme.primary : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: isSelected ? AppTheme.primary : AppTheme.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;
    FocusManager.instance.primaryFocus?.unfocus();

    if (titleController.text
        .trim()
        .isEmpty ||
        descriptionController.text
            .trim()
            .isEmpty) {
      _showSnack('Please fill the title and description.');
      return;
    }

    if (includeLocation) {
      if (nearbyLocationController.text
          .trim()
          .isEmpty) {
        _showSnack(
          'Please enter a nearby location or landmark visible to neighbors.',
        );
        return;
      }

      if (locationController.text
          .trim()
          .isEmpty) {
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

    if (UserSession.userId == null) {
      _showSnack('Session expired. Please log in again.');
      return;
    }

    bool showImagesBeforeAcceptance = true;
    if (selectedImagePaths.isNotEmpty) {
      final choice = await _askImageVisibilitySheet();
      if (choice == null) return;
      showImagesBeforeAcceptance = choice;
      await Future.delayed(const Duration(milliseconds: 220));
      if (!mounted) return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final List<String> pathsToSave = List<String>.from(selectedImagePaths);

      await DatabaseHelper.saveRequest(
        UserSession.userId!,
        titleController.text.trim(),
        descriptionController.text.trim(),
        selectedCategory,
        includeLocation
            ? locationController.text.trim()
            : 'Remote - No location required',
        'Need Help',
        nearbyLocation:
        includeLocation ? nearbyLocationController.text.trim() : null,
        imagePaths: pathsToSave,
        showImagesBeforeAcceptance: showImagesBeforeAcceptance,
        isPaid: isPaidRequest,
        rewardAmount: isPaidRequest ? rewardAmountController.text.trim() : null,
      );

      if (!mounted) return;

      titleController.clear();
      descriptionController.clear();
      nearbyLocationController.clear();
      locationController.clear();
      rewardAmountController.clear();

      setState(() {
        _isSubmitting = false;
        selectedCategory = 'Household';
        includeLocation = true;
        isPaidRequest = false;
        selectedImagePaths = [];
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showSnack('Help request posted successfully!');
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showSnack('Error saving request: $e', seconds: 6);
      });
    }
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

  String getCategoryDescription() {
    switch (selectedCategory) {
      case 'Household':
        return 'Examples: moving furniture, cleaning, or household tasks.';
      case 'Shopping':
        return 'Examples: grocery pickup, medicine pickup, or nearby shopping.';
      case 'Repair':
        return 'Examples: fixing electronics, appliances, bicycles, or other items.';
      case 'Transport':
        return 'Examples: getting a ride, vehicle assistance, or transportation.';
      case 'Study Help':
        return 'Examples: solving maths problems, explaining concepts, or sharing study material.';
      case 'Technical Help':
        return 'Examples: coding problems, computer issues, software setup, or technical guidance.';
      case 'Information':
        return 'Examples: finding information, contacts, directions, or useful resources.';
      case 'Item / Resource':
        return 'Examples: borrowing books, tools, notes, chargers, or other useful items.';
      default:
        return 'Provide clear details so neighbors can quickly assist you.';
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('New Help Request'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppTheme.border, height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Request details',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Provide clear details so neighbors can quickly understand how to assist you.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 22),

            // ================= MAIN FORM CARD =================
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

                  const SizedBox(height: 10),

                  // CATEGORY HINT
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lightbulb_outline_rounded,
                          color: AppTheme.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            getCategoryDescription(),
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12.5,
                              height: 1.35,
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
                      hintText: 'Brief summary of what you need',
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
                    decoration: InputDecoration(
                      hintText: selectedCategory == 'Study Help'
                          ? 'Example: I need help understanding this integration problem...'
                          : selectedCategory == 'Technical Help'
                          ? 'Example: I am getting an error in my Flutter project...'
                          : 'Include relevant details, timing, or specific requirements...',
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
                    'Let neighbors know if this is voluntary help or if you are offering a payment/reward. This is visible to all users.',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _toggleOption(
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
                        child: _toggleOption(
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
                        prefixIcon: Icon(
                            Icons.currency_rupee_rounded, size: 20),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 18),

            // ================= MULTI-IMAGE ATTACHMENT (UP TO 10) =================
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
                          'Reference Images (Optional)',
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
                          '${selectedImagePaths.length} / $maxImages',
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
                    'Attach up to 10 photos, screenshots, or notes. You will choose image privacy when submitting.',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),

                  if (selectedImagePaths.isNotEmpty) ...[
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(
                            selectedImagePaths.length, (index) {
                          final path = selectedImagePaths[index];
                          return Padding(
                            padding: EdgeInsets.only(
                              right: index == selectedImagePaths.length - 1
                                  ? 0
                                  : 10,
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
                                        final updated = List<String>.from(
                                            selectedImagePaths);
                                        updated.removeAt(index);
                                        selectedImagePaths = updated;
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
                      if (selectedImagePaths.length < maxImages)
                        Expanded(
                          child: _outlineButton(
                            label: selectedImagePaths.isEmpty
                                ? 'Select Images (Max 10)'
                                : 'Add More Images',
                            icon: Icons.add_photo_alternate_outlined,
                            onTap: pickImages,
                          ),
                        ),
                      if (selectedImagePaths.isNotEmpty) ...[
                        if (selectedImagePaths.length < maxImages)
                          const SizedBox(width: 10),
                        _outlineButton(
                          label: 'Clear All',
                          icon: Icons.delete_outline_rounded,
                          isDanger: true,
                          onTap: () {
                            setState(() {
                              selectedImagePaths = [];
                            });
                          },
                        ),
                      ],
                    ],
                  ),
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
                  const SizedBox(height: 6),
                  const Text(
                    'Choose whether this request requires a physical location or can be handled remotely.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _toggleOption(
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
                        child: _toggleOption(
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
                    const SizedBox(height: 4),
                    const Text(
                      'General area or landmark so neighbors can decide if they are nearby.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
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

                    const SizedBox(height: 18),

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
                    const SizedBox(height: 4),
                    const Text(
                      'Stays hidden until you accept a neighbor\'s help offer.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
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
                  ] else
                    ...[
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
                                'No location will be attached. Neighbors can assist you remotely.',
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

            const SizedBox(height: 26),

            // ================= SUBMIT BUTTON =================
            _primaryButton(
              label: _isSubmitting ? 'Submitting...' : 'Submit Request',
              icon: Icons.send_rounded,
              onTap: _handleSubmit,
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

  Widget _toggleOption({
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
              size: 18,
              color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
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