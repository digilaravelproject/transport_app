import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum TransactionType { credit, debit }
enum TransactionStatus { completed, pending, rejected }

class WalletTransaction {
  final String id;
  final String title;
  final String subtitle;
  final int coins;
  final TransactionType type;
  final TransactionStatus status;
  final DateTime date;
  final String? payoutMethod;
  final String? payoutDetails;

  WalletTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.coins,
    required this.type,
    required this.status,
    required this.date,
    this.payoutMethod,
    this.payoutDetails,
  });
}

class WalletController extends GetxController {
  // Coin Balance (Compliant virtual reward currency: 1 Coin = ₹1)
  final RxInt coinBalance = 1500.obs;
  final RxInt totalEarnedCoins = 2250.obs;
  final RxInt pendingPayoutCoins = 0.obs;

  final RxString selectedFilter = 'All'.obs;
  final RxBool isSubmitting = false.obs;

  // Transactions list
  final RxList<WalletTransaction> transactions = <WalletTransaction>[
    WalletTransaction(
      id: 'TXN-9021',
      title: 'Referral Bonus (1st Purchase)',
      subtitle: 'From Rahul Sharma • Pro Annual Plan',
      coins: 1000,
      type: TransactionType.credit,
      status: TransactionStatus.completed,
      date: DateTime.now().subtract(const Duration(days: 2)),
    ),
    WalletTransaction(
      id: 'TXN-8812',
      title: 'Referral Bonus (2nd Renewal)',
      subtitle: 'From Amit Verma • Fleet Basic Plan',
      coins: 500,
      type: TransactionType.credit,
      status: TransactionStatus.completed,
      date: DateTime.now().subtract(const Duration(days: 5)),
    ),
    WalletTransaction(
      id: 'TXN-7420',
      title: 'Subscription Discount Redeemed',
      subtitle: 'Applied on DigiEmperor Pro Plan Renewal',
      coins: 500,
      type: TransactionType.debit,
      status: TransactionStatus.completed,
      date: DateTime.now().subtract(const Duration(days: 12)),
    ),
    WalletTransaction(
      id: 'TXN-6510',
      title: 'Referral Bonus (3rd Renewal)',
      subtitle: 'From Vikas Transports • Quarterly Plan',
      coins: 250,
      type: TransactionType.credit,
      status: TransactionStatus.completed,
      date: DateTime.now().subtract(const Duration(days: 18)),
    ),
  ].obs;

  List<WalletTransaction> get filteredTransactions {
    if (selectedFilter.value == 'Earned') {
      return transactions.where((t) => t.type == TransactionType.credit).toList();
    } else if (selectedFilter.value == 'Redeemed') {
      return transactions.where((t) => t.type == TransactionType.debit).toList();
    }
    return transactions;
  }

  /// Submit manual payout claim request
  Future<bool> submitManualPayoutRequest({
    required int coins,
    required String method,
    String? upiId,
    String? bankName,
    String? accountNo,
    String? ifsc,
    String? holderName,
  }) async {
    if (coins <= 0) {
      Get.snackbar('Invalid Amount', 'Please enter coins greater than 0',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return false;
    }

    if (coins > coinBalance.value) {
      Get.snackbar('Insufficient Coins', 'You only have ${coinBalance.value} coins available',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return false;
    }

    if (coins < 500) {
      Get.snackbar('Minimum Coins Required', 'Minimum redemption is 500 coins (₹500)',
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return false;
    }

    isSubmitting.value = true;
    await Future.delayed(const Duration(milliseconds: 900));

    // Deduct coins & record pending request
    coinBalance.value -= coins;
    pendingPayoutCoins.value += coins;

    final String details = method == 'UPI'
        ? 'UPI: $upiId'
        : '$bankName • A/C: ${accountNo != null && accountNo.length >= 4 ? accountNo.substring(accountNo.length - 4) : accountNo} • $ifsc';

    final newTxn = WalletTransaction(
      id: 'TXN-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      title: 'Manual Payout Claim ($method)',
      subtitle: details,
      coins: coins,
      type: TransactionType.debit,
      status: TransactionStatus.pending,
      date: DateTime.now(),
      payoutMethod: method,
      payoutDetails: details,
    );

    transactions.insert(0, newTxn);
    isSubmitting.value = false;
    return true;
  }
}
