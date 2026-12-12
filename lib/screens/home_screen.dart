import 'dart:async';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../session/user_session.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'my_activity_screen.dart';
import 'notifications_screen.dart';
import 'post_help_screen.dart';
import 'request_details_screen.dart';
import 'terms_and_conditions_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late Future<List> requests;
  final searchController = TextEditingController();
  int unreadNotificationCount = 0;

  // ================= CATEGORY FILTER =================
  String selectedCategory = 'All';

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

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    _animationController.forward();

    loadRequests();
    loadUnreadNotificationCount();
  }

  @override
  void dispose() {
    searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void loadRequests() {
    requests = DatabaseHelper.getRequests();
  }

  Future<void> loadUnreadNotificationCount() async {
    if (UserSession.userId == null) return;

    final count = await DatabaseHelper.getUnreadNotificationCount(
      UserSession.userId!,
    );

    if (!mounted) return;

    setState(() {
      unreadNotificationCount = count;
    });
  }

  void searchRequests(String text) {
    if (text.isEmpty) {
      setState(() {
        loadRequests();
      });
    } else {
      setState(() {
        requests = DatabaseHelper.searchRequests(text);
      });
    }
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
                  'Show requests matching a specific category.',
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
                              _getCategoryIcon(category),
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

  void openPostHelp() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PostHelpScreen(),
      ),
    ).then((value) {
      setState(() {
        loadRequests();
      });
    });
  }

  void openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotificationsScreen(),
      ),
    ).then((_) {
      loadUnreadNotificationCount();
    });
  }

  void openMyActivity() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MyActivityScreen(),
      ),
    ).then((_) {
      setState(() {
        loadRequests();
      });
    });
  }

  void openTerms() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TermsAndConditionsScreen(),
      ),
    );
  }

  void logout() {
    UserSession.userId = null;
    UserSession.userName = null;
    UserSession.userEmail = null;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String userName = UserSession.userName ?? 'Neighbor';
    final bool isFilterActive = selectedCategory != 'All';

    return Scaffold(
      backgroundColor: AppTheme.background,

      // ================= APP BAR =================
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppTheme.border, height: 1),
        ),
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppTheme.primary.withOpacity(0.2),
                ),
              ),
              child: const Icon(
                Icons.handshake_outlined,
                color: AppTheme.primary,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'NeighBorConnect',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
          ],
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppTheme.textPrimary,
                  size: 24,
                ),
                tooltip: 'Notifications',
                onPressed: openNotifications,
              ),
              if (unreadNotificationCount > 0)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDC2626),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(
              Icons.logout_rounded,
              color: AppTheme.textSecondary,
              size: 21,
            ),
            tooltip: 'Sign out',
            onPressed: logout,
          ),
          const SizedBox(width: 8),
        ],
      ),

      // ================= BOTTOM DOCKED BAR =================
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
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: openMyActivity,
                    icon: const Icon(Icons.person_outline_rounded, size: 20),
                    label: const Text('My Activity'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: openPostHelp,
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text('Post Request'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      // ================= BODY =================
      body: RefreshIndicator(
        color: AppTheme.primary,
        onRefresh: () async {
          setState(() {
            loadRequests();
          });
          await loadUnreadNotificationCount();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            // ================= WELCOME MESSAGE + TERMS LINK =================
            FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome back, $userName',
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Connect with trusted neighbors nearby to request assistance or lend a hand in your local community.',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13.5,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Divider(height: 1, color: AppTheme.border),
                          const SizedBox(height: 11),
                          InkWell(
                            onTap: openTerms,
                            borderRadius: BorderRadius.circular(6),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  size: 16,
                                  color: AppTheme.primary,
                                ),
                                SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    'Read Terms & Community Rules',
                                    style: TextStyle(
                                      color: AppTheme.primary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 16,
                                  color: AppTheme.primary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ================= LIVE SUMMARY STRIP (NEIGHBORS ONLY) =================
                    FutureBuilder<List>(
                      future: requests,
                      builder: (context, snapshot) {
                        final allList = snapshot.data ?? [];
                        // Only count requests from other neighbors, excluding current user's own requests
                        final neighborOnlyList = allList.where((r) {
                          return UserSession.userId == null ||
                              r['userId'] != UserSession.userId;
                        }).toList();

                        final openCount = neighborOnlyList
                            .where((r) => (r['status'] ?? 'OPEN') == 'OPEN')
                            .length;
                        final activeCount = neighborOnlyList
                            .where((r) => r['status'] == 'ACCEPTED')
                            .length;
                        final solvedCount = neighborOnlyList
                            .where((r) => r['status'] == 'HELP_ACQUIRED')
                            .length;

                        return Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Row(
                            children: [
                              _statColumn(
                                count: '$openCount',
                                label: 'Open Needs',
                                dotColor: const Color(0xFFD97706),
                              ),
                              Container(
                                width: 1,
                                height: 28,
                                color: AppTheme.border,
                              ),
                              _statColumn(
                                count: '$activeCount',
                                label: 'In Progress',
                                dotColor: const Color(0xFF2563EB),
                              ),
                              Container(
                                width: 1,
                                height: 28,
                                color: AppTheme.border,
                              ),
                              _statColumn(
                                count: '$solvedCount',
                                label: 'Resolved',
                                dotColor: const Color(0xFF059669),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ================= SEARCH BAR =================
            TextField(
              controller: searchController,
              onChanged: (val) {
                searchRequests(val);
                setState(() {});
              },
              style: const TextStyle(
                fontSize: 14.5,
                color: AppTheme.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Search by title, category, or keyword...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppTheme.textSecondary,
                  size: 21,
                ),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 19),
                  onPressed: () {
                    searchController.clear();
                    searchRequests('');
                    setState(() {});
                  },
                )
                    : null,
              ),
            ),

            const SizedBox(height: 24),

            // ================= RECENT REQUESTS HEADER + FILTER =================
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Recent Requests',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                Material(
                  color: isFilterActive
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
                          color: isFilterActive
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
                            color: isFilterActive
                                ? AppTheme.primary
                                : AppTheme.textPrimary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isFilterActive ? selectedCategory : 'Filter',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isFilterActive
                                  ? AppTheme.primary
                                  : AppTheme.textPrimary,
                            ),
                          ),
                          if (isFilterActive) ...[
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

            const SizedBox(height: 14),

            // ================= NEIGHBORS' REQUEST LIST =================
            FutureBuilder<List>(
              future: requests,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.primary,
                        strokeWidth: 2.5,
                      ),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.dangerBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Unable to load requests. Please try again.',
                      style: TextStyle(
                        color: AppTheme.dangerText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }

                final allData = snapshot.data ?? [];

                // Exclude current user's requests (viewable in My Activity)
                // and apply active category filter
                final neighborRequests = allData.where((r) {
                  final bool isOtherUser =
                      UserSession.userId == null ||
                          r['userId'] != UserSession.userId;
                  final bool matchesCategory =
                      selectedCategory == 'All' ||
                          (r['category'] ?? 'Other') == selectedCategory;
                  return isOtherUser && matchesCategory;
                }).toList();

                if (neighborRequests.isEmpty) {
                  return Container(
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
                            Icons.inbox_outlined,
                            size: 26,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          isFilterActive
                              ? 'No neighbor requests in "$selectedCategory"'
                              : 'No neighbor requests found',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isFilterActive
                              ? 'Try selecting a different category or reset the filter.'
                              : 'Requests posted by your neighbors will appear here.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        if (isFilterActive) ...[
                          const SizedBox(height: 14),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                selectedCategory = 'All';
                              });
                            },
                            child: const Text(
                              'Show All Categories',
                              style: TextStyle(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }

                return Column(
                  children: neighborRequests
                      .map((request) => requestCard(request))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ================= STAT COLUMN HELPER =================
  Widget _statColumn({
    required String count,
    required String label,
    required Color dotColor,
  }) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                count,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ================= CATEGORY ICON HELPER =================
  IconData _getCategoryIcon(String category) {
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

  // ================= REQUEST CARD =================
  Widget requestCard(Map<String, dynamic> request) {
    final bool isOwner =
        UserSession.userId != null && request['userId'] == UserSession.userId;

    final bool isAcceptedHelper = UserSession.userId != null &&
        request['acceptedHelperId'] == UserSession.userId;

    final String title = request['title'] ?? 'Untitled';
    final String category = request['category'] ?? 'Other';
    final String status = request['status'] ?? 'OPEN';
    final bool canSeeLocation = isOwner || isAcceptedHelper;
    final String location = request['location'] ?? 'Unknown location';

    final IconData categoryIcon = _getCategoryIcon(category);

    Color statusBg;
    Color statusTextCol;
    String statusText;

    switch (status) {
      case 'ACCEPTED':
        statusBg = AppTheme.infoBg;
        statusTextCol = AppTheme.infoText;
        statusText = 'Accepted';
        break;
      case 'HELP_ACQUIRED':
        statusBg = AppTheme.successBg;
        statusTextCol = AppTheme.successText;
        statusText = 'Completed';
        break;
      default:
        statusBg = AppTheme.warningBg;
        statusTextCol = AppTheme.warningText;
        statusText = 'Open';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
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
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Metadata Row: Category Chip + Status Pill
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: statusTextCol,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: AppTheme.textPrimary,
                    height: 1.3,
                  ),
                ),

                const SizedBox(height: 12),
                const Divider(height: 1, color: AppTheme.border),
                const SizedBox(height: 10),

                // Footer Row: Location / Privacy + Chevron
                Row(
                  children: [
                    Icon(
                      canSeeLocation
                          ? Icons.location_on_outlined
                          : Icons.lock_outline_rounded,
                      color: canSeeLocation
                          ? AppTheme.textSecondary
                          : AppTheme.warningText,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        canSeeLocation
                            ? location
                            : 'Location visible after acceptance',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: canSeeLocation
                              ? AppTheme.textSecondary
                              : AppTheme.warningText,
                          fontSize: 12.5,
                          fontWeight: canSeeLocation
                              ? FontWeight.w400
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppTheme.textMuted,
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