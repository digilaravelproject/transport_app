import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/translations/localization_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/language_button.dart';
import '../../../routes/route_helper.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../wallet/controllers/wallet_controller.dart';

class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key});

  String _getReferralCode() {
    try {
      if (Get.isRegistered<ProfileController>()) {
        final profileCode = Get.find<ProfileController>().profile.value?.referralCode?.trim();
        if (profileCode != null && profileCode.isNotEmpty) {
          return profileCode;
        }
      }
    } catch (_) {}

    try {
      final authController = Get.find<AuthController>();
      final user = authController.currentUser.value;
      final userCode = user?.referralCode?.trim();
      if (userCode != null && userCode.isNotEmpty) {
        return userCode;
      }
      if (user?.phone != null && user!.phone!.trim().length >= 4) {
        final cleanPhone = user.phone!.replaceAll(RegExp(r'[^0-9]'), '');
        final suffix = cleanPhone.length >= 4
            ? cleanPhone.substring(cleanPhone.length - 4)
            : cleanPhone;
        return 'TRANS$suffix';
      }
      if (user?.id != null && user!.id > 0) {
        return 'TRANS${user.id}';
      }
    } catch (_) {}
    return 'TRANS7890';
  }

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    HapticFeedback.mediumImpact();
    Get.rawSnackbar(
      messageText: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _getText('copied_toast', code),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: AppColors.textColorPrimary,
      snackPosition: SnackPosition.BOTTOM,
      borderRadius: 12,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    );
  }

  String _getShareMessage(String code) {
    final langCode = Get.find<LocalizationController>().currentLanguageCode;
    if (langCode == 'hi_IN') {
      return '🚚 DigiEmperor Transport ERP से जुड़ें!\n\n'
          'बस, कैब, टूर-ट्रैवल और ट्रांसपोर्ट कारोबारियों के लिए सबसे बेहतरीन ऐप।\n\n'
          '🎁 मेरा रेफरल कोड इस्तेमाल करें: *$code* और पाएँ विशेष वेलकम बेनिफिट्स!\n\n'
          'ऐप डाउनलोड करें:\n'
          'https://play.google.com/store/apps/details?id=com.digiemperor.transport_app';
    } else if (langCode == 'mr_IN') {
      return '🚚 DigiEmperor Transport ERP शी जोडा!\n\n'
          'ट्रान्सपोर्ट आणि ट्रॅव्हल व्यवसायासाठी परिपूर्ण ॲप.\n\n'
          '🎁 माझा रेफरल कोड वापरा: *$code* आणि मिळवा विशेष फायदे!\n\n'
          'ॲप डाउनलोड करा:\n'
          'https://play.google.com/store/apps/details?id=com.digiemperor.transport_app';
    } else if (langCode == 'gu_IN') {
      return '🚚 DigiEmperor Transport ERP સાથે જોડાઓ!\n\n'
          'ટ્રાન્સપોર્ટ વ્યવસાય માટે સંપૂર્ણ એપ્લિકેશન.\n\n'
          '🎁 મારો રેફરલ કોડ વાપરો: *$code* અને મેળવો ખાસ લાભો!\n\n'
          'એપ ડાઉનલોડ કરો:\n'
          'https://play.google.com/store/apps/details?id=com.digiemperor.transport_app';
    }
    return '🚚 Join DigiEmperor Transport ERP!\n\n'
        'The all-in-one platform for Transporters, Bus/Cab Operators & Fleet Owners to manage Bookings, Trips, Staff & Accounts.\n\n'
        '🎁 Use my Referral Code: *$code* to get exclusive benefits!\n\n'
        'Download App:\n'
        'https://play.google.com/store/apps/details?id=com.digiemperor.transport_app';
  }

  void _shareViaSystem(String code) {
    HapticFeedback.lightImpact();
    SharePlus.instance.share(
      ShareParams(
        text: _getShareMessage(code),
        subject: 'Invite to DigiEmperor Transport App',
      ),
    );
  }

  Future<void> _shareViaWhatsApp(String code) async {
    HapticFeedback.lightImpact();
    final message = Uri.encodeComponent(_getShareMessage(code));
    final whatsappUri = Uri.parse('whatsapp://send?text=$message');
    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri);
      } else {
        _shareViaSystem(code);
      }
    } catch (_) {
      _shareViaSystem(code);
    }
  }

  String _getText(String key, [String param = '']) {
    final lang = Get.find<LocalizationController>().currentLanguageCode;
    final Map<String, Map<String, String>> dict = {
      'en_US': {
        'faqs': 'FAQs',
        'hero_title': 'Refer friends.\nEarn 100% Coins.',
        'hero_sub': 'Invite partners & earn instant wallet coins',
        'coin_value': '1 Coin = ₹1  •  Wallet:',
        'coins_unit': 'Coins',
        'code_label': 'YOUR REFERRAL CODE',
        'tap_to_copy': 'Tap to copy & share with partners',
        'copy_badge': 'COPY',
        'copied_toast': 'Referral code "$param" copied!',
        'ready_title': 'How Rewards Work?',
        'ready_sub': 'Tap to view referral commission & rules',
        'details': 'Details',
        'whatsapp_cta': 'Start Referring on WhatsApp',
        // T&Cs Bottom Sheet
        'tc_sheet_title': 'Terms and Conditions',
        'tc_1_title': '1st Subscription Purchase',
        'tc_1_badge': '50% Coins',
        'tc_1_desc': 'When your referred partner buys their 1st plan, 50% of the plan amount is credited to your wallet (e.g., ₹2,000 ➔ 1,000 Coins).',
        'tc_2_title': '2nd Subscription Renewal',
        'tc_2_badge': '25% Coins',
        'tc_2_desc': 'When the same partner renews or buys a plan for the 2nd time, 25% of that amount is credited to your wallet (e.g., ₹2,000 ➔ 500 Coins).',
        'tc_3_title': '3rd Subscription Renewal',
        'tc_3_badge': '25% Coins',
        'tc_3_desc': 'On their 3rd subscription renewal, another 25% of the plan amount is credited to your wallet (e.g., ₹2,000 ➔ 500 Coins).',
        'tc_4_title': 'Maximum Reward Limit',
        'tc_4_badge': 'First 3 Plans',
        'tc_4_desc': 'Referral rewards apply strictly to the first 3 purchases per referred user. No rewards are given after the 3rd purchase.',
        'tc_5_title': 'Wallet & Coin Value',
        'tc_5_badge': '1 Coin = ₹1',
        'tc_5_desc': 'Earned coins can be redeemed for 100% subscription discounts or claimed via manual UPI/Bank payout in Reward Wallet.',
        'tc_6_title': 'Fair Use Policy',
        'tc_6_badge': 'Guidelines',
        'tc_6_desc': 'Standard platform terms apply. Self-referral, fake, or duplicate accounts will be disqualified and rewards forfeited.',
        // FAQs Bottom Sheet
        'faq_sheet_title': 'Frequently Asked Questions',
        'faq_q1': 'How do I refer a transporter or friend?',
        'faq_a1': 'Tap "Start Referring on WhatsApp" or the share icon to send your referral code. Ask your friend to register with your code.',
        'faq_q2': 'How much reward will I earn per referral?',
        'faq_a2': 'You earn 50% on their 1st subscription, 25% on their 2nd renewal, and 25% on their 3rd renewal — a total of 100% reward coins across 3 plans.',
        'faq_q3': 'Will I get rewards after the 3rd purchase?',
        'faq_a3': 'No, referral commissions end after the 3rd subscription purchase of that referred user.',
        'faq_q4': 'Where are my earned coins stored and how do I use them?',
        'faq_a4': 'All coins are credited directly to your Reward Wallet (1 Coin = ₹1). You can use them for subscription plans or request manual UPI/Bank payout.',
      },
      'hi_IN': {
        'faqs': 'FAQs',
        'hero_title': 'दोस्तों को रेफर करें.\n100% कॉइन्स कमाएं.',
        'hero_sub': 'पार्टनर्स को जोड़ें और तुरंत वॉलेट कॉइन्स पाएं',
        'coin_value': '1 कॉइन = ₹1  •  वॉलेट:',
        'coins_unit': 'कॉइन्स',
        'code_label': 'आपका रेफरल कोड',
        'tap_to_copy': 'कॉपी करने व शेयर करने के लिए टैप करें',
        'copy_badge': 'कॉपी',
        'copied_toast': 'रेफरल कोड "$param" कॉपी हो गया!',
        'ready_title': 'रिवॉर्ड्स कैसे मिलते हैं?',
        'ready_sub': 'रेफरल नियम और शर्तें देखने के लिए टैप करें',
        'details': 'विवरण',
        'whatsapp_cta': 'WhatsApp पर रेफर शुरू करें',
        // T&Cs Bottom Sheet
        'tc_sheet_title': 'नियम और शर्तें',
        'tc_1_title': 'पहला सब्सक्रिप्शन प्लान',
        'tc_1_badge': '50% कॉइन्स',
        'tc_1_desc': 'जब आपका रेफर किया हुआ व्यक्ति पहली बार कोई प्लान खरीदेगा, तो राशि का 50% आपके वॉलेट में जुड़ जाएगा (उदा. ₹2,000 ➔ 1,000 कॉइन्स)।',
        'tc_2_title': 'दूसरा सब्सक्रिप्शन रिन्यूअल',
        'tc_2_badge': '25% कॉइन्स',
        'tc_2_desc': 'वही यूजर जब दूसरी बार प्लान रिन्यू या खरीदेगा, तो उस राशि का 25% आपके वॉलेट में क्रेडिट होगा (उदा. ₹2,000 ➔ 500 कॉइन्स)।',
        'tc_3_title': 'तीसरा सब्सक्रिप्शन रिन्यूअल',
        'tc_3_badge': '25% कॉइन्स',
        'tc_3_desc': 'तीसरी बार सब्सक्रिप्शन रिन्यू करने पर भी 25% कॉइन्स आपके वॉलेट में जमा होंगे (उदा. ₹2,000 ➔ 500 कॉइन्स)।',
        'tc_4_title': 'अधिकतम रिवॉर्ड सीमा',
        'tc_4_badge': 'पहले 3 प्लान',
        'tc_4_desc': 'यह लाभ प्रति यूजर केवल पहले 3 प्लान तक सीमित है। 3rd purchase के बाद आगे कोई रिवॉर्ड नहीं मिलेगा।',
        'tc_5_title': 'वॉलेट और कॉइन मूल्य',
        'tc_5_badge': '1 कॉइन = ₹1',
        'tc_5_desc': 'मिले हुए कॉइन्स को आप सब्सक्रिप्शन छूट या मैन्युअल बैंक/UPI पेआउट में इस्तेमाल कर सकते हैं।',
        'tc_6_title': 'निष्पक्ष उपयोग नीति',
        'tc_6_badge': 'नियम',
        'tc_6_desc': 'किसी भी फर्जी, सेल्फ-रेफरल या डुप्लिकेट अकाउंट की स्थिति में रेफरल रिवॉर्ड रद्द किया जा सकता है।',
        // FAQs Bottom Sheet
        'faq_sheet_title': 'अक्सर पूछे जाने वाले सवाल (FAQs)',
        'faq_q1': 'मैं अपने दोस्त को रेफर कैसे करूँ?',
        'faq_a1': 'नीचे दिए "WhatsApp पर रेफर शुरू करें" या शेयर बटन पर टैप करके अपना कोड शेयर करें।',
        'faq_q2': 'मुझे हर रेफरल पर कितना रिवॉर्ड मिलेगा?',
        'faq_a2': 'पहली खरीद पर 50%, दूसरी पर 25% और तीसरी पर 25% — यानी पहले 3 प्लान पर कुल 100% तक रिवॉर्ड कॉइन्स मिलेंगे।',
        'faq_q3': 'क्या तीसरी खरीद के बाद भी कमीशन मिलेगा?',
        'faq_a3': 'नहीं, 3rd purchase के बाद उस यूजर के अगले रिन्यूअल पर कोई रेफरल रिवॉर्ड नहीं मिलेगा।',
        'faq_q4': 'मिले हुए कॉइन्स कहाँ दिखेंगे और कैसे इस्तेमाल होंगे?',
        'faq_a4': 'सभी कॉइन्स आपके Reward Wallet में जमा होते हैं (1 कॉइन = ₹1), जिन्हें आप प्लान खरीदने या पेआउट क्लेम में उपयोग कर सकते हैं।',
      },
      'mr_IN': {
        'faqs': 'FAQs',
        'hero_title': 'मित्रांना रेफर करा.\n100% कॉइन्स मिळवा.',
        'hero_sub': 'पार्टनर्सना जोडा आणि थेट वॉलेट कॉइन्स मिळवा',
        'coin_value': '1 कॉइन = ₹1  •  वॉलेट:',
        'coins_unit': 'कॉइन्स',
        'code_label': 'तुमचा रेफरल कोड',
        'tap_to_copy': 'कॉपी व शेअर करण्यासाठी टॅप करा',
        'copy_badge': 'कॉपी',
        'copied_toast': 'रेफरल कोड "$param" कॉपी झाला!',
        'ready_title': 'रिवॉर्ड्स कसे मिळतात?',
        'ready_sub': 'रेफरल नियम व अटी पाहण्यासाठी टॅप करा',
        'details': 'तपशील',
        'whatsapp_cta': 'WhatsApp वर रेफर सुरू करा',
        // T&Cs Bottom Sheet
        'tc_sheet_title': 'नियम आणि अटी',
        'tc_1_title': 'पहिली सबस्क्रिप्शन खरेदी',
        'tc_1_badge': '50% कॉइन्स',
        'tc_1_desc': 'तुमच्या मित्राने पहिल्यांदा सबस्क्रिप्शन प्लॅन घेतल्यास त्या रकमेच्या 50% कॉइन्स तुमच्या वॉलेटमध्ये जमा होतील.',
        'tc_2_title': 'दुसरा सबस्क्रिप्शन रिन्युअल',
        'tc_2_badge': '25% कॉइन्स',
        'tc_2_desc': 'त्याच युझरने दुसऱ्यांदा प्लॅन रिन्यू केल्यास 25% रक्कम तुमच्या वॉलेटमध्ये जमा होईल.',
        'tc_3_title': 'तिसरा सबस्क्रिप्शन रिन्युअल',
        'tc_3_badge': '25% कॉइन्स',
        'tc_3_desc': 'तिसऱ्यांदा सबस्क्रिप्शन घेतल्यावरही 25% रक्कम थेट तुमच्या वॉलेटमध्ये जमा होईल.',
        'tc_4_title': 'कमाल मर्यादा',
        'tc_4_badge': 'पहिले 3 प्लॅन',
        'tc_4_desc': 'हा लाभ केवळ पहिल्या 3 खरेदींपुरता मर्यादित आहे. तिसऱ्या खरेदीनंतर कोणतेही कमिशन मिळणार नाही.',
        'tc_5_title': 'वॉलेट आणि कॉइन मूल्य',
        'tc_5_badge': '1 कॉइन = ₹1',
        'tc_5_desc': 'कॉइन्सचा वापर प्लॅनवर सवलत किंवा मॅन्युअल UPI/बँक पेआउटसाठी करता येईल.',
        'tc_6_title': 'योग्य वापर धोरण',
        'tc_6_badge': 'धोरण',
        'tc_6_desc': 'बनावट किंवा डुप्लिकेट खात्यांवर रेफरल रिवॉर्ड रद्द केले जातील.',
        // FAQs Bottom Sheet
        'faq_sheet_title': 'वारंवार विचारले जाणारे प्रश्न (FAQs)',
        'faq_q1': 'मी मित्राला रेफर कसे करू?',
        'faq_a1': '"WhatsApp वर रेफर सुरू करा" किंवा शेअर बटणावर क्लिक करून तुमचा कोड पाठवा.',
        'faq_q2': 'मला प्रत्येक रेफरलवर किती कॉइन्स मिळतील?',
        'faq_a2': 'पहिल्या खरेदीवर 50%, दुसऱ्यावर 25% आणि तिसऱ्यावर 25% असे एकूण 100% पर्यंत रिवॉर्ड मिळेल.',
        'faq_q3': 'तिसऱ्या खरेदीनंतर पुढे रिवॉर्ड मिळेल का?',
        'faq_a3': 'नाही, तिसऱ्या खरेदीनंतर त्या युझरवर कोणतेही रेफरल रिवॉर्ड मिळणार नाही.',
        'faq_q4': 'मिळालेले कॉइन्स कसे वापरावेत?',
        'faq_a4': 'सर्व कॉइन्स तुमच्या Reward Wallet मध्ये जमा होतात आणि प्लॅन किंवा मॅन्युअल पेआउटसाठी वापरता येतात.',
      },
      'gu_IN': {
        'faqs': 'FAQs',
        'hero_title': 'મિત્રોને રેફર કરો.\n100% કોઇન્સ કમાઓ.',
        'hero_sub': 'પાર્ટનર્સને જોડો અને તરત વૉલેટ કોઇન્સ મેળવો',
        'coin_value': '1 કોઇન = ₹1  •  વૉલેટ:',
        'coins_unit': 'કોઇન્સ',
        'code_label': 'તમારો રેફરલ કોડ',
        'tap_to_copy': 'કોપી અને શેર કરવા માટે ટેપ કરો',
        'copy_badge': 'કોપી',
        'copied_toast': 'રેફરલ કોડ "$param" કોપી થયો!',
        'ready_title': 'રિવોર્ડ્સ કેવી રીતે મળે છે?',
        'ready_sub': 'રેફરલ નિયમો અને શરતો જોવા માટે ટેપ કરો',
        'details': 'વિગતો',
        'whatsapp_cta': 'WhatsApp પર રેફર શરૂ કરો',
        // T&Cs Bottom Sheet
        'tc_sheet_title': 'નિયમો અને શરતો',
        'tc_1_title': 'પ્રથમ સબસ્ક્રિપ્શન ખરીદી',
        'tc_1_badge': '50% કોઇન્સ',
        'tc_1_desc': 'તમારા મિત્ર દ્વારા પ્રથમ વખત સબસ્ક્રિપ્શન ખરીદવા પર રકમના 50% કોઇન્સ તમારા વૉલેટમાં જમા થશે.',
        'tc_2_title': 'બીજું સબસ્ક્રિપ્શન રિન્યુઅલ',
        'tc_2_badge': '25% કોઇન્સ',
        'tc_2_desc': 'તે જ યુઝર બીજી વખત પ્લાન રિન્યુ કરે ત્યારે 25% રકમ તમારા વૉલેટમાં જમા થશે.',
        'tc_3_title': 'ત્રીજું સબસ્ક્રિપ્શન રિન્યુઅલ',
        'tc_3_badge': '25% કોઇન્સ',
        'tc_3_desc': 'ત્રીજી વખત સબસ્ક્રિપ્શન લેવા પર પણ 25% રકમ તમારા વૉલેટમાં જમા થશે.',
        'tc_4_title': 'મહત્તમ મર્યાદા',
        'tc_4_badge': 'પ્રથમ 3 પ્લાન',
        'tc_4_desc': 'આ લાભ પ્રતિ યુઝર પ્રથમ 3 ખરીદી માટે જ છે. ત્રીજી ખરીદી પછી કોઈ કમિશન મળશે નહીં.',
        'tc_5_title': 'વૉલેટ અને કોઇન મૂલ્ય',
        'tc_5_badge': '1 કોઇન = ₹1',
        'tc_5_desc': 'મળેલા કોઇન્સનો ઉપયોગ પ્લાન ડિસ્કાઉન્ટ અથવા મેન્યુઅલ UPI/બેંક પેઆઉટ માટે કરી શકાય છે.',
        'tc_6_title': 'યોગ્ય ઉપયોગ નીતિ',
        'tc_6_badge': 'નિયમ',
        'tc_6_desc': 'નકલી અથવા ડુપ્લિકેટ એકાઉન્ટ જણાશે તો રિવોર્ડ રદ કરવામાં આવશે.',
        // FAQs Bottom Sheet
        'faq_sheet_title': 'વારંવાર પૂછાતા પ્રશ્નો (FAQs)',
        'faq_q1': 'હું મિત્રને રેફર કેવી રીતે કરી શકું?',
        'faq_a1': '"WhatsApp પર રેફર શરૂ કરો" અથવા શેર બટન પર ટેપ કરીને તમારો રેફરલ કોડ શેર કરો.',
        'faq_q2': 'મને દરેક રેફરલ પર કેટલો લાભ મળશે?',
        'faq_a2': 'પ્રથમ ખરીદી પર 50%, બીજી પર 25% અને ત્રીજી પર 25% — એમ પ્રથમ 3 પ્લાન પર કુલ 100% સુધી કોઇન્સ મળશે.',
        'faq_q3': 'શું ત્રીજી ખરીદી પછી કોઈ રિવોર્ડ મળશે?',
        'faq_a3': 'ના, 3rd purchase પછી તે યુઝર માટે આગળ કોઈ રેફરલ કમિશન મળશે નહીં.',
        'faq_q4': 'મારા કોઇન્સ ક્યાં જમા થશે અને કેવી રીતે વાપરવા?',
        'faq_a4': 'બધા કોઇન્સ તમારા Reward Wallet માં જમા થાય છે (1 કોઇન = ₹1), જે પ્લાન કે મેન્યુઅલ પેઆઉટમાં વાપરી શકાય છે.',
      },
    };

    return dict[lang]?[key] ?? dict['en_US']?[key] ?? '';
  }

  void _showTermsBottomSheet() {
    final points = [
      (
        number: '1',
        title: _getText('tc_1_title'),
        badge: _getText('tc_1_badge'),
        desc: _getText('tc_1_desc'),
        color: const Color(0xFF059669),
      ),
      (
        number: '2',
        title: _getText('tc_2_title'),
        badge: _getText('tc_2_badge'),
        desc: _getText('tc_2_desc'),
        color: const Color(0xFF2563EB),
      ),
      (
        number: '3',
        title: _getText('tc_3_title'),
        badge: _getText('tc_3_badge'),
        desc: _getText('tc_3_desc'),
        color: const Color(0xFFD97706),
      ),
      (
        number: '4',
        title: _getText('tc_4_title'),
        badge: _getText('tc_4_badge'),
        desc: _getText('tc_4_desc'),
        color: const Color(0xFFDC2626),
      ),
      (
        number: '5',
        title: _getText('tc_5_title'),
        badge: _getText('tc_5_badge'),
        desc: _getText('tc_5_desc'),
        color: const Color(0xFF7C3AED),
      ),
      (
        number: '6',
        title: _getText('tc_6_title'),
        badge: _getText('tc_6_badge'),
        desc: _getText('tc_6_desc'),
        color: const Color(0xFF475569),
      ),
    ];

    _openFloatingCloseBottomSheet(
      title: _getText('tc_sheet_title'),
      headerIcon: Iconsax.shield_tick5,
      headerIconColor: AppColors.primaryColor,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: points
            .asMap()
            .entries
            .map((entry) {
              final item = entry.value;
              final isLast = entry.key == points.length - 1;
              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 4 : 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 19,
                      height: 19,
                      margin: const EdgeInsets.only(top: 1),
                      decoration: BoxDecoration(
                        color: item.color.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        item.number,
                        style: TextStyle(
                          color: item.color,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontSize: 12.8,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                    height: 1.25,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: item.color.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  item.badge,
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: item.color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.desc,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF475569),
                              height: 1.38,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            })
            .toList(),
      ),
    );
  }

  void _showFaqsBottomSheet() {
    final faqs = [
      (q: _getText('faq_q1'), a: _getText('faq_a1')),
      (q: _getText('faq_q2'), a: _getText('faq_a2')),
      (q: _getText('faq_q3'), a: _getText('faq_a3')),
      (q: _getText('faq_q4'), a: _getText('faq_a4')),
    ];

    _openFloatingCloseBottomSheet(
      title: _getText('faq_sheet_title'),
      headerIcon: Icons.help_rounded,
      headerIconColor: AppColors.primaryColor,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: faqs
            .asMap()
            .entries
            .map((entry) {
              final isLast = entry.key == faqs.length - 1;
              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 4 : 11),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      margin: const EdgeInsets.only(top: 1),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        'Q${entry.key + 1}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.value.q,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            entry.value.a,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF475569),
                              height: 1.38,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            })
            .toList(),
      ),
    );
  }

  void _openFloatingCloseBottomSheet({
    required String title,
    required IconData headerIcon,
    required Color headerIconColor,
    required Widget content,
  }) {
    Get.bottomSheet(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 14, bottom: 10),
            child: Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Color(0xFF1E293B),
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
          Flexible(
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight: Get.height * 0.62,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 3.5,
                        margin: const EdgeInsets.only(top: 10, bottom: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        children: [
                          Icon(
                            headerIcon,
                            color: headerIconColor,
                            size: 19,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(18, 10, 18, 10),
                      child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                        child: content,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizationController = Get.find<LocalizationController>();
    final walletController = Get.isRegistered<WalletController>()
        ? Get.find<WalletController>()
        : Get.put(WalletController());

    ProfileController? profileController;
    try {
      profileController = Get.find<ProfileController>();
      if ((profileController.profile.value?.referralCode == null ||
              profileController.profile.value!.referralCode!.trim().isEmpty) &&
          !profileController.isLoading.value) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          profileController?.fetchProfile();
        });
      }
    } catch (_) {}

    return Obx(() {
      final _ = localizationController.currentLanguageCode;
      // Subscribe reactively to profile referralCode updates
      final profileCode = profileController?.profile.value?.referralCode;
      final referralCode = (profileCode != null && profileCode.trim().isNotEmpty)
          ? profileCode.trim()
          : _getReferralCode();
      final coins = walletController.coinBalance.value;
      final double coinSize =
          (MediaQuery.of(context).size.height * 0.23).clamp(155.0, 205.0);

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── 1. Warm Saffron Hero Area (Matches AppColors) ────
                      Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFFFED7AA),
                              AppColors.primaryLight,
                              Color(0xFFFFF7ED),
                              Colors.white,
                            ],
                            stops: [0.0, 0.42, 0.78, 1.0],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                        child: SafeArea(
                          bottom: false,
                          child: Column(
                            children: [
                              // Minimal Top Bar
                              Padding(
                                padding: const EdgeInsets.fromLTRB(8, 4, 14, 2),
                                child: Row(
                                  children: [
                                    IconButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                      icon: const Icon(
                                        Icons.arrow_back_rounded,
                                        color: AppColors.textColorPrimary,
                                        size: 22,
                                      ),
                                      splashRadius: 22,
                                    ),
                                    const Spacer(),
                                    const LanguageButton(compact: true),
                                    const SizedBox(width: 8),
                                    InkWell(
                                      onTap: _showFaqsBottomSheet,
                                      borderRadius: BorderRadius.circular(20),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.9),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: AppColors.primaryColor
                                                .withValues(alpha: 0.2),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.headset_mic_outlined,
                                              size: 15,
                                              color: AppColors.textColorPrimary,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              _getText('faqs'),
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    AppColors.textColorPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Bold Editorial Headline
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 24),
                                child: Text(
                                  _getText('hero_title'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 27,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textColorPrimary,
                                    height: 1.16,
                                    letterSpacing: -0.6,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 24),
                                child: Text(
                                  _getText('hero_sub'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textColorSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Animated 3D Gold Coin + Avatars Hero
                              _AnimatedGoldCoinHero(size: coinSize),
                              const SizedBox(height: 6),

                              // Coin Value + Live Wallet Pill
                              InkWell(
                                onTap: () =>
                                    Get.toNamed(RouteHelper.getWalletRoute()),
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight
                                        .withValues(alpha: 0.75),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: AppColors.primaryColor
                                          .withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const _GoldCoinIcon(size: 16),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${_getText('coin_value')} $coins ${_getText('coins_unit')}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF9A3412),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        size: 16,
                                        color: Color(0xFF9A3412),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),

                              // Floating Referral Code Voucher Card
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Material(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  elevation: 2,
                                  shadowColor: AppColors.primaryColor
                                      .withValues(alpha: 0.12),
                                  child: InkWell(
                                    onTap: () => _copyCode(referralCode),
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        13,
                                        14,
                                        13,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: const Color(0xFFFED7AA),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  _getText('code_label'),
                                                  style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color:
                                                        AppColors.primaryColor,
                                                    letterSpacing: 0.7,
                                                  ),
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  referralCode,
                                                  style: const TextStyle(
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.w800,
                                                    color: AppColors
                                                        .textColorPrimary,
                                                    letterSpacing: 1.2,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  _getText('tap_to_copy'),
                                                  style: const TextStyle(
                                                    fontSize: 11.5,
                                                    color: AppColors
                                                        .textColorSecondary,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          // Tilted Mini Reward Voucher Tag
                                          Transform.rotate(
                                            angle: 0.08,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 10,
                                              ),
                                              decoration: BoxDecoration(
                                                gradient: const LinearGradient(
                                                  colors: [
                                                    Color(0xFFFFF7ED),
                                                    AppColors.primaryLight,
                                                  ],
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color:
                                                      const Color(0xFFFDBA74),
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: AppColors
                                                        .primaryColor
                                                        .withValues(alpha: 0.1),
                                                    blurRadius: 6,
                                                    offset: const Offset(0, 3),
                                                  ),
                                                ],
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                    Icons.copy_rounded,
                                                    size: 16,
                                                    color:
                                                        AppColors.primaryColor,
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    _getText('copy_badge'),
                                                    style: const TextStyle(
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: Color(0xFF9A3412),
                                                      letterSpacing: 0.4,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── 2. Clean Reward Rules Trigger Card (Details Sheet) ─
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            onTap: _showTermsBottomSheet,
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 15,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.slate200),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.025),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryLight
                                          .withValues(alpha: 0.7),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Iconsax.shield_tick5,
                                      color: AppColors.primaryColor,
                                      size: 19,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _getText('ready_title'),
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textColorPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _getText('ready_sub'),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textColorSecondary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _getText('details'),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryColor,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: AppColors.primaryColor,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── 4. App-Themed Saffron WhatsApp CTA + Share Icon ──────────
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: AppColors.slate100),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () => _shareViaWhatsApp(referralCode),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: Text(
                                    _getText('whatsapp_cta'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.chat_rounded,
                                    color: Color(0xFF16A34A),
                                    size: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 50,
                        height: 50,
                        child: OutlinedButton(
                          onPressed: () => _shareViaSystem(referralCode),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            backgroundColor: const Color(0xFFFFF7ED),
                            side: const BorderSide(color: Color(0xFFFDBA74)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Icon(
                            Iconsax.send_2,
                            color: AppColors.primaryColor,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _AnimatedGoldCoinHero extends StatefulWidget {
  final double size;

  const _AnimatedGoldCoinHero({required this.size});

  @override
  State<_AnimatedGoldCoinHero> createState() => _AnimatedGoldCoinHeroState();
}

class _AnimatedGoldCoinHeroState extends State<_AnimatedGoldCoinHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _floatAnim = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _floatAnim,
      builder: (context, child) {
        final double dy = -6.0 * _floatAnim.value;
        final double shadowScale = 1.0 - (0.08 * _floatAnim.value);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: Offset(0, dy),
              child: child,
            ),
            const SizedBox(height: 6),
            Transform.scale(
              scaleX: shadowScale,
              child: Container(
                width: widget.size * 0.52,
                height: 10,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFB48608).withValues(alpha: 0.22),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
      child: SizedBox(
        height: widget.size,
        child: Image.asset(
          'assets/images/refer_gold_coin.png',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class _GoldCoinIcon extends StatelessWidget {
  final double size;

  const _GoldCoinIcon({this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: const Color(0xFFD97706),
          width: 1.0,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.currency_rupee_rounded,
        size: size * 0.6,
        color: const Color(0xFF92400E),
      ),
    );
  }
}
