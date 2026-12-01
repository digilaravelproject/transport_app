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
import '../../wallet/controllers/wallet_controller.dart';

class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key});

  String _getReferralCode() {
    try {
      final authController = Get.find<AuthController>();
      final user = authController.currentUser.value;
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
      backgroundColor: const Color(0xFF1E293B),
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
    Share.share(
      _getShareMessage(code),
      subject: 'Invite to DigiEmperor Transport App',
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
        'page_title': 'Refer & Earn',
        'faqs': 'FAQs',
        'banner_headline': 'Earn up to 100% reward coins\nper partner you invite',
        'copied_toast': 'Referral code "$param" copied!',
        'rewards_row_title': 'Referral Rewards',
        'how_it_works': 'HOW IT WORKS?',
        'tcs': 'T&Cs',
        'card_title': 'Your friend buys a subscription',
        'card_sub': '50% on 1st • 25% on 2nd • 25% on 3rd plan',
        'you_earn': 'You earn',
        'up_to_100': 'Up to 100%',
        'whatsapp_btn': 'Invite via WhatsApp',
        'refer_now_btn': 'Refer Now',
        // T&Cs Bottom Sheet
        'tc_sheet_title': 'Terms and Conditions',
        'tc_1': 'First Purchase (50%): When your referred partner buys their 1st subscription plan, 50% of the plan amount is credited as coins to your wallet (e.g., ₹2,000 plan ➔ 1,000 Coins).',
        'tc_2': 'Second Purchase (25%): When the same user renews or buys a plan for the 2nd time, 25% of that amount is credited to your wallet (e.g., ₹2,000 renewal ➔ 500 Coins).',
        'tc_3': 'Third Purchase (25%): On their 3rd subscription renewal, another 25% is credited to your wallet (e.g., ₹2,000 renewal ➔ 500 Coins).',
        'tc_4': 'Maximum Limit: Referral rewards apply strictly to the first 3 purchases per referred user. No rewards are earned after the 3rd purchase.',
        'tc_5': 'Wallet & Coin Usage: 1 Reward Coin = ₹1 promotional value. Coins can be used for subscription discounts or claimed via manual payout in Reward Wallet.',
        'tc_6': 'Fair Use Policy: Standard platform terms apply. Fake, self-referred, or duplicate accounts will be disqualified and rewards forfeited.',
        // FAQs Bottom Sheet
        'faq_sheet_title': 'Frequently Asked Questions',
        'faq_q1': 'How do I refer a transporter or friend?',
        'faq_a1': 'Tap "Refer Now" or "Invite via WhatsApp" to share your referral code. Ask your friend to register using your code.',
        'faq_q2': 'How much reward will I earn per referral?',
        'faq_a2': 'You earn 50% on their 1st subscription, 25% on their 2nd renewal, and 25% on their 3rd renewal — a total of 100% reward coins across 3 plans.',
        'faq_q3': 'Will I get rewards after the 3rd purchase?',
        'faq_a3': 'No, referral commissions end after the 3rd subscription purchase of that referred user.',
        'faq_q4': 'Where are my earned coins stored and how do I use them?',
        'faq_a4': 'All coins are credited directly to your Reward Wallet (1 Coin = ₹1). You can use them for subscription plans or request manual UPI/Bank payout.',
      },
      'hi_IN': {
        'page_title': 'रेफर और कमाएं',
        'faqs': 'FAQs',
        'banner_headline': 'हर रेफर पर कमाएं 100% तक\nरिवॉर्ड कॉइन्स',
        'copied_toast': 'रेफरल कोड "$param" कॉपी हो गया!',
        'rewards_row_title': 'रेफरल रिवॉर्ड्स',
        'how_it_works': 'यह कैसे काम करता है?',
        'tcs': 'नियम व शर्तें',
        'card_title': 'दोस्त कोई सब्सक्रिप्शन प्लान लेगा',
        'card_sub': '1st पर 50% • 2nd पर 25% • 3rd पर 25%',
        'you_earn': 'आपकी कमाई',
        'up_to_100': '100% तक',
        'whatsapp_btn': 'व्हाट्सएप से इनवाइट करें',
        'refer_now_btn': 'अभी रेफर करें',
        // T&Cs Bottom Sheet
        'tc_sheet_title': 'नियम और शर्तें (Terms & Conditions)',
        'tc_1': 'पहली खरीद (50%): जब आपका रेफर किया हुआ व्यक्ति पहली बार कोई सब्सक्रिप्शन प्लान खरीदेगा, तो उस राशि का 50% कॉइन्स के रूप में आपके वॉलेट में जुड़ जाएगा (उदा. ₹2,000 प्लान ➔ 1,000 कॉइन्स)।',
        'tc_2': 'दूसरी खरीद (25%): वही यूजर जब दूसरी बार प्लान रिन्यू या खरीदेगा, तो उस राशि का 25% आपके वॉलेट में क्रेडिट होगा (उदा. ₹2,000 रिन्यूअल ➔ 500 कॉइन्स)।',
        'tc_3': 'तीसरी खरीद (25%): तीसरी बार सब्सक्रिप्शन रिन्यू करने पर भी 25% कॉइन्स आपके वॉलेट में जमा होंगे (उदा. ₹2,000 रिन्यूअल ➔ 500 कॉइन्स)।',
        'tc_4': 'अधिकतम सीमा: यह लाभ प्रति यूजर केवल पहले 3 प्लान तक सीमित है। 3rd purchase के बाद आगे कोई रिवॉर्ड नहीं मिलेगा।',
        'tc_5': 'वॉलेट उपयोग: 1 रिवॉर्ड कॉइन = ₹1 के बराबर होता है। आप इन्हें सब्सक्रिप्शन छूट या मैन्युअल बैंक/UPI पेआउट में इस्तेमाल कर सकते हैं।',
        'tc_6': 'निष्पक्ष उपयोग नीति: किसी भी फर्जी या डुप्लिकेट अकाउंट की स्थिति में रेफरल रिवॉर्ड रद्द किया जा सकता है।',
        // FAQs Bottom Sheet
        'faq_sheet_title': 'अक्सर पूछे जाने वाले सवाल (FAQs)',
        'faq_q1': 'मैं अपने दोस्त को रेफर कैसे करूँ?',
        'faq_a1': 'नीचे दिए "अभी रेफर करें" या "व्हाट्सएप से इनवाइट करें" बटन पर टैप करके अपना कोड शेयर करें।',
        'faq_q2': 'मुझे हर रेफरल पर कितना रिवॉर्ड मिलेगा?',
        'faq_a2': 'पहली खरीद पर 50%, दूसरी पर 25% और तीसरी पर 25% — यानी पहले 3 प्लान पर कुल 100% तक रिवॉर्ड कॉइन्स मिलेंगे।',
        'faq_q3': 'क्या तीसरी खरीद के बाद भी कमीशन मिलेगा?',
        'faq_a3': 'नहीं, 3rd purchase के बाद उस यूजर के अगले रिन्यूअल पर कोई रेफरल रिवॉर्ड नहीं मिलेगा।',
        'faq_q4': 'मिले हुए कॉइन्स कहाँ दिखेंगे और कैसे इस्तेमाल होंगे?',
        'faq_a4': 'सभी कॉइन्स आपके Reward Wallet में जमा होते हैं (1 कॉइन = ₹1), जिन्हें आप प्लान खरीदने या पेआउट क्लेम में उपयोग कर सकते हैं।',
      },
      'mr_IN': {
        'page_title': 'रेफर करा आणि कमवा',
        'faqs': 'FAQs',
        'banner_headline': 'प्रत्येक रेफरलवर मिळवा 100% पर्यंत\nरिवॉर्ड कॉइन्स',
        'copied_toast': 'रेफरल कोड "$param" कॉपी झाला!',
        'rewards_row_title': 'रेफरल रिवॉर्ड्स',
        'how_it_works': 'हे कसे कार्य करते?',
        'tcs': 'अटी व नियम',
        'card_title': 'मित्र सबस्क्रिप्शन प्लॅन घेईल',
        'card_sub': '1st वर 50% • 2nd वर 25% • 3rd वर 25%',
        'you_earn': 'तुमची कमाई',
        'up_to_100': '100% पर्यंत',
        'whatsapp_btn': 'व्हॉट्सॲपवर शेअर करा',
        'refer_now_btn': 'आता रेफर करा',
        // T&Cs Bottom Sheet
        'tc_sheet_title': 'नियम आणि अटी (Terms & Conditions)',
        'tc_1': 'पहिली खरेदी (50%): तुमच्या मित्राने पहिल्यांदा सबस्क्रिप्शन प्लॅन घेतल्यास त्या रकमेच्या 50% कॉइन्स तुमच्या वॉलेटमध्ये जमा होतील.',
        'tc_2': 'दुसरी खरेदी (25%): त्याच युझरने दुसऱ्यांदा प्लॅन रिन्यू केल्यास 25% रक्कम तुमच्या वॉलेटमध्ये जमा होईल.',
        'tc_3': 'तिसरी खरेदी (25%): तिसऱ्यांदा सबस्क्रिप्शन घेतल्यावरही 25% रक्कम थेट वॉलेटमध्ये जमा होईल.',
        'tc_4': 'कमाल मर्यादा: हा लाभ केवळ पहिल्या 3 खरेदींपुरता मर्यादित आहे. तिसऱ्या खरेदीनंतर कोणतेही कमिशन मिळणार नाही.',
        'tc_5': 'वॉलेट वापर: 1 रिवॉर्ड कॉइन = ₹1 मूल्य. कॉइन्सचा वापर प्लॅनवर सवलत किंवा मॅन्युअल पेआउटसाठी करता येईल.',
        'tc_6': 'योग्य वापर धोरण: बनावट किंवा डुप्लिकेट खात्यांवर रिवॉर्ड रद्द केले जातील.',
        // FAQs Bottom Sheet
        'faq_sheet_title': 'वारंवार विचारले जाणारे प्रश्न (FAQs)',
        'faq_q1': 'मी मित्राला रेफर कसे करू?',
        'faq_a1': '"आता रेफर करा" किंवा "व्हॉट्सॲपवर शेअर करा" वर क्लिक करून तुमचा कोड पाठवा.',
        'faq_q2': 'मला प्रत्येक रेफरलवर किती कॉइन्स मिळतील?',
        'faq_a2': 'पहिल्या खरेदीवर 50%, दुसऱ्यावर 25% आणि तिसऱ्यावर 25% असे एकूण 100% पर्यंत रिवॉर्ड मिळेल.',
        'faq_q3': 'तिसऱ्या खरेदीनंतर पुढे रिवॉर्ड मिळेल का?',
        'faq_a3': 'नाही, तिसऱ्या खरेदीनंतर त्या युझरवर कोणतेही रेफरल रिवॉर्ड मिळणार नाही.',
        'faq_q4': 'मिळालेले कॉइन्स कसे वापरावेत?',
        'faq_a4': 'सर्व कॉइन्स तुमच्या Reward Wallet मध्ये जमा होतात आणि प्लॅन किंवा मॅन्युअल पेआउटसाठी वापरता येतात.',
      },
      'gu_IN': {
        'page_title': 'રેફર કરો અને કમાઓ',
        'faqs': 'FAQs',
        'banner_headline': 'દરેક રેફરલ પર મેળવો 100% સુધી\nરિવોર્ડ કોઇન્સ',
        'copied_toast': 'રેફરલ કોડ "$param" કોપી થયો!',
        'rewards_row_title': 'રેફરલ રિવોર્ડ્સ',
        'how_it_works': 'આ કેવી રીતે કામ કરે છે?',
        'tcs': 'નિયમો અને શરતો',
        'card_title': 'મિત્ર સબસ્ક્રિપ્શન પ્લાન લેશે',
        'card_sub': '1st પર 50% • 2nd પર 25% • 3rd પર 25%',
        'you_earn': 'તમારી કમાણી',
        'up_to_100': '100% સુધી',
        'whatsapp_btn': 'વ્હોટ્સએપ દ્વારા આમંત્રણ આપો',
        'refer_now_btn': 'હવે રેફર કરો',
        // T&Cs Bottom Sheet
        'tc_sheet_title': 'નિયમો અને શરતો (Terms & Conditions)',
        'tc_1': 'પ્રથમ ખરીદી (50%): તમારા મિત્ર દ્વારા પ્રથમ વખત સબસ્ક્રિપ્શન ખરીદવા પર રકમના 50% કોઇન્સ તમારા વૉલેટમાં જમા થશે.',
        'tc_2': 'બીજી ખરીદી (25%): તે જ યુઝર બીજી વખત પ્લાન રિન્યુ કરે ત્યારે 25% રકમ તમારા વૉલેટમાં જમા થશે.',
        'tc_3': 'ત્રીજી ખરીદી (25%): ત્રીજી વખત સબસ્ક્રિપ્શન લેવા પર પણ 25% રકમ તમારા વૉલેટમાં જમા થશે.',
        'tc_4': 'મહત્તમ મર્યાદા: આ લાભ પ્રતિ યુઝર પ્રથમ 3 ખરીદી માટે જ છે. ત્રીજી ખરીદી પછી કોઈ કમિશન મળશે નહીં.',
        'tc_5': 'વૉલેટ ઉપયોગ: 1 રિવોર્ડ કોઇન = ₹1 મૂલ્ય. તેનો ઉપયોગ પ્લાન ડિસ્કાઉન્ટ અથવા મેન્યુઅલ પેઆઉટ માટે કરી શકાય છે.',
        'tc_6': 'યોગ્ય ઉપયોગ નીતિ: નકલી અથવા ડુપ્લિકેટ એકાઉન્ટ જણાશે તો રિવોર્ડ રદ કરવામાં આવશે.',
        // FAQs Bottom Sheet
        'faq_sheet_title': 'વારંવાર પૂછાતા પ્રશ્નો (FAQs)',
        'faq_q1': 'હું મિત્રને રેફર કેવી રીતે કરી શકું?',
        'faq_a1': '"હવે રેફર કરો" અથવા "વ્હોટ્સએપ" બટન પર ટેપ કરીને તમારો રેફરલ કોડ શેર કરો.',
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

  /// Opens a sleek bottom sheet with a floating close (×) button above top-right,
  /// displaying all referral policy points cleanly instead of cluttering the main screen.
  void _showTermsBottomSheet() {
    final points = [
      _getText('tc_1'),
      _getText('tc_2'),
      _getText('tc_3'),
      _getText('tc_4'),
      _getText('tc_5'),
      _getText('tc_6'),
    ];

    _openFloatingCloseBottomSheet(
      title: _getText('tc_sheet_title'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: points
            .map(
              (point) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Icon(
                        Icons.circle,
                        size: 5.5,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        point,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF334155),
                          height: 1.48,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  /// Opens the FAQs bottom sheet from the top-right "FAQs" pill.
  void _showFaqsBottomSheet() {
    final faqs = [
      (_getText('faq_q1'), _getText('faq_a1')),
      (_getText('faq_q2'), _getText('faq_a2')),
      (_getText('faq_q3'), _getText('faq_a3')),
      (_getText('faq_q4'), _getText('faq_a4')),
    ];

    _openFloatingCloseBottomSheet(
      title: _getText('faq_sheet_title'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: faqs
            .map(
              (faq) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: Icon(
                            Icons.circle,
                            size: 5.5,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            faq.$1,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.only(left: 15.5),
                      child: Text(
                        faq.$2,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF475569),
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  void _openFloatingCloseBottomSheet({
    required String title,
    required Widget content,
  }) {
    Get.bottomSheet(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Floating circular close button right above the sheet
          Padding(
            padding: const EdgeInsets.only(right: 16, bottom: 12),
            child: Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Color(0xFF1E293B),
                    size: 20,
                  ),
                ),
              ),
            ),
          ),

          // Sheet body
          Flexible(
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight: Get.height * 0.72,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Drag handle
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(top: 12, bottom: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Flexible(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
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
    final referralCode = _getReferralCode();
    final localizationController = Get.find<LocalizationController>();
    final walletController = Get.isRegistered<WalletController>()
        ? Get.find<WalletController>()
        : Get.put(WalletController());

    return Obx(() {
      // Re-triggers build on language switch
      final _ = localizationController.currentLanguageCode;
      final coins = walletController.coinBalance.value;

      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: SafeArea(
            bottom: false,
            child: Container(
              height: 60,
              color: const Color(0xFFF8FAFC),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: Color(0xFF0F172A),
                      size: 22,
                    ),
                    splashRadius: 22,
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Text(
                      _getText('page_title'),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const LanguageButton(compact: true),
                  const SizedBox(width: 8),
                  // FAQs pill button
                  InkWell(
                    onTap: _showFaqsBottomSheet,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.help_outline_rounded,
                            size: 16,
                            color: Color(0xFF1E293B),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _getText('faqs'),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── 1. Clean Hero Banner Card ──────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(14, 16, 16, 16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF2E6F67),
                            Color(0xFF245952),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF245952).withValues(alpha: 0.2),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Left illustration graphic
                          const _BannerIllustration(),
                          const SizedBox(width: 12),

                          // Right headline + referral code copy pill
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _getText('banner_headline'),
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    height: 1.32,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () => _copyCode(referralCode),
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.22),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: Colors.white.withValues(alpha: 0.14),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            referralCode,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 1.1,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.copy_rounded,
                                            color: Colors.white,
                                            size: 15,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── 2. Referral Rewards Row Card ───────────────────────
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => Get.toNamed(RouteHelper.getWalletRoute()),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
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
                              const Icon(
                                Iconsax.gift,
                                color: Color(0xFF334155),
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _getText('rewards_row_title'),
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                              Text(
                                '$coins',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(width: 5),
                              const _GoldCoinIcon(size: 18),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFF64748B),
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── 3. HOW IT WORKS? + T&Cs Header ─────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _getText('how_it_works'),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF334155),
                              letterSpacing: 0.6,
                            ),
                          ),
                          GestureDetector(
                            onTap: _showTermsBottomSheet,
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: Text(
                                _getText('tcs'),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF2563EB),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ── 4. Single Clean Summary Card (Points open in sheet) ──
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: _showTermsBottomSheet,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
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
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _getText('card_title'),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _getText('card_sub'),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF64748B),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _getText('you_earn'),
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2563EB),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _getText('up_to_100'),
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        const _GoldCoinIcon(size: 16),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── 5. Bottom Fixed Action Buttons (Clean Pill Style) ───────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(
                  top: BorderSide(color: Color(0xFFF1F5F9)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Outlined Secondary Action: Invite via WhatsApp
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => _shareViaWhatsApp(referralCode),
                        icon: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 18,
                          color: Color(0xFF16A34A),
                        ),
                        label: Text(
                          _getText('whatsapp_btn'),
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Primary Solid Action: Refer Now
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () => _shareViaSystem(referralCode),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          _getText('refer_now_btn'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _BannerIllustration extends StatelessWidget {
  const _BannerIllustration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 82,
      height: 82,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
          ),
          Transform.rotate(
            angle: -0.25,
            child: const Icon(
              Icons.campaign_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
          const Positioned(
            top: 8,
            right: 8,
            child: _GoldCoinIcon(size: 16),
          ),
          Positioned(
            bottom: 10,
            left: 8,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: const Color(0xFFFDE047).withValues(alpha: 0.85),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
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
        size: size * 0.62,
        color: const Color(0xFF92400E),
      ),
    );
  }
}
