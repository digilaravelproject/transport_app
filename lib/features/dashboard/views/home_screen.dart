import 'package:credit_debit/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../routes/route_helper.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/language_button.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/app_list_tile.dart';
import '../../../core/widgets/app_text.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../../core/constants/app_text_constants.dart';
import '../controllers/home_controller.dart';
import '../domain/models/home_stats_model.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({Key? key}) : super(key: key);

  final HomeController controller = Get.put(HomeController());

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppTextConstants.goodMorning.tr;
    if (hour < 17) return AppTextConstants.goodAfternoon.tr;
    return AppTextConstants.goodEvening.tr;
  }

  String _formatTime(String createdAt) {
    try {
      final DateTime dateTime = DateTime.parse(createdAt).toLocal();
      final DateTime now = DateTime.now();
      final Duration difference = now.difference(dateTime);

      if (difference.inMinutes < 60) {
        return '${difference.inMinutes}${AppTextConstants.minuteAgo.tr}';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}${AppTextConstants.hourAgo.tr}';
      } else {
        return DateFormat('dd MMM, hh:mm a').format(dateTime);
      }
    } catch (e) {
      return createdAt;
    }
  }

  IconData _getActivityIcon(String type) {
    switch (type.toLowerCase()) {
      case 'finance':
        return Iconsax.wallet_3;
      case 'lead':
        return Iconsax.user_search;
      case 'trip':
        return Iconsax.bus;
      default:
        return Iconsax.notification;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return AppScaffold(
      useScaffold: false,
      safeArea: false,
      body: Container(
        color: Colors.white,
        child: RefreshIndicator(
          onRefresh: () => controller.refreshData(),
          color: AppColors.primaryColor,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Obx(() {
                                final userName = authController.currentUser.value?.ownerName ?? 'Partner';
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText(
                                      AppTextConstants.hello.tr,
                                      style: AppTextStyle.heading,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textColorPrimary,
                                    ),
                                    AppText(
                                      '$userName!',
                                      style: AppTextStyle.heading,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textColorPrimary,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                );
                              }),
                            ),
                            const LanguageButton(compact: true),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => Get.toNamed(RouteHelper.getMembershipRoute()),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: AppColors.primaryColor, width: 1.5),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.03),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Iconsax.crown, color: AppColors.primaryColor, size: 14),
                                    const SizedBox(width: 4),
                                    AppText(
                                      AppTextConstants.pro.tr,
                                      style: AppTextStyle.caption,
                                      color: AppColors.primaryColor,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.black.withOpacity(0.05)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: IconButton(
                                icon: const Icon(Iconsax.notification, color: AppColors.textColorPrimary, size: 22),
                                onPressed: () => Get.toNamed(RouteHelper.getNotificationsRoute()),
                                padding: const EdgeInsets.all(10),
                                constraints: const BoxConstraints(),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        AppText(
                          AppTextConstants.manageSalesSubtitle.tr,
                          style: AppTextStyle.caption,
                          color: AppColors.textColorSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                        const SizedBox(height: 20),
                        
                        // ── Search Bar ──────────────────────────────────────────
                        GestureDetector(
                          onTap: () => Get.toNamed(RouteHelper.getSearchRoute()),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: Colors.black.withOpacity(0.08)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Iconsax.search_normal, color: AppColors.textColorPrimary, size: 20),
                                const SizedBox(width: 12),
                                AppText(
                                  AppTextConstants.searchUpdate.tr,
                                  style: AppTextStyle.caption,
                                  color: AppColors.textColorSecondary,
                                  fontSize: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Hero Update Card ───────────────────────────────────
                      _HeroCard(),
                      const SizedBox(height: 20),
                      
                      // ── Stats Grid ──────────────────────────────────────────
                      Obx(() {
                        final s = controller.stats.value;
                        return GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.95,
                          children: [
                            _StatCard(
                              label: AppTextConstants.todayTrips.tr,
                              value: s != null ? s.todayTrips.toString().padLeft(2, '0') : '--',
                              trend: s != null ? '+12% ${AppTextConstants.fromYesterday.tr}' : '',
                              isPositive: true,
                              icon: Iconsax.bus,
                              color: AppColors.primaryColor,
                              onTap: () => Get.toNamed('/trip-list'),
                            ),
                            _StatCard(
                              label: AppTextConstants.dailyRevenue.tr,
                              value: s != null ? NumberFormat('#,###').format(s.dailyRevenue) : '--',
                              trend: s != null ? '+24% ${AppTextConstants.fromLastWeek.tr}' : '',
                              isPositive: true,
                              icon: Iconsax.wallet_3,
                              color: AppColors.primaryColor,
                              isCurrency: true,
                              onTap: () => Get.toNamed('/reports-dashboard'),
                            ),
                            _StatCard(
                              label: AppTextConstants.pendingLeads.tr,
                              value: s != null ? s.pendingLeads.toString() : '--',
                              trend: s != null ? '+5% ${AppTextConstants.thisMonthTrend.tr}' : '',
                              isPositive: true,
                              icon: Iconsax.user_add,
                              color: AppColors.primaryColor,
                              onTap: () => Get.toNamed('/leadList'),
                            ),
                            _StatCard(
                              label: AppTextConstants.activeVehicles.tr,
                              value: s != null ? s.activeVehicles.toString() : '--',
                              trend: AppTextConstants.allSystemsNormal.tr,
                              isPositive: true,
                              icon: Iconsax.truck_fast,
                              color: AppColors.primaryColor,
                              onTap: () => Get.toNamed('/vehicle-list'),
                            ),
                          ],
                        );
                      }),

                      const SizedBox(height: 24),

                      // ── Quick Actions ────────────────────────────────────────
                      SectionHeader(
                        title: AppTextConstants.quickActions.tr,
                        padding: const EdgeInsets.only(top: 12, bottom: 12),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        clipBehavior: Clip.none,
                        child: Row(
                          children: [
                            _QuickAction(
                              label: AppTextConstants.createLead.tr,
                              icon: Iconsax.user_add,
                              onTap: () => Get.toNamed(RouteHelper.getCreateLeadRoute()),
                            ),
                            _QuickAction(
                              label: AppTextConstants.createTrip.tr,
                              icon: Iconsax.routing_2,
                              onTap: () => Get.toNamed(RouteHelper.getCreateTripRoute()),
                            ),
                            _QuickAction(
                              label: AppTextConstants.addVehicle.tr,
                              icon: Iconsax.bus,
                              onTap: () => Get.toNamed(RouteHelper.getAddVehicleRoute()),
                            ),
                            _QuickAction(
                              label: AppTextConstants.addDriver.tr,
                              icon: Iconsax.profile_add,
                              onTap: () => Get.toNamed(RouteHelper.getAddStaffRoute()),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Recent Activity ──────────────────────────────────
                      SectionHeader(
                        title: AppTextConstants.recentActivity.tr,
                        actionLabel: AppTextConstants.seeAll.tr,
                        onActionPressed:() => Get.toNamed(RouteHelper.getNotificationsRoute()),
                        padding: const EdgeInsets.only(top: 12, bottom: 12),
                      ),
                      const SizedBox(height: 8),
                      Obx(() {
                        final s = controller.stats.value;
                        if (s == null || s.recentActivity.isEmpty) {
                          return Center(child: Padding(
                            padding: const EdgeInsets.only(top: 12,bottom: 12),
                            child: AppText(AppTextConstants.noRecentActivity.tr, style: AppTextStyle.caption),
                          ));
                        }
                        
                        return Column(
                          children: s.recentActivity.take(5).map((activity) {
                            return _TransactionTile(
                              title: activity.title,
                              subtitle: '${activity.message} • ${_formatTime(activity.createdAt)}',
                              icon: _getActivityIcon(activity.type),
                              status: activity.type.toUpperCase(),
                              statusColor: activity.type == 'finance' ? Colors.green : AppColors.primaryColor,
                              transactionId: '${AppTextConstants.idLabel.tr}: ${activity.id}',
                              onTap: () {
                                Get.toNamed(
                                  RouteHelper.getNotificationDetailsRoute(),
                                  arguments: activity,
                                );
                               // if (activity.type == 'finance' && activity.data != null) {
                                  // Navigate to transaction if needed
                               // }
                              },
                            );
                          }).toList(),
                        );
                      }),
                      
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatefulWidget {
  @override
  State<_HeroCard> createState() => _HeroCardState();
}

class _HeroCardState extends State<_HeroCard> {
  String _selectedFilter = AppTextConstants.thisWeek.tr;

  void _setFilter(String filterKey, String filterLabel) {
    Navigator.of(context).pop(); // Close bottom sheet safely
    setState(() {
      _selectedFilter = filterLabel;
    });
    
    // Optional snackbar
    Get.snackbar(
      AppTextConstants.filterApplied.tr,
      '${AppTextConstants.showingStatisticsFor.tr} $filterLabel',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.black87,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0F2E25), // Exact dark green
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            // Header Row
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEF4444), // Soft vibrant red
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                AppText(
                  AppTextConstants.updateLabel.tr,
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () {
                    Get.bottomSheet(
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(24),
                            topRight: Radius.circular(24),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              AppTextConstants.filterStatistics.tr,
                              style: AppTextStyle.heading,
                              fontSize: 20,
                            ),
                            const SizedBox(height: 24),
                            _buildFilterOption(AppTextConstants.today.tr, Iconsax.calendar_1, _selectedFilter == AppTextConstants.today.tr, () => _setFilter('today', AppTextConstants.today.tr)),
                            _buildFilterOption(AppTextConstants.thisWeek.tr, Iconsax.calendar_2, _selectedFilter == AppTextConstants.thisWeek.tr, () => _setFilter('this_week', AppTextConstants.thisWeek.tr)),
                            _buildFilterOption(AppTextConstants.thisMonth.tr, Iconsax.calendar, _selectedFilter == AppTextConstants.thisMonth.tr, () => _setFilter('this_month', AppTextConstants.thisMonth.tr)),
                            _buildFilterOption(AppTextConstants.thisYear.tr, Iconsax.calendar_tick, _selectedFilter == AppTextConstants.thisYear.tr, () => _setFilter('this_year', AppTextConstants.thisYear.tr)),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    child: const Icon(Icons.more_horiz, color: Colors.white, size: 24),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Date
            AppText(
              DateFormat('MMMM dd, yyyy').format(DateTime.now()),
              color: const Color(0xFF9CA3AF), // Muted grey
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            
            const SizedBox(height: 16), // Increased top margin for text
            
          // Main Statement
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 20, // Reduced from 24
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontFamily: 'Outfit', // Or default if Outfit isn't loaded
                height: 1.4, // Increased line-height slightly to compensate
                letterSpacing: -0.3,
              ),
              children: [
                TextSpan(text: '${AppTextConstants.fleetUtilizationMessage.tr} '),
                const TextSpan(
                  text: '15%',
                  style: TextStyle(color: Color(0xFF10B981)), // Vibrant neon green
                ),
                TextSpan(text: '\n${_selectedFilter.toLowerCase()}'),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Action Button
          GestureDetector(
            onTap: () => Get.toNamed(RouteHelper.getReportsDashboardRoute()),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppText(
                  AppTextConstants.seeStatistics.tr,
                  color: const Color(0xFFD1D5DB), // Light grey text
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                const SizedBox(width: 6),
                const Icon(Icons.north_east, color: Color(0xFFD1D5DB), size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildFilterOption(String title, IconData icon, bool isSelected, VoidCallback onTap) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryColor.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppColors.primaryColor.withOpacity(0.3) : Colors.black.withOpacity(0.05),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: isSelected ? AppColors.primaryColor : AppColors.textColorSecondary, size: 20),
          const SizedBox(width: 16),
          AppText(
            title,
            style: AppTextStyle.body,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppColors.primaryColor : AppColors.textColorPrimary,
          ),
          const Spacer(),
          if (isSelected)
            const Icon(Icons.check_circle, color: AppColors.primaryColor, size: 20),
        ],
      ),
    ),
  );
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String trend;
  final bool isPositive;
  final IconData icon;
  final Color color;
  final bool isCurrency;
  final VoidCallback? onTap;

  const _StatCard({
    required this.label,
    required this.value,
    required this.trend,
    required this.isPositive,
    required this.icon,
    required this.color,
    this.isCurrency = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 16),
                ),
                // Removed 3-dot icon as requested
              ],
            ),
            const SizedBox(height: 8),
            AppText(
              label,
              color: AppColors.textColorSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            const SizedBox(height: 2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isCurrency)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: AppText(
                      '₹',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (isCurrency) const SizedBox(width: 2),
                Expanded(
                  child: AppText(
                    value,
                    style: AppTextStyle.heading,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  isPositive ? Iconsax.trend_up : Iconsax.trend_down,
                  color: isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                  size: 16,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: AppText(
                    trend,
                    color: isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.02),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryColor.withOpacity(0.12),
                    AppColors.primaryColor.withOpacity(0.04),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primaryColor, size: 26),
            ),
            const SizedBox(height: 16),
            AppText(
              label,
              style: AppTextStyle.caption,
              fontWeight: FontWeight.w700,
              align: TextAlign.center,
              fontSize: 13,
              color: AppColors.textColorPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String status;
  final Color statusColor;
  final String transactionId;
  final VoidCallback onTap;

  const _TransactionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.status,
    required this.statusColor,
    required this.transactionId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.03),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFF062D24), size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    title,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColorPrimary,
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    subtitle,
                    fontSize: 12,
                    color: AppColors.textColorSecondary,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AppText(
                  status,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
                const SizedBox(height: 4),
                AppText(
                  transactionId,
                  fontSize: 11,
                  color: AppColors.textColorSecondary.withOpacity(0.6),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
