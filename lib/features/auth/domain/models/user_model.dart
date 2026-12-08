import 'dart:convert';
import '../../../../core/constants/app_constants.dart';

class UserModel {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final int? tenantId;
  final String? companyName;
  final String? ownerName;
  final String? gstin;
  final String? address;
  final String? logoUrl;
  final int? remainingTrialDays;
  final String? referralCode;
  final int? referredBy;
  final String? usedReferralCode;
  final double walletBalance;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.tenantId,
    this.companyName,
    this.ownerName,
    this.gstin,
    this.address,
    this.logoUrl,
    this.remainingTrialDays,
    this.referralCode,
    this.referredBy,
    this.usedReferralCode,
    this.walletBalance = 0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) ?? 0 : 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString(),
      role: json['role']?.toString() ?? '',
      tenantId: json['tenant_id'] != null ? int.tryParse(json['tenant_id'].toString()) : null,
      companyName: json['company_name']?.toString(),
      ownerName: json['owner_name']?.toString(),
      gstin: json['gstin']?.toString(),
      address: json['address']?.toString(),
      logoUrl: AppConstants.getFileUrl(json['logo_url']?.toString()),
      remainingTrialDays: json['remaining_trial_days'] != null
          ? int.tryParse(json['remaining_trial_days'].toString())
          : null,
      referralCode: json['referral_code']?.toString(),
      referredBy: json['referred_by'] != null
          ? int.tryParse(json['referred_by'].toString())
          : null,
      usedReferralCode: json['used_referral_code']?.toString(),
      walletBalance: json['wallet_balance'] != null
          ? double.tryParse(json['wallet_balance'].toString()) ?? 0.0
          : 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'tenant_id': tenantId,
      'company_name': companyName,
      'owner_name': ownerName,
      'gstin': gstin,
      'address': address,
      'logo_url': logoUrl,
      'remaining_trial_days': remainingTrialDays,
      'referral_code': referralCode,
      'referred_by': referredBy,
      'used_referral_code': usedReferralCode,
      'wallet_balance': walletBalance,
    };
  }

  // Convert to JSON string
  String toJsonString() {
    return jsonEncode(toJson());
  }

  // Create from JSON string
  static UserModel? fromJsonString(String? jsonString) {
    if (jsonString == null || jsonString.isEmpty) return null;
    try {
      return UserModel.fromJson(jsonDecode(jsonString));
    } catch (e) {
      print('Error parsing user from JSON string: $e');
      return null;
    }
  }

  // Copy with method for updating user data
  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    int? tenantId,
    String? companyName,
    String? ownerName,
    String? gstin,
    String? address,
    String? logoUrl,
    int? remainingTrialDays,
    String? referralCode,
    int? referredBy,
    String? usedReferralCode,
    double? walletBalance,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      tenantId: tenantId ?? this.tenantId,
      companyName: companyName ?? this.companyName,
      ownerName: ownerName ?? this.ownerName,
      gstin: gstin ?? this.gstin,
      address: address ?? this.address,
      logoUrl: logoUrl ?? this.logoUrl,
      remainingTrialDays: remainingTrialDays ?? this.remainingTrialDays,
      referralCode: referralCode ?? this.referralCode,
      referredBy: referredBy ?? this.referredBy,
      usedReferralCode: usedReferralCode ?? this.usedReferralCode,
      walletBalance: walletBalance ?? this.walletBalance,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, role: $role)';
  }
}
