import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import '../../../core/services/translations/localization_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../routes/route_helper.dart';
import '../controllers/wallet_controller.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  String _getText(String key) {
    final lang = Get.find<LocalizationController>().currentLanguageCode;
    final Map<String, Map<String, String>> dict = {
      'en_US': {
        'page_title': 'Reward Wallet',
        'page_subtitle': 'Coins & Referral Cashback',
        'badge_compliance': 'VIRTUAL REWARD CREDITS',
        'balance_label': 'AVAILABLE REWARD COINS',
        'equiv_label': 'Equivalent Value',
        'btn_redeem': 'Claim / Redeem Coins',
        'btn_use_sub': 'Use on Subscription',
        'stat_earned': 'Total Earned',
        'stat_pending': 'Under Review',
        'stat_rate': 'Conversion',
        'rate_val': '1 Coin = ₹1',
        'history_title': 'Coins Transaction History',
        'filter_all': 'All',
        'filter_earned': 'Earned (+)',
        'filter_redeemed': 'Redeemed (-)',
        'note_title': 'Reward Coins Policy & Guidelines',
        'note_tag': 'TERMS',
        'view_rules': 'Rules ▾',
        'hide_rules': 'Hide ▴',
        'note_1': 'Coins are earned through the Partner Referral Program (50% on 1st purchase, 25% on 2nd, 25% on 3rd).',
        'note_2': '1 Reward Coin has an equivalent value of ₹1 promotional credit.',
        'note_3': 'Coins can be used for 100% instant discounts on subscription plans or claimed via manual bank/UPI payout.',
        'note_4': 'Minimum redemption threshold is 500 Coins (₹500).',
        'note_5': 'Manual payout requests are verified and processed within 24 to 48 business hours by the admin.',
        'sheet_title': 'Claim Reward Coins (Payout)',
        'sheet_sub': 'Coins will be transferred after admin verification',
        'coins_input_label': 'Coins to Redeem',
        'coins_input_hint': 'Min. 500 coins',
        'method_upi': 'UPI Transfer',
        'method_bank': 'Bank Account',
        'upi_hint': 'Enter UPI ID (e.g. 9876543210@upi)',
        'bank_name': 'Bank Name',
        'account_no': 'Account Number',
        'ifsc_code': 'IFSC Code',
        'holder_name': 'Account Holder Name',
        'submit_claim': 'Submit Payout Request',
        'claim_success': 'Payout request submitted successfully! Under review.',
      },
      'hi_IN': {
        'page_title': 'रिवॉर्ड वॉलेट',
        'page_subtitle': 'कॉइन्स और रेफरल कैशबैक',
        'badge_compliance': 'वर्चुअल रिवॉर्ड क्रेडिट्स',
        'balance_label': 'उपलब्ध रिवॉर्ड कॉइन्स',
        'equiv_label': 'समतुल्य मूल्य',
        'btn_redeem': 'कॉइन्स रिडीम / क्लेम करें',
        'btn_use_sub': 'प्लान में इस्तेमाल करें',
        'stat_earned': 'कुल अर्जित',
        'stat_pending': 'समीक्षाधीन',
        'stat_rate': 'कन्वर्जन दर',
        'rate_val': '1 कॉइन = ₹1',
        'history_title': 'कॉइन लेनदेन इतिहास',
        'filter_all': 'सभी',
        'filter_earned': 'अर्जित (+)',
        'filter_redeemed': 'खर्च (-)',
        'note_title': 'रिवॉर्ड कॉइन नियम एवं शर्तें (Policy Notes)',
        'note_tag': 'नियम',
        'view_rules': 'नियम देखें ▾',
        'hide_rules': 'छिपाएं ▴',
        'note_1': 'कॉइन्स पार्टनर रेफरल प्रोग्राम से मिलते हैं (1st खरीद पर 50%, 2nd पर 25%, 3rd पर 25%)।',
        'note_2': '1 रिवॉर्ड कॉइन का मूल्य ₹1 के बराबर प्रमोशनल क्रेडिट होता है।',
        'note_3': 'कॉइन्स का उपयोग ऐप के सब्सक्रिप्शन प्लान में 100% छूट के लिए या मैन्युअल बैंक/UPI पेआउट के लिए किया जा सकता है।',
        'note_4': 'न्यूनतम रिडेम्पशन सीमा 500 कॉइन्स (₹500) है।',
        'note_5': 'मैन्युअल पेआउट रिक्वेस्ट एडमिन द्वारा 24 से 48 कार्य घंटों में सत्यापित और ट्रांसफर की जाती है।',
        'sheet_title': 'रिवॉर्ड कॉइन्स क्लेम करें (पेआउट)',
        'sheet_sub': 'एडमिन सत्यापन के बाद राशि ट्रांसफर की जाएगी',
        'coins_input_label': 'रिडीम करने के लिए कॉइन्स',
        'coins_input_hint': 'कम से कम 500 कॉइन्स',
        'method_upi': 'यूपीआई ट्रांसफर',
        'method_bank': 'बैंक खाता',
        'upi_hint': 'UPI ID दर्ज करें (उदा. 9876543210@upi)',
        'bank_name': 'बैंक का नाम',
        'account_no': 'खाता संख्या',
        'ifsc_code': 'IFSC कोड',
        'holder_name': 'खाताधारक का नाम',
        'submit_claim': 'पेआउट रिक्वेस्ट सबमिट करें',
        'claim_success': 'पेआउट रिक्वेस्ट सफलतापूर्वक दर्ज हो गई! समीक्षाधीन है।',
      },
      'mr_IN': {
        'page_title': 'रिवॉर्ड वॉलेट',
        'page_subtitle': 'कॉइन्स आणि रेफरल कॅशबॅक',
        'badge_compliance': 'व्हर्च्युअल रिवॉर्ड क्रेडिट्स',
        'balance_label': 'उपलब्ध रिवॉर्ड कॉइन्स',
        'equiv_label': 'समतुल्य मूल्य',
        'btn_redeem': 'कॉइन्स क्लेम / रिडीम करा',
        'btn_use_sub': 'प्लॅनमध्ये वापरा',
        'stat_earned': 'एकूण मिळालेले',
        'stat_pending': 'प्रलंबित',
        'stat_rate': 'रूपांतरण दर',
        'rate_val': '1 कॉइन = ₹1',
        'history_title': 'कॉइन व्यवहार इतिहास',
        'filter_all': 'सर्व',
        'filter_earned': 'मिळालेले (+)',
        'filter_redeemed': 'वापरलेले (-)',
        'note_title': 'रिवॉर्ड कॉइन अटी आणि नियम',
        'note_tag': 'नियम',
        'view_rules': 'नियम पहा ▾',
        'hide_rules': 'लपवा ▴',
        'note_1': 'कॉइन्स पार्टनर रेफरल प्रोग्राममधून मिळतात (1st खरेदीवर 50%, 2nd वर 25%, 3rd वर 25%).',
        'note_2': '1 रिवॉर्ड कॉइनचे मूल्य ₹1 समतुल्य आहे.',
        'note_3': 'कॉइन्स सबस्क्रिप्शन प्लॅनवर थेट सवलत म्हणून किंवा मॅन्युअल बँक/UPI द्वारे क्लेम करता येतात.',
        'note_4': 'किमान रिडेम्पशन 500 कॉइन्स (₹500) आहे.',
        'note_5': 'मॅन्युअल पेआउट विनंती 24 ते 48 तासांत ॲडमिनद्वारे तपासली जाते.',
        'sheet_title': 'रिवॉर्ड कॉइन्स क्लेम करा',
        'sheet_sub': 'सत्यापनानंतर रक्कम ट्रान्सफर केली जाईल',
        'coins_input_label': 'रिडीम करायचे कॉइन्स',
        'coins_input_hint': 'किमान 500 कॉइन्स',
        'method_upi': 'UPI ट्रान्सफर',
        'method_bank': 'बँक खाते',
        'upi_hint': 'UPI ID टाका (उदा. 9876543210@upi)',
        'bank_name': 'बँकेचे नाव',
        'account_no': 'खाते क्रमांक',
        'ifsc_code': 'IFSC कोड',
        'holder_name': 'खातेधारकाचे नाव',
        'submit_claim': 'पेआउट विनंती पाठवा',
        'claim_success': 'पेआउट विनंती नोंदवली गेली! लवकरच तपासली जाईल.',
      },
      'gu_IN': {
        'page_title': 'રિવોર્ડ વૉલેટ',
        'page_subtitle': 'કૉઇન્સ અને રેફરલ કેશબેક',
        'badge_compliance': 'વર્ચ્યુઅલ રિવોર્ડ ક્રેડિટ્સ',
        'balance_label': 'ઉપલબ્ધ રિવોર્ડ કૉઇન્સ',
        'equiv_label': 'સમતુલ્ય મૂલ્ય',
        'btn_redeem': 'કૉઇન્સ ક્લેમ / રિડીમ કરો',
        'btn_use_sub': 'પ્લાનમાં વાપરો',
        'stat_earned': 'કુલ કમાણી',
        'stat_pending': 'સમીક્ષા હેઠળ',
        'stat_rate': 'રૂપાંતરણ દર',
        'rate_val': '1 કૉઇન = ₹1',
        'history_title': 'કૉઇન વ્યવહાર ઇતિહાસ',
        'filter_all': 'બધા',
        'filter_earned': 'મેળવેલા (+)',
        'filter_redeemed': 'વાપરેલા (-)',
        'note_title': 'રિવોર્ડ કૉઇન નિયમો અને શરતો',
        'note_tag': 'નિયમો',
        'view_rules': 'નિયમો જુઓ ▾',
        'hide_rules': 'છુપાવો ▴',
        'note_1': 'કૉઇન્સ પાર્ટનર રેફરલ પ્રોગ્રામથી મળે છે (1st ખરીદી પર 50%, 2nd પર 25%, 3rd પર 25%).',
        'note_2': '1 રિવોર્ડ કૉઇનનું મૂલ્ય ₹1 જેટલું પ્રમોશનલ ક્રેડિટ છે.',
        'note_3': 'કૉઇન્સનો ઉપયોગ સબસ્ક્રિપ્શન પ્લાન પર 100% ડિસ્કાઉન્ટ માટે કે મેન્યુઅલ બેંક/UPI પેઆઉટ માટે થઈ શકે છે.',
        'note_4': 'ન્યૂનતમ રિડેમ્પશન 500 કૉઇન્સ (₹500) છે.',
        'note_5': 'મેન્યુઅલ પેઆઉટ રિકવેસ્ટ 24 થી 48 કલાકમાં એડમિન દ્વારા ચકાસીને ટ્રાન્સફર થાય છે.',
        'sheet_title': 'રિવોર્ડ કૉઇન્સ ક્લેમ કરો',
        'sheet_sub': 'ચકાસણી પછી રકમ ટ્રાન્સફર કરવામાં આવશે',
        'coins_input_label': 'રિડીમ કરવાના કૉઇન્સ',
        'coins_input_hint': 'ઓછામાં ઓછા 500 કૉઇન્સ',
        'method_upi': 'UPI ટ્રાન્સફર',
        'method_bank': 'બેંક ખાતું',
        'upi_hint': 'UPI ID દાખલ કરો (દા.ત. 9876543210@upi)',
        'bank_name': 'બેંકનું નામ',
        'account_no': 'ખાતા નંબર',
        'ifsc_code': 'IFSC કોડ',
        'holder_name': 'ખાતાધારકનું નામ',
        'submit_claim': 'પેઆઉટ રિકવેસ્ટ સબમિટ કરો',
        'claim_success': 'પેઆઉટ રિકવેસ્ટ સફળતાપૂર્વક સબમિટ થઈ ગઈ!',
      },
    };

    return dict[lang]?[key] ?? dict['en_US']?[key] ?? '';
  }

  void _showRedeemBottomSheet(BuildContext context, WalletController controller) {
    final coinsController = TextEditingController(text: '500');
    final upiController = TextEditingController();
    final bankNameController = TextEditingController();
    final accountNoController = TextEditingController();
    final ifscController = TextEditingController();
    final holderNameController = TextEditingController();

    final RxString selectedMethod = 'UPI'.obs;
    final RxInt currentCoins = 500.obs;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: EdgeInsets.only(
            top: 20,
            left: 20,
            right: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.slate200,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Title
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getText('sheet_title'),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textColorPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _getText('sheet_sub'),
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textColorSecondary,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: AppColors.textColorHint),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Coins Input & Quick Selection
                Text(
                  _getText('coins_input_label'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textColorPrimary,
                  ),
                ),
                const SizedBox(height: 8),

                TextField(
                  controller: coinsController,
                  keyboardType: TextInputType.number,
                  onChanged: (val) {
                    final intVal = int.tryParse(val) ?? 0;
                    currentCoins.value = intVal;
                  },
                  decoration: InputDecoration(
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('🪙', style: TextStyle(fontSize: 18)),
                    ),
                    suffixText: 'Coins',
                    suffixStyle: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textColorSecondary),
                    hintText: _getText('coins_input_hint'),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.slate200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.primaryColor, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Quick coin chips
                Row(
                  children: [
                    _QuickCoinChip(
                      label: '500',
                      onTap: () {
                        coinsController.text = '500';
                        currentCoins.value = 500;
                      },
                    ),
                    const SizedBox(width: 8),
                    _QuickCoinChip(
                      label: '1,000',
                      onTap: () {
                        coinsController.text = '1000';
                        currentCoins.value = 1000;
                      },
                    ),
                    const SizedBox(width: 8),
                    _QuickCoinChip(
                      label: 'All (${controller.coinBalance.value})',
                      onTap: () {
                        coinsController.text = '${controller.coinBalance.value}';
                        currentCoins.value = controller.coinBalance.value;
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Live Equivalent Amount Banner
                Obx(() => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Equivalent Payout Value:',
                        style: TextStyle(fontSize: 12, color: Color(0xFF065F46), fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '₹ ${currentCoins.value}',
                        style: const TextStyle(fontSize: 15, color: Color(0xFF047857), fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                )),
                const SizedBox(height: 18),

                // Payment Method Selector
                const Text(
                  'Select Payout Method',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textColorPrimary,
                  ),
                ),
                const SizedBox(height: 8),

                Obx(() => Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => selectedMethod.value = 'UPI',
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selectedMethod.value == 'UPI' ? AppColors.primaryLight : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selectedMethod.value == 'UPI' ? AppColors.primaryColor : AppColors.slate200,
                              width: selectedMethod.value == 'UPI' ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Iconsax.mobile, size: 16, color: selectedMethod.value == 'UPI' ? AppColors.primaryColor : AppColors.textColorHint),
                              const SizedBox(width: 6),
                              Text(
                                _getText('method_upi'),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: selectedMethod.value == 'UPI' ? AppColors.primaryColor : AppColors.textColorPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () => selectedMethod.value = 'Bank',
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selectedMethod.value == 'Bank' ? AppColors.primaryLight : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selectedMethod.value == 'Bank' ? AppColors.primaryColor : AppColors.slate200,
                              width: selectedMethod.value == 'Bank' ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Iconsax.bank, size: 16, color: selectedMethod.value == 'Bank' ? AppColors.primaryColor : AppColors.textColorHint),
                              const SizedBox(width: 6),
                              Text(
                                _getText('method_bank'),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: selectedMethod.value == 'Bank' ? AppColors.primaryColor : AppColors.textColorPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                )),
                const SizedBox(height: 14),

                // Dynamic inputs based on method
                Obx(() {
                  if (selectedMethod.value == 'UPI') {
                    return TextField(
                      controller: upiController,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Iconsax.card_send, size: 18, color: AppColors.textColorHint),
                        hintText: _getText('upi_hint'),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.slate200),
                        ),
                      ),
                    );
                  } else {
                    return Column(
                      children: [
                        TextField(
                          controller: holderNameController,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Iconsax.user, size: 18, color: AppColors.textColorHint),
                            hintText: _getText('holder_name'),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: bankNameController,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Iconsax.bank, size: 18, color: AppColors.textColorHint),
                            hintText: _getText('bank_name'),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: accountNoController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Iconsax.card, size: 18, color: AppColors.textColorHint),
                            hintText: _getText('account_no'),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: ifscController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Iconsax.code, size: 18, color: AppColors.textColorHint),
                            hintText: _getText('ifsc_code'),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    );
                  }
                }),
                const SizedBox(height: 16),

                // Compliance info alert
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Iconsax.info_circle, size: 16, color: Color(0xFFD97706)),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Manual verification takes 24-48 hrs. Coins are held securely until approved.',
                          style: TextStyle(fontSize: 11, color: Color(0xFF92400E)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Submit Button
                Obx(() => SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: controller.isSubmitting.value
                        ? null
                        : () async {
                            final coins = int.tryParse(coinsController.text) ?? 0;
                            if (selectedMethod.value == 'UPI' && upiController.text.trim().isEmpty) {
                              Get.snackbar('Required', 'Please enter your UPI ID');
                              return;
                            }
                            if (selectedMethod.value == 'Bank' && (accountNoController.text.trim().isEmpty || ifscController.text.trim().isEmpty)) {
                              Get.snackbar('Required', 'Please fill bank account and IFSC code');
                              return;
                            }

                            final success = await controller.submitManualPayoutRequest(
                              coins: coins,
                              method: selectedMethod.value,
                              upiId: upiController.text.trim(),
                              bankName: bankNameController.text.trim(),
                              accountNo: accountNoController.text.trim(),
                              ifsc: ifscController.text.trim(),
                              holderName: holderNameController.text.trim(),
                            );

                            if (success) {
                              Get.back();
                              HapticFeedback.mediumImpact();
                              Get.rawSnackbar(
                                messageText: Row(
                                  children: [
                                    const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _getText('claim_success'),
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                                backgroundColor: AppColors.primaryColor,
                                snackPosition: SnackPosition.BOTTOM,
                                borderRadius: 12,
                                margin: const EdgeInsets.all(16),
                                duration: const Duration(seconds: 3),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: controller.isSubmitting.value
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(
                            _getText('submit_claim'),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                  ),
                )),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(WalletController());
    final localizationController = Get.find<LocalizationController>();
    final isPolicyExpanded = false.obs;

    return Obx(() {
      final _ = localizationController.currentLanguageCode;

      return AppScaffold(
        appBar: AppHeader(
          title: _getText('page_title'),
          subtitle: _getText('page_subtitle'),
          showBackButton: true,
          showLanguageButton: true,
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── 1. Sleek Compact Hero Dark Card ─────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF0F172A), // Dark Slate Navy
                      Color(0xFF1E293B),
                      Color(0xFF334155),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.25),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top header row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('🪙', style: TextStyle(fontSize: 10)),
                              const SizedBox(width: 4),
                              Text(
                                _getText('badge_compliance'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () => Get.toNamed(RouteHelper.getReferralRoute()),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.amber.withValues(alpha: 0.35)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Iconsax.gift, size: 11, color: Colors.amberAccent),
                                SizedBox(width: 4),
                                Text(
                                  '+ Refer & Earn',
                                  style: TextStyle(
                                    color: Colors.amberAccent,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Balance Display Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text('🪙', style: TextStyle(fontSize: 24)),
                        const SizedBox(width: 8),
                        Obx(() => Text(
                          NumberFormat('#,##,###').format(controller.coinBalance.value),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        )),
                        const SizedBox(width: 6),
                        const Text(
                          'Coins',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.amberAccent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Obx(() => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '≈ ₹${NumberFormat('#,##,###').format(controller.coinBalance.value)}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.white70,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Two Compact Action Buttons
                    Row(
                      children: [
                        // Claim Coins (Manual Payout)
                        Expanded(
                          child: InkWell(
                            onTap: () => _showRedeemBottomSheet(context, controller),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              height: 36,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF59E0B),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Iconsax.card_send, size: 14, color: Colors.white),
                                  const SizedBox(width: 6),
                                  Text(
                                    _getText('btn_redeem'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Use on Subscription Plan
                        Expanded(
                          child: InkWell(
                            onTap: () => Get.toNamed(RouteHelper.getMembershipRoute()),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Iconsax.crown, size: 14, color: Colors.white),
                                  const SizedBox(width: 6),
                                  Text(
                                    _getText('btn_use_sub'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // ── 2. Unified Sleek Stats Strip ─────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.slate200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatColumn(
                        label: _getText('stat_earned'),
                        value: '${NumberFormat('#,##,###').format(controller.totalEarnedCoins.value)} Coins',
                        color: const Color(0xFF10B981),
                      ),
                    ),
                    Container(width: 1, height: 26, color: AppColors.slate200),
                    Expanded(
                      child: Obx(() => _StatColumn(
                        label: _getText('stat_pending'),
                        value: '${controller.pendingPayoutCoins.value} Coins',
                        color: const Color(0xFFF59E0B),
                      )),
                    ),
                    Container(width: 1, height: 26, color: AppColors.slate200),
                    Expanded(
                      child: _StatColumn(
                        label: _getText('stat_rate'),
                        value: _getText('rate_val'),
                        color: const Color(0xFF3B82F6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // ── 3. Compact Collapsible Policy Accordion ──────────────
              Obx(() => Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFDF7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.6)),
                ),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () => isPolicyExpanded.value = !isPolicyExpanded.value,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        child: Row(
                          children: [
                            const Icon(Iconsax.shield_tick, color: Color(0xFFB45309), size: 16),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _getText('note_title'),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF78350F),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                isPolicyExpanded.value ? _getText('hide_rules') : _getText('view_rules'),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFFB45309),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isPolicyExpanded.value)
                      Container(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                        child: Column(
                          children: [
                            const Divider(height: 10, color: Color(0xFFFDE68A)),
                            _WalletBullet(badge: '1', text: _getText('note_1')),
                            const SizedBox(height: 6),
                            _WalletBullet(badge: '2', text: _getText('note_2')),
                            const SizedBox(height: 6),
                            _WalletBullet(badge: '3', text: _getText('note_3')),
                            const SizedBox(height: 6),
                            _WalletBullet(badge: '4', text: _getText('note_4')),
                            const SizedBox(height: 6),
                            _WalletBullet(badge: '5', text: _getText('note_5')),
                          ],
                        ),
                      ),
                  ],
                ),
              )),
              const SizedBox(height: 14),

              // ── 4. Transaction History Header & Filter Tabs ─────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _getText('history_title'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textColorPrimary,
                    ),
                  ),
                  Obx(() => Row(
                    children: [
                      _FilterPill(
                        label: _getText('filter_all'),
                        isSelected: controller.selectedFilter.value == 'All',
                        onTap: () => controller.selectedFilter.value = 'All',
                      ),
                      const SizedBox(width: 4),
                      _FilterPill(
                        label: _getText('filter_earned'),
                        isSelected: controller.selectedFilter.value == 'Earned',
                        onTap: () => controller.selectedFilter.value = 'Earned',
                      ),
                      const SizedBox(width: 4),
                      _FilterPill(
                        label: _getText('filter_redeemed'),
                        isSelected: controller.selectedFilter.value == 'Redeemed',
                        onTap: () => controller.selectedFilter.value = 'Redeemed',
                      ),
                    ],
                  )),
                ],
              ),
              const SizedBox(height: 8),

              // Transaction List Items
              Obx(() {
                final txns = controller.filteredTransactions;
                if (txns.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(20),
                    alignment: Alignment.center,
                    child: const Text('No transactions found in this filter', style: TextStyle(color: AppColors.textColorHint, fontSize: 12)),
                  );
                }

                return Column(
                  children: List.generate(txns.length, (i) {
                    final t = txns[i];
                    final isCredit = t.type == TransactionType.credit;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.slate200),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: isCredit
                                  ? const Color(0xFF10B981).withValues(alpha: 0.12)
                                  : const Color(0xFFEF4444).withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isCredit ? Iconsax.arrow_down : Iconsax.arrow_up_3,
                              color: isCredit ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                              size: 15,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.title,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textColorPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  t.subtitle,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppColors.textColorSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  DateFormat('dd MMM, hh:mm a').format(t.date),
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    color: AppColors.textColorHint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${isCredit ? '+' : '-'}${t.coins} Coins',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: isCredit ? const Color(0xFF059669) : const Color(0xFFDC2626),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: t.status == TransactionStatus.pending
                                      ? const Color(0xFFFEF3C7)
                                      : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  t.status == TransactionStatus.pending ? 'Review' : 'Done',
                                  style: TextStyle(
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w700,
                                    color: t.status == TransactionStatus.pending ? const Color(0xFFB45309) : const Color(0xFF475569),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                );
              }),
            ],
          ),
        ),
      );
    });
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.5,
            color: AppColors.textColorSecondary,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: color,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _WalletBullet extends StatelessWidget {
  final String badge;
  final String text;

  const _WalletBullet({required this.badge, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 18,
          height: 18,
          margin: const EdgeInsets.only(top: 1),
          decoration: const BoxDecoration(
            color: Color(0xFFB45309),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            badge,
            style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF451A03),
              height: 1.35,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterPill({required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textColorSecondary,
          ),
        ),
      ),
    );
  }
}

class _QuickCoinChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickCoinChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.primaryLight.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.primaryColor.withValues(alpha: 0.3)),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryColor),
        ),
      ),
    );
  }
}
