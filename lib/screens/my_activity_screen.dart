import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../session/user_session.dart';
import '../theme/app_theme.dart';
import 'edit_request_screen.dart';
import 'request_details_screen.dart';

class MyActivityScreen extends StatefulWidget {
  const MyActivityScreen({super.key});

  @override
  State<MyActivityScreen> createState() => _MyActivityScreenState();
}

class _MyActivityScreenState extends State<MyActivityScreen> {
  late Future<List> requests;

  // ================= STATUS & CATEGORY FILTERS =================
  String selectedStatus = 'All';
  String selectedCategory = 'All';

  final List<String> statusFilters = [
    'All',
    'Open',
    'Accepted',
    'Completed',
  ];

  final List<String> filterCategories = [
    'All',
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
    loadRequests();
  }

  void loadRequests() {
    if (UserSession.userId != null) {
      requests = DatabaseHelper.getUserRequests(
        UserSession.userId!,
      );
    } else {
      requests = Future.value([]);
    }
  }

  bool _matchesStatusFilter(Map<String, dynamic> request) {
    final String status = (request['status'] ?? 'OPEN').toString();
    switch (selectedStatus) {
      case 'Open':
        return status == 'OPEN';
      case 'Accepted':
        return status == 'ACCEPTED';
      case 'Completed':
        return status == 'HELP_ACQUIRED' || status == 'COMPLETED';
      default:
        return true;
    }
  }

  bool _matchesCategoryFilter(Map<String, dynamic> request) {
    if (selectedCategory == 'All') return true;
    return (request['category'] ?? 'Other') == selectedCategory;
  }

  void openCategoryFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Filter by Category',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    if (selectedCategory != 'All')
                      TextButton(
                        onPressed: () {
                          setState(() {
                            selectedCategory = 'All';
                          });
                          Navigator.pop(context);
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        child: const Text(
                          'Reset',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Show your posted requests matching a specific category.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: filterCategories.map((category) {
                    final bool isSelected = selectedCategory == category;
                    return InkWell(
                      onTap: () {
                        setState(() {
                          selectedCategory = category;
                        });
                        Navigator.pop(context);
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primary
                                : AppTheme.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              getCategoryIcon(category),
                              size: 16,
                              color: isSelected
                                  ? Colors.white
                                  : AppTheme.primary,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              category,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> deleteRequest(int requestId) async {
    await DatabaseHelper.deleteRequest(requestId);

    setState(() {
      loadRequests();
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Request deleted successfully'),
      ),
    );
  }

  void confirmDelete(int requestId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppTheme.border),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.dangerBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.dangerText,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Delete Request?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          content: const Text(
            'Are you sure you want to delete this help request? This action cannot be undone.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.textSecondary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                deleteRequest(requestId);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.dangerText,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 42),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  Future<void> editRequest(Map<String, dynamic> request) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditRequestScreen(request: request),
      ),
    );

    setState(() {
      loadRequests();
    });
  }

  void openRequestDetails(Map<String, dynamic> request) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RequestDetailsScreen(request: request),
      ),
    ).then((_) {
      setState(() {
        loadRequests();
      });
    });
  }

  _StatusBadgeStyle getStatusStyle(String status) {
    switch (status) {
      case 'ACCEPTED':
        return _StatusBadgeStyle(
          label: 'Accepted',
          bg: AppTheme.infoBg,
          fg: AppTheme.infoText,
          icon: Icons.person_add_alt_1_outlined,
        );
      case 'HELP_ACQUIRED':
      case 'COMPLETED':
        return _StatusBadgeStyle(
          label: 'Completed',
          bg: AppTheme.successBg,
          fg: AppTheme.successText,
          icon: Icons.check_circle_outline_rounded,
        );
      case 'OPEN':
        return _StatusBadgeStyle(
          label: 'Open',
          bg: AppTheme.warningBg,
          fg: AppTheme.warningText,
          icon: Icons.access_time_rounded,
        );
      default:
        return _StatusBadgeStyle(
          label: status.replaceAll('_', ' '),
          bg: AppTheme.border,
          fg: AppTheme.textSecondary,
          icon: Icons.info_outline_rounded,
        );
    }
  }

  IconData getCategoryIcon(String category) {
    switch (category) {
      case 'All':
        return Icons.apps_rounded;
      case 'Household':
        return Icons.home_outlined;
      case 'Shopping':
        return Icons.shopping_bag_outlined;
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
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isCategoryFilterActive = selectedCategory != 'All';

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('My Activity'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppTheme.border, height: 1),
        ),
      ),
      body: FutureBuilder<List>(
        future: requests,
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
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppTheme.dangerBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.error_outline_rounded,
                        color: AppTheme.dangerText,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Unable to load requests',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Please pull down to try again.',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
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
                        Icons.inbox_outlined,
                        size: 30,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No requests posted yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Help requests you create will appear here so you can track and manage them.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Filter by both category and status
          final categoryFilteredData = data
              .where((r) => _matchesCategoryFilter(r as Map<String, dynamic>))
              .toList();

          final filteredData = categoryFilteredData
              .where((r) => _matchesStatusFilter(r as Map<String, dynamic>))
              .toList();

          return RefreshIndicator(
            color: AppTheme.primary,
            onRefresh: () async {
              setState(() {
                loadRequests();
              });
              await requests;
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                // ================= HEADER + CATEGORY FILTER =================
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Posted Requests',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                              letterSpacing: -0.4,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'View, edit, or remove your active requests.',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Material(
                      color: isCategoryFilterActive
                          ? AppTheme.primaryLight
                          : AppTheme.surface,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: openCategoryFilterSheet,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isCategoryFilterActive
                                  ? AppTheme.primary
                                  : AppTheme.border,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.tune_rounded,
                                size: 16,
                                color: isCategoryFilterActive
                                    ? AppTheme.primary
                                    : AppTheme.textPrimary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isCategoryFilterActive
                                    ? selectedCategory
                                    : 'Filter',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isCategoryFilterActive
                                      ? AppTheme.primary
                                      : AppTheme.textPrimary,
                                ),
                              ),
                              if (isCategoryFilterActive) ...[
                                const SizedBox(width: 6),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedCategory = 'All';
                                    });
                                  },
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 15,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // ================= STATUS FILTER CHIPS =================
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: statusFilters.map((filter) {
                      final bool isSelected = selectedStatus == filter;
                      final int count = categoryFilteredData.where((r) {
                        final String status =
                        (r['status'] ?? 'OPEN').toString();
                        switch (filter) {
                          case 'Open':
                            return status == 'OPEN';
                          case 'Accepted':
                            return status == 'ACCEPTED';
                          case 'Completed':
                            return status == 'HELP_ACQUIRED' ||
                                status == 'COMPLETED';
                          default:
                            return true;
                        }
                      }).length;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              selectedStatus = filter;
                            });
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.primary
                                  : AppTheme.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.primary
                                    : AppTheme.border,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  filter,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.white
                                        : AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Colors.white.withOpacity(0.22)
                                        : AppTheme.background,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '$count',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? Colors.white
                                          : AppTheme.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                // ================= FILTERED CARDS OR EMPTY STATE =================
                if (filteredData.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 36,
                      horizontal: 24,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppTheme.background,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: const Icon(
                            Icons.filter_list_off_rounded,
                            size: 26,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          isCategoryFilterActive && selectedStatus != 'All'
                              ? 'No "$selectedStatus" requests in "$selectedCategory"'
                              : isCategoryFilterActive
                              ? 'No requests in "$selectedCategory"'
                              : 'No "$selectedStatus" requests',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Try adjusting or resetting your filters to view your posted requests.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              selectedStatus = 'All';
                              selectedCategory = 'All';
                            });
                          },
                          child: const Text(
                            'Reset Filters',
                            style: TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...filteredData.map(
                        (request) => activityCard(
                      request,
                      request['title'] ?? 'Untitled',
                      request['status'] ?? 'OPEN',
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget activityCard(
      Map<String, dynamic> request,
      String title,
      String status,
      ) {
    final String category = request['category'] ?? 'Other';
    final String location = request['location'] ?? 'No location';
    final statusStyle = getStatusStyle(status);
    final IconData categoryIcon = getCategoryIcon(category);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => openRequestDetails(request),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Category Chip + Chevron
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            categoryIcon,
                            size: 14,
                            color: AppTheme.primary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            category,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppTheme.textMuted,
                      size: 20,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Request Title
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 8),

                // Location Row
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: AppTheme.textSecondary,
                      size: 15,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                const Divider(height: 1, color: AppTheme.border),
                const SizedBox(height: 12),

                // Footer Row: Status Pill + Edit/Delete Controls
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusStyle.bg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            statusStyle.icon,
                            size: 14,
                            color: statusStyle.fg,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            statusStyle.label,
                            style: TextStyle(
                              color: statusStyle.fg,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Material(
                      color: AppTheme.background,
                      borderRadius: BorderRadius.circular(9),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(9),
                        onTap: () => editRequest(request),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            color: AppTheme.textPrimary,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: AppTheme.dangerBg.withOpacity(0.55),
                      borderRadius: BorderRadius.circular(9),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(9),
                        onTap: () => confirmDelete(request['id']),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: AppTheme.dangerText.withOpacity(0.2),
                            ),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppTheme.dangerText,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadgeStyle {
  final String label;
  final Color bg;
  final Color fg;
  final IconData icon;

  _StatusBadgeStyle({
    required this.label,
    required this.bg,
    required this.fg,
    required this.icon,
  });
}