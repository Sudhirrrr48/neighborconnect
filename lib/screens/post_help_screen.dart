import 'dart:io';
import 'package:flutter/material.dart';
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
  // ================= FORM DATA =================
  String selectedCategory = 'Household';
  bool? customLocationRequired;

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final locationController = TextEditingController();

  // ================= IMAGE =================
  final ImagePicker _imagePicker = ImagePicker();
  XFile? selectedImage;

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

  bool categoryNeedsLocation() {
    const physicalCategories = [
      'Household',
      'Shopping',
      'Repair',
      'Transport',
    ];
    if (physicalCategories.contains(selectedCategory)) {
      return true;
    }

    const remoteCategories = [
      'Study Help',
      'Technical Help',
      'Information',
    ];
    if (remoteCategories.contains(selectedCategory)) {
      return false;
    }

    return customLocationRequired ?? false;
  }

  bool categoryAllowsImage() {
    return selectedCategory == 'Study Help' ||
        selectedCategory == 'Technical Help';
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          selectedImage = image;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to select the image.'),
        ),
      );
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
        return 'Choose whether this request requires someone to visit you.';
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool needsLocation = categoryNeedsLocation();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('New Help Request'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppTheme.border, height: 1),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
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
                // CATEGORY
                const Text(
                  'Category',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      getCategoryIcon(),
                      color: AppTheme.primary,
                      size: 20,
                    ),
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
                      customLocationRequired = null;
                      locationController.clear();
                      if (!categoryAllowsImage()) {
                        selectedImage = null;
                      }
                    });
                  },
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

          // ================= IMAGE ATTACHMENT =================
          if (categoryAllowsImage()) ...[
            const SizedBox(height: 18),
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
                        Icons.image_outlined,
                        color: AppTheme.primary,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Reference Image (Optional)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    selectedCategory == 'Study Help'
                        ? 'Attach a photo of the question, problem, or notes.'
                        : 'Attach a screenshot or image related to the technical issue.',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (selectedImage == null)
                    OutlinedButton.icon(
                      onPressed: pickImage,
                      icon: const Icon(Icons.add_photo_alternate_outlined, size: 20),
                      label: const Text('Select from Gallery'),
                    )
                  else ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(selectedImage!.path),
                        width: double.infinity,
                        height: 210,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: pickImage,
                            icon: const Icon(Icons.sync_rounded, size: 18),
                            label: const Text('Replace'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                selectedImage = null;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.dangerText,
                              side: BorderSide(
                                color: AppTheme.dangerText.withOpacity(0.35),
                              ),
                            ),
                            icon: const Icon(Icons.delete_outline_rounded, size: 18),
                            label: const Text('Remove'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],

          const SizedBox(height: 18),

          // ================= LOCATION CARD =================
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

                if (selectedCategory == 'Item / Resource' ||
                    selectedCategory == 'Other') ...[
                  const Text(
                    'Does this request require an in-person meetup?',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _locationModeOption(
                          label: 'In-Person',
                          icon: Icons.location_on_outlined,
                          isSelected: customLocationRequired == true,
                          onTap: () {
                            setState(() {
                              customLocationRequired = true;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _locationModeOption(
                          label: 'Remote',
                          icon: Icons.laptop_mac_outlined,
                          isSelected: customLocationRequired == false,
                          onTap: () {
                            setState(() {
                              customLocationRequired = false;
                              locationController.clear();
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],

                if (needsLocation) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.warningBg.withOpacity(0.65),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: AppTheme.warningText,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Your exact address stays hidden until you accept a neighbor\'s offer to help.',
                            style: TextStyle(
                              color: AppTheme.warningText,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Location',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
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
                ],

                if (!needsLocation &&
                    selectedCategory != 'Item / Resource' &&
                    selectedCategory != 'Other') ...[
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
                            'This category can be resolved remotely. No physical address is required.',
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
          ElevatedButton.icon(
            onPressed: () async {
              if (titleController.text.trim().isEmpty ||
                  descriptionController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please fill the title and description.'),
                  ),
                );
                return;
              }

              if ((selectedCategory == 'Item / Resource' ||
                  selectedCategory == 'Other') &&
                  customLocationRequired == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Please select whether this help requires a location.',
                    ),
                  ),
                );
                return;
              }

              if (needsLocation && locationController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Please enter the location where help is required.',
                    ),
                  ),
                );
                return;
              }

              if (UserSession.userId == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please login first.'),
                  ),
                );
                return;
              }

              await DatabaseHelper.saveRequest(
                UserSession.userId!,
                titleController.text.trim(),
                descriptionController.text.trim(),
                selectedCategory,
                needsLocation
                    ? locationController.text.trim()
                    : 'Remote - No location required',
                'Need Help',
                imagePath: selectedImage?.path,
              );

              if (!mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Help request posted successfully!'),
                ),
              );

              titleController.clear();
              descriptionController.clear();
              locationController.clear();

              setState(() {
                selectedCategory = 'Household';
                customLocationRequired = null;
                selectedImage = null;
              });
            },
            icon: const Icon(Icons.send_rounded, size: 18),
            label: const Text('Submit Request'),
          ),
        ],
      ),
    );
  }

  Widget _locationModeOption({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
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
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppTheme.primary : AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}