import 'package:flutter/material.dart';
import 'dart:io';

import 'package:image_picker/image_picker.dart';

import '../database/database_helper.dart';
import '../session/user_session.dart';

class PostHelpScreen extends StatefulWidget {
  const PostHelpScreen({super.key});

  @override
  State<PostHelpScreen> createState() => _PostHelpScreenState();
}

class _PostHelpScreenState extends State<PostHelpScreen> {

  // ================= FORM DATA =================

  String selectedCategory = 'Household';

  // Used only for flexible categories such as Other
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

  // ================= LOCATION RULE =================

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

  // ================= IMAGE RULE =================

  bool categoryAllowsImage() {
    return selectedCategory == 'Study Help' ||
        selectedCategory == 'Technical Help';
  }

  // ================= PICK IMAGE =================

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
          content: Text(
            'Unable to select the image.',
          ),
        ),
      );
    }
  }

  // ================= CATEGORY ICON =================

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

  // ================= CATEGORY DESCRIPTION =================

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

  // ================= DISPOSE =================

  @override
  void dispose() {

    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();

    super.dispose();
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {

    final bool needsLocation = categoryNeedsLocation();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),

      appBar: AppBar(
        title: const Text(
          'Post Help',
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

          // ================= HEADING =================

          const Text(
            'How can we help?',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Tell your neighbors what kind of help you need.',
            style: TextStyle(
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 25),

          // ================= REQUEST TYPE =================

          const Text(
            'Request Type',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: Colors.indigo.shade100,
              ),
            ),

            child: const Row(
              children: [

                Icon(
                  Icons.help_outline,
                  color: Colors.indigo,
                  size: 28,
                ),

                SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      Text(
                        'Need Help',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      SizedBox(height: 3),

                      Text(
                        'Ask your neighbors for assistance.',
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // ================= CATEGORY =================

          const Text(
            'What kind of help do you need?',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            value: selectedCategory,

            decoration: InputDecoration(
              prefixIcon: Icon(
                getCategoryIcon(),
              ),

              filled: true,
              fillColor: Colors.white,

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),

            items: categories.map(
                  (category) {

                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              },
            ).toList(),

            onChanged: (value) {

              if (value == null) {
                return;
              }

              setState(() {

                selectedCategory = value;

                customLocationRequired = null;

                locationController.clear();

                // Remove previously selected image
                // if the new category does not support images.
                if (!categoryAllowsImage()) {
                  selectedImage = null;
                }
              });
            },
          ),

          const SizedBox(height: 10),

          // ================= CATEGORY INFO =================

          Container(
            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),

            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Icon(
                  getCategoryIcon(),
                  color: Colors.indigo,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    getCategoryDescription(),

                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // ================= TITLE =================

          const Text(
            'Title',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          TextField(
            controller: titleController,

            decoration: InputDecoration(
              hintText: 'What help do you need?',

              filled: true,
              fillColor: Colors.white,

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ================= DESCRIPTION =================

          const Text(
            'Description',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          TextField(
            controller: descriptionController,

            maxLines: 5,

            decoration: InputDecoration(
              hintText: selectedCategory == 'Study Help'
                  ? 'Example: I need help understanding this integration problem...'
                  : selectedCategory == 'Technical Help'
                  ? 'Example: I am getting an error in my Flutter project...'
                  : 'Describe what you need...',

              filled: true,
              fillColor: Colors.white,

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          // ================= IMAGE ATTACHMENT =================

          if (categoryAllowsImage()) ...[

            const SizedBox(height: 25),

            Container(
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(16),

                border: Border.all(
                  color: Colors.grey.shade300,
                ),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  const Row(
                    children: [

                      Icon(
                        Icons.image_outlined,
                        color: Colors.indigo,
                      ),

                      SizedBox(width: 10),

                      Text(
                        'Attach an Image',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Text(
                    selectedCategory == 'Study Help'
                        ? 'Attach a photo of the question, problem or notes.'
                        : 'Attach a screenshot or image related to the technical problem.',

                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ================= NO IMAGE =================

                  if (selectedImage == null)

                    SizedBox(
                      width: double.infinity,

                      child: OutlinedButton.icon(
                        onPressed: pickImage,

                        icon: const Icon(
                          Icons.add_photo_alternate_outlined,
                        ),

                        label: const Text(
                          'Choose Image',
                        ),

                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    )

                  // ================= IMAGE SELECTED =================

                  else ...[

                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),

                      child: Image.file(
                        File(selectedImage!.path),

                        width: double.infinity,
                        height: 220,

                        fit: BoxFit.cover,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [

                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: pickImage,

                            icon: const Icon(
                              Icons.change_circle_outlined,
                            ),

                            label: const Text(
                              'Change',
                            ),

                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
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

                            icon: const Icon(
                              Icons.delete_outline,
                            ),

                            label: const Text(
                              'Remove',
                            ),

                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],

          const SizedBox(height: 25),

          // ================= LOCATION DECISION =================

          if (selectedCategory == 'Item / Resource' ||
              selectedCategory == 'Other') ...[

            const Text(
              'Does this help require a physical location?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [

                Expanded(
                  child: ChoiceChip(
                    label: const Text(
                      '📍 Yes',
                    ),

                    selected: customLocationRequired == true,

                    onSelected: (selected) {

                      setState(() {

                        customLocationRequired =
                        selected ? true : null;

                        if (!selected) {
                          locationController.clear();
                        }
                      });
                    },
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: ChoiceChip(
                    label: const Text(
                      '💻 No',
                    ),

                    selected: customLocationRequired == false,

                    onSelected: (selected) {

                      setState(() {

                        customLocationRequired =
                        selected ? false : null;

                        if (selected) {
                          locationController.clear();
                        }
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],

          // ================= LOCATION REQUIRED =================

          if (needsLocation) ...[

            Container(
              padding: const EdgeInsets.all(14),

              decoration: BoxDecoration(
                color: Colors.orange.shade50,

                borderRadius: BorderRadius.circular(12),

                border: Border.all(
                  color: Colors.orange.shade200,
                ),
              ),

              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  Icon(
                    Icons.location_on,
                    color: Colors.orange,
                  ),

                  SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      'This type of help may require someone to visit you. Please provide a location.',

                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Location',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            TextField(
              controller: locationController,

              decoration: InputDecoration(
                hintText: 'Example: Building A, Room 203',

                prefixIcon: const Icon(
                  Icons.location_on,
                ),

                filled: true,
                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],

          // ================= REMOTE HELP =================

          if (!needsLocation &&
              selectedCategory != 'Item / Resource' &&
              selectedCategory != 'Other') ...[

            Container(
              padding: const EdgeInsets.all(14),

              decoration: BoxDecoration(
                color: Colors.green.shade50,

                borderRadius: BorderRadius.circular(12),

                border: Border.all(
                  color: Colors.green.shade200,
                ),
              ),

              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  Icon(
                    Icons.language,
                    color: Colors.green,
                  ),

                  SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      'This request can be handled remotely. No location is required.',

                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 30),

          // ================= POST BUTTON =================

          SizedBox(
            height: 55,

            child: ElevatedButton.icon(

              onPressed: () async {

                // ================= VALIDATION =================

                if (titleController.text.trim().isEmpty ||
                    descriptionController.text.trim().isEmpty) {

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please fill the title and description.',
                      ),
                    ),
                  );

                  return;
                }

                // Item / Resource and Other
                // require location decision.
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

                // Physical help requires location.
                if (needsLocation &&
                    locationController.text.trim().isEmpty) {

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please enter the location where help is required.',
                      ),
                    ),
                  );

                  return;
                }

                // ================= LOGIN CHECK =================

                if (UserSession.userId == null) {

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Please login first.',
                      ),
                    ),
                  );

                  return;
                }

                // ================= SAVE REQUEST =================

                await DatabaseHelper.saveRequest(

                  UserSession.userId!,

                  titleController.text.trim(),

                  descriptionController.text.trim(),

                  selectedCategory,

                  needsLocation
                      ? locationController.text.trim()
                      : 'Remote - No location required',

                  'Need Help',

                  // Save image path if an image
                  // has been selected.
                  imagePath: selectedImage?.path,
                );

                // ================= SUCCESS =================

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Help request posted successfully!',
                    ),
                  ),
                );

                // Clear form
                titleController.clear();
                descriptionController.clear();
                locationController.clear();

                setState(() {

                  selectedCategory = 'Household';

                  customLocationRequired = null;

                  selectedImage = null;
                });
              },

              icon: const Icon(
                Icons.send,
              ),

              label: const Text(
                'POST REQUEST',

                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,

                foregroundColor: Colors.white,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}