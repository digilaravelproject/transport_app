import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text.dart';
import '../../../core/widgets/app_search_bar.dart';
import '../../../core/widgets/app_filter_chip.dart';
import '../../../routes/route_helper.dart';
import '../controllers/corporate_controller.dart';
import '../domain/models/company_model.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/constants/app_text_constants.dart';

class CompanyListScreen extends GetView<CorporateController> {
  const CompanyListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppHeader(
        title: AppTextConstants.vendors.tr,
        subtitle: AppTextConstants.manageCorporatePartners.tr,
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => Get.toNamed(RouteHelper.getCreateCorporateContractRoute())?.then((_) {
          controller.loadVendors(isRefresh: true);
        }),
        backgroundColor: AppColors.primaryColor,
        elevation: 4,
        icon: const Icon(Iconsax.add, color: Colors.white),
        label: AppText(AppTextConstants.addVendor.tr, style: AppTextStyle.body, color: Colors.white, fontWeight: FontWeight.bold),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                AppSearchBar(
                  hint: AppTextConstants.searchVendorHint.tr,
                  onChanged: (v) => controller.updateSearch(v),
                ),
                const SizedBox(height: 12),
                Obx(() => Row(
                  children: [
                    _buildFilterChip(AppTextConstants.all.tr, controller.selectedFilter.value == 'All'),
                    const SizedBox(width: 8),
                    _buildFilterChip(AppTextConstants.active.tr, controller.selectedFilter.value == 'Active'),
                    const SizedBox(width: 8),
                    _buildFilterChip(AppTextConstants.inactive.tr, controller.selectedFilter.value == 'Inactive'),
                  ],
                )
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.companies.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (controller.filteredCompanies.isEmpty) {
                final bool isSearching = controller.searchQuery.value.isNotEmpty;
                final bool isFiltered = controller.selectedFilter.value != 'All';
                
                String emptyTitle = AppTextConstants.noVendorsFound.tr;
                String emptySubtitle = AppTextConstants.noVendorsFound.tr;
                
                if (isSearching) {
                  emptyTitle = AppTextConstants.noMatchingVendors.tr;
                  emptySubtitle = AppTextConstants.noMatchingVendors.tr;
                } else if (isFiltered) {
                  emptyTitle = controller.selectedFilter.value == 'Active' 
                      ? AppTextConstants.noActiveVendors.tr 
                      : AppTextConstants.noInactiveVendors.tr;
                  emptySubtitle = emptyTitle;
                }

                return RefreshIndicator(
                  onRefresh: () => controller.loadVendors(isRefresh: true),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: AppEmptyState(
                        title: emptyTitle,
                        subtitle: emptySubtitle,
                        icon: isSearching ? Iconsax.search_status : Iconsax.building_3,
                        actionLabel: null,
                        onActionPressed: null,
                      ),
                    ),
                  ),
                );
              }
              
              return RefreshIndicator(
                onRefresh: () => controller.loadVendors(isRefresh: true),
                child: NotificationListener<ScrollNotification>(
                  onNotification: (ScrollNotification scrollInfo) {
                    if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
                      controller.loadVendors();
                    }
                    return false;
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: controller.filteredCompanies.length + (controller.isMoreLoading.value ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index < controller.filteredCompanies.length) {
                        final company = controller.filteredCompanies[index];
                        return _CompanyCard(company: company);
                      } else {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(8.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                    },
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return GestureDetector(
      onTap: () => controller.setFilter(label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primaryColor : AppColors.slate200),
          boxShadow: isSelected ? [BoxShadow(color: AppColors.primaryColor.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
        ),
        child: AppText(
          label,
          style: AppTextStyle.caption,
          color: isSelected ? Colors.white : AppColors.textColorSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
    );
  }
}

class _CompanyCard extends StatelessWidget {
  final CompanyModel company;

  const _CompanyCard({required this.company});

  @override
  Widget build(BuildContext context) {
    final bool isActive = company.isActive;
    
    return AppCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.zero,
      onTap: () => Get.toNamed(RouteHelper.getContractDetailsRoute(), arguments: company),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: isActive ? AppColors.successColor : AppColors.slate300,
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primaryLight,
                          child: AppText(
                            company.name.isNotEmpty ? company.name.substring(0, 1).toUpperCase() : 'V',
                            style: AppTextStyle.subheading,
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(company.name, style: AppTextStyle.subheading, fontSize: 17, fontWeight: FontWeight.bold),
                              AppText(company.dutyType ?? AppTextConstants.corporatePartner.tr, style: AppTextStyle.caption, color: AppColors.textColorSecondary),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Get.dialog(
                              AlertDialog(
                                title: AppText(AppTextConstants.changeStatus.tr, style: AppTextStyle.subheading, fontWeight: FontWeight.bold),
                                content: AppText(isActive 
                                    ? AppTextConstants.deactivateVendorConfirm.tr 
                                    : AppTextConstants.activateVendorConfirm.tr),
                                actions: [
                                  TextButton(
                                    onPressed: () => Get.back(),
                                    child: AppText(AppTextConstants.cancel.tr, color: AppColors.textColorSecondary),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Get.back();
                                      Get.find<CorporateController>().toggleVendorStatus(company.id);
                                    },
                                    child: AppText(isActive ? AppTextConstants.deactivate.tr : AppTextConstants.activate.tr, 
                                      color: isActive ? AppColors.errorColor : AppColors.successColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: _buildStatusBadge(isActive),
                        ),
                        const SizedBox(width: 2),
                        PopupMenuButton<String>(
                          icon: const Icon(
                            Icons.more_vert,
                            color: AppColors.textColorSecondary,
                            size: 20,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          onSelected: (String value) {
                            if (value == 'edit') {
                              Get.toNamed(
                                RouteHelper.getCreateCorporateContractRoute(),
                                arguments: company,
                              )?.then((_) => Get.find<CorporateController>().loadVendors(isRefresh: true));
                            } else if (value == 'view') {
                              Get.toNamed(
                                RouteHelper.getContractDetailsRoute(),
                                arguments: company,
                              );
                            } else if (value == 'extend') {
                              _showExtendDateBottomSheet(context, company);
                            }
                          },
                          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                            PopupMenuItem<String>(
                              value: 'edit',
                              child: Row(
                                children: [
                                  const Icon(Iconsax.edit_2, size: 17, color: AppColors.primaryColor),
                                  const SizedBox(width: 10),
                                  AppText(AppTextConstants.edit.tr, fontSize: 13, fontWeight: FontWeight.w500),
                                ],
                              ),
                            ),
                            PopupMenuItem<String>(
                              value: 'view',
                              child: Row(
                                children: [
                                  const Icon(Iconsax.eye, size: 17, color: Color(0xFF2563EB)),
                                  const SizedBox(width: 10),
                                  const AppText('View Details', fontSize: 13, fontWeight: FontWeight.w500),
                                ],
                              ),
                            ),
                            const PopupMenuItem<String>(
                              value: 'extend',
                              child: Row(
                                children: [
                                  Icon(Iconsax.calendar_add, size: 17, color: Color(0xFF059669)),
                                  SizedBox(width: 10),
                                  AppText(
                                    'Extend Date',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF059669),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoItem(Iconsax.user, AppTextConstants.contact.tr, company.contactPerson ?? 'N/A'),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildInfoItem(Iconsax.call, AppTextConstants.phone.tr, company.phone.toString()),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildInfoItem(
                            Iconsax.calendar_1,
                            AppTextConstants.endDate.tr,
                            company.endDate != null
                                ? DateFormat('yyyy-MM-dd').format(company.endDate!)
                                : 'Ongoing',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showExtendDateBottomSheet(BuildContext context, CompanyModel company) {
    final CorporateController controller = Get.find<CorporateController>();
    final DateTime baseDate = company.endDate ?? company.startDate ?? DateTime.now();
    final Rx<DateTime> selectedDate = DateTime(
      baseDate.year,
      baseDate.month + 1,
      baseDate.day,
    ).obs;
    final RxString selectedPreset = '+1 Month'.obs;

    String formatDate(DateTime? d) => d != null ? DateFormat('yyyy-MM-dd').format(d) : 'Not Set';

    DateTime addMonths(DateTime date, int months) {
      final int targetMonth = date.month + months;
      final int year = date.year + (targetMonth - 1) ~/ 12;
      final int month = ((targetMonth - 1) % 12) + 1;
      final int lastDayOfMonth = DateTime(year, month + 1, 0).day;
      final int day = date.day > lastDayOfMonth ? lastDayOfMonth : date.day;
      return DateTime(year, month, day);
    }

    final presets = <({String label, DateTime Function(DateTime) calc})>[
      (label: '+15 Days', calc: (d) => d.add(const Duration(days: 15))),
      (label: '+1 Month', calc: (d) => addMonths(d, 1)),
      (label: '+3 Months', calc: (d) => addMonths(d, 3)),
      (label: '+6 Months', calc: (d) => addMonths(d, 6)),
      (label: '+1 Year', calc: (d) => addMonths(d, 12)),
    ];

    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: AppColors.slate200,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF059669).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Iconsax.calendar_add,
                        color: Color(0xFF059669),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AppText(
                            'Extend End Date',
                            style: AppTextStyle.subheading,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                          const SizedBox(height: 2),
                          AppText(
                            company.name,
                            style: AppTextStyle.caption,
                            color: AppColors.textColorSecondary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close_rounded, color: AppColors.textColorHint),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Current Period Info
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.slate50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.slate200),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              AppTextConstants.startDate.tr,
                              style: AppTextStyle.caption,
                              fontSize: 11,
                              color: AppColors.textColorSecondary,
                            ),
                            const SizedBox(height: 2),
                            AppText(
                              formatDate(company.startDate),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 28, color: AppColors.slate200),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              'Current ${AppTextConstants.endDate.tr}',
                              style: AppTextStyle.caption,
                              fontSize: 11,
                              color: AppColors.textColorSecondary,
                            ),
                            const SizedBox(height: 2),
                            AppText(
                              formatDate(company.endDate),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: company.endDate != null
                                  ? AppColors.textColorPrimary
                                  : AppColors.textColorHint,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Quick Extend Presets
                const AppText(
                  'Quick Extend',
                  style: AppTextStyle.label,
                  fontSize: 12,
                ),
                const SizedBox(height: 8),
                Obx(() => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: presets.map((preset) {
                    final isSelected = selectedPreset.value == preset.label;
                    return InkWell(
                      onTap: () {
                        selectedPreset.value = preset.label;
                        selectedDate.value = preset.calc(baseDate);
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF059669) : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF059669) : AppColors.slate200,
                          ),
                        ),
                        child: Text(
                          preset.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : AppColors.textColorPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                )),
                const SizedBox(height: 16),

                // New End Date Picker
                const AppText(
                  'New End Date',
                  style: AppTextStyle.label,
                  fontSize: 12,
                ),
                const SizedBox(height: 6),
                Obx(() => InkWell(
                  onTap: () async {
                    final firstAllowed = company.startDate ?? DateTime(2000);
                    final initial = selectedDate.value.isBefore(firstAllowed)
                        ? firstAllowed
                        : selectedDate.value;
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: initial,
                      firstDate: firstAllowed,
                      lastDate: DateTime(2101),
                      builder: (ctx, child) {
                        return Theme(
                          data: Theme.of(ctx).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: AppColors.primaryColor,
                              onPrimary: Colors.white,
                              onSurface: AppColors.textColorPrimary,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null) {
                      selectedPreset.value = '';
                      selectedDate.value = picked;
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: AppColors.slate50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primaryColor.withValues(alpha: 0.45)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Iconsax.calendar_1, size: 18, color: AppColors.primaryColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            formatDate(selectedDate.value),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textColorPrimary,
                            ),
                          ),
                        ),
                        const AppText(
                          'Change',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryColor,
                        ),
                      ],
                    ),
                  ),
                )),
                const SizedBox(height: 20),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: AppColors.slate200),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: AppText(
                          AppTextConstants.cancel.tr,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textColorSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Obx(() => AppButton(
                        text: 'Extend Date',
                        isLoading: controller.isLoading.value,
                        onPressed: () async {
                          if (company.startDate != null &&
                              selectedDate.value.isBefore(company.startDate!)) {
                            CustomSnackbar.showError(
                              AppTextConstants.endDateBeforeStartDateError.tr,
                            );
                            return;
                          }
                          final formatted = formatDate(selectedDate.value);
                          final success = await controller.extendVendorDate(company, formatted);
                          if (success) {
                            Get.back();
                          }
                        },
                      )),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: AppColors.textColorSecondary),
            const SizedBox(width: 4),
            AppText(label, style: AppTextStyle.caption, color: AppColors.textColorSecondary, fontSize: 10),
          ],
        ),
        const SizedBox(height: 2),
        AppText(value, style: AppTextStyle.body, fontSize: 13, fontWeight: FontWeight.w600, maxLines: 1),
      ],
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    final Color color = isActive ? AppColors.successColor : AppColors.errorColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isActive ? Iconsax.tick_circle : Iconsax.close_circle, size: 10, color: color),
          const SizedBox(width: 4),
          AppText(
            isActive ? AppTextConstants.active.tr : AppTextConstants.inactive.tr,
            style: AppTextStyle.caption,
            fontSize: 9,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ],
      ),
    );
  }
}
