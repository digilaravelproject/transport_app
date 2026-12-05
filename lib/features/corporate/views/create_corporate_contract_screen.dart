import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_validators.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/utils/phone_helper.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_text.dart';
import '../../../core/widgets/app_input_field.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/vehicle_type_dropdown.dart';
import '../controllers/corporate_controller.dart';
import '../../../core/constants/app_text_constants.dart';
import '../domain/models/company_model.dart';
import '../domain/models/corporate_contract_request_model.dart';

class CreateCorporateContractScreen extends StatefulWidget {
  const CreateCorporateContractScreen({Key? key}) : super(key: key);

  @override
  State<CreateCorporateContractScreen> createState() => _CreateCorporateContractScreenState();
}

class _CreateCorporateContractScreenState extends State<CreateCorporateContractScreen> {
  final CorporateController controller = Get.find<CorporateController>();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _vendorNameController = TextEditingController();
  final TextEditingController _contractNameController = TextEditingController();
  final TextEditingController _contractNumberController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _monthlyAmountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  final selectedVehicleType = ''.obs;
  final selectedVehicleTypeId = Rxn<int>();
  final vehicleTypeError = Rxn<String>();

  String _dutyType = AppTextConstants.dailyCommute.tr;
  CompanyModel? _editVendor;
  bool get _isEdit => _editVendor != null;

  List<String> get _dutyTypes {
    final defaults = [
      AppTextConstants.dailyCommute.tr,
      AppTextConstants.eventTransfer.tr,
      AppTextConstants.customRoute.tr,
      AppTextConstants.schoolDuty.tr,
    ];
    if (_dutyType.isNotEmpty && !defaults.contains(_dutyType)) {
      return [_dutyType, ...defaults];
    }
    return defaults;
  }

  @override
  void initState() {
    super.initState();
    _editVendor = Get.arguments is CompanyModel ? Get.arguments as CompanyModel : null;
    if (_isEdit) {
      _prefillVendor(_editVendor!);
    }
  }

  void _prefillVendor(CompanyModel vendor) {
    _vendorNameController.text = vendor.name;
    _contractNameController.text = vendor.contractName ?? vendor.contactPerson ?? '';

    String phone = (vendor.phone ?? '').replaceAll(' ', '');
    if (phone.startsWith('+91')) {
      controller.selectedCountryCode.value = '+91';
      phone = phone.substring(3);
    } else if (phone.startsWith('91') && phone.length > 10) {
      controller.selectedCountryCode.value = '+91';
      phone = phone.substring(2);
    } else if (phone.startsWith('+') && phone.length > 10) {
      final splitIndex = phone.length - 10;
      controller.selectedCountryCode.value = phone.substring(0, splitIndex);
      phone = phone.substring(splitIndex);
    }
    _contractNumberController.text = phone;

    if (vendor.startDate != null) {
      _startDateController.text = DateFormat('yyyy-MM-dd').format(vendor.startDate!);
    }
    if (vendor.endDate != null) {
      _endDateController.text = DateFormat('yyyy-MM-dd').format(vendor.endDate!);
    }
    if (vendor.dutyType != null && vendor.dutyType!.trim().isNotEmpty) {
      _dutyType = vendor.dutyType!.trim();
    }
    selectedVehicleTypeId.value = int.tryParse(vendor.vehicleType ?? '');
    selectedVehicleType.value = vendor.vehicleTypeName ?? '';
    _quantityController.text = vendor.quantity > 0 ? vendor.quantity.toString() : '';
    if (vendor.monthlyAmount > 0) {
      _monthlyAmountController.text = vendor.monthlyAmount.truncateToDouble() == vendor.monthlyAmount
          ? vendor.monthlyAmount.toInt().toString()
          : vendor.monthlyAmount.toString();
    }
    _notesController.text = vendor.notes ?? '';
  }

  @override
  void dispose() {
    _vendorNameController.dispose();
    _contractNameController.dispose();
    _contractNumberController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _quantityController.dispose();
    _monthlyAmountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, TextEditingController dateController) async {
    final DateTime initial = DateTime.tryParse(dateController.text.trim()) ?? DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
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
      setState(() {
        dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
      // Clear error if dates are being selected
      _formKey.currentState?.validate();
    }
  }

  void _saveContract() async {
    // Clear previous custom errors
    vehicleTypeError.value = null;

    if (_formKey.currentState!.validate()) {
      // Custom validation for vehicle type
      if (selectedVehicleTypeId.value == null) {
        vehicleTypeError.value = AppTextConstants.pleaseSelectVehicleType.tr;
        return;
      }

      // Logical validation for dates (only validate end date if provided)
      final startDate = DateFormat('yyyy-MM-dd').parse(_startDateController.text.trim());
      final endDateText = _endDateController.text.trim();
      if (endDateText.isNotEmpty) {
        final endDate = DateFormat('yyyy-MM-dd').parse(endDateText);
        if (endDate.isBefore(startDate)) {
          CustomSnackbar.showError(AppTextConstants.endDateBeforeStartDateError.tr);
          return;
        }
      }

      final request = CorporateContractRequestModel(
        name: _contractNameController.text.trim(),
        vendorName: _vendorNameController.text.trim(),
        contractNumber: _contractNumberController.text.trim(),
        startDate: _startDateController.text.trim(),
        endDate: endDateText.isNotEmpty ? endDateText : null,
        dutyType: _dutyType,
        vehicleType: selectedVehicleTypeId.value ?? 0,
        quantity: int.tryParse(_quantityController.text) ?? 0,
        monthlyAmount: double.tryParse(_monthlyAmountController.text) ?? 0.0,
        notes: _notesController.text.trim(),
      );

      final success = _isEdit
          ? await controller.updateVendor(
              _editVendor!.id,
              request,
              clearEndDate: endDateText.isEmpty,
            )
          : await controller.createContract(request);
      if (success) {
        Get.back(result: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppHeader(
        title: _isEdit
            ? '${AppTextConstants.edit.tr} ${AppTextConstants.vendor.tr}'
            : AppTextConstants.createVendor.tr,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(AppTextConstants.vendorDetails.tr, style: AppTextStyle.subheading, color: AppColors.primaryColor),
                    const SizedBox(height: 8),
                    AppInputField(
                      controller: _vendorNameController,
                      label: AppTextConstants.vendorName.tr,
                      hint: AppTextConstants.enterVendorName.tr,
                      icon: Iconsax.building,
                      isRequired: true,
                      validator: (value) => (value == null || value.isEmpty) ? AppTextConstants.vendorNameRequired.tr : null,
                    ),
                    const SizedBox(height: 8),
                    AppInputField(
                      controller: _contractNameController,
                      label: AppTextConstants.contractName.tr,
                      hint: 'e.g. Employee Transport 2024',
                      icon: Icons.assignment_rounded,
                      isRequired: true,
                      validator: (value) => (value == null || value.isEmpty) ? AppTextConstants.contractNameRequired.tr : null,
                    ),
                    const SizedBox(height: 8),
                    Obx(() => AppInputField(
                      controller: _contractNumberController,
                      label: AppTextConstants.contractNumber.tr,
                      hint: 'Enter 10 digit number',
                      icon: Iconsax.call,
                      isRequired: true,
                      validator: AppValidators.validateMobile,
                      keyboardType: TextInputType.number,
                      phoneCode: controller.selectedCountryCode.value,
                      onPhoneCodeTap: () => PhoneHelper.showCountryPicker(
                        context: context,
                        selectedCode: controller.selectedCountryCode,
                      ),
                    )),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppInputField(
                            controller: _startDateController,
                            label: AppTextConstants.startDate.tr,
                            hint: 'YYYY-MM-DD',
                            icon: Iconsax.calendar_1,
                            readOnly: true,
                            onTap: () => _selectDate(context, _startDateController),
                            isRequired: true,
                            validator: (value) => (value == null || value.isEmpty) ? AppTextConstants.required.tr : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: AppInputField(
                            controller: _endDateController,
                            label: AppTextConstants.endDate.tr,
                            hint: 'YYYY-MM-DD',
                            icon: Icons.event_rounded,
                            readOnly: true,
                            onTap: () => _selectDate(context, _endDateController),
                            isRequired: false,
                            suffixIcon: _endDateController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textColorHint),
                                    onPressed: () {
                                      setState(() {
                                        _endDateController.clear();
                                      });
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildDropdown(AppTextConstants.dutyType.tr, _dutyType, _dutyTypes, (val) => setState(() => _dutyType = val!)),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Expanded(
                          flex: 2,
                          child: Obx(() => VehicleTypeDropdown(
                            selectedId: selectedVehicleTypeId,
                            errorText: vehicleTypeError.value,
                            onChanged: (id, displayName) {
                              selectedVehicleType.value = displayName;
                              vehicleTypeError.value = null; // Clear error on selection
                            },
                          )),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: AppInputField(
                            controller: _quantityController,
                            label: AppTextConstants.quantity.tr,
                            hint: '0',
                            icon: Iconsax.truck_fast,
                            keyboardType: TextInputType.number,
                            isRequired: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) return AppTextConstants.required.tr;
                              if (int.tryParse(value) == null) return AppTextConstants.invalid.tr;
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AppInputField(
                      controller: _monthlyAmountController,
                      label: AppTextConstants.monthlyPackage.tr,
                      hint: '₹ 0.00',
                      icon: Iconsax.card,
                      keyboardType: TextInputType.number,
                      isRequired: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) return AppTextConstants.required.tr;
                        if (double.tryParse(value) == null) return AppTextConstants.invalid.tr;
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    AppInputField(
                      controller: _notesController,
                      label: AppTextConstants.notes.tr,
                      hint: AppTextConstants.additionalNotesHint.tr,
                      icon: Icons.notes_rounded,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Obx(() => AppButton(
                text: _isEdit
                    ? '${AppTextConstants.update.tr} ${AppTextConstants.vendor.tr}'
                    : AppTextConstants.saveVendor.tr,
                isLoading: controller.isLoading.value,
                onPressed: _saveContract,
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(label, style: AppTextStyle.label),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.slate50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.slate200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.slate200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.primaryColor, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }
}
