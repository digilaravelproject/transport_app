import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/services/config/env_config.dart';
import 'core/services/notifications/push_notification_service.dart';
import 'core/theme/theme_controller.dart';
import 'core/services/storage/shared_prefs.dart';
import 'core/services/translations/localization_controller.dart';
import 'core/services/translations/translation_loader.dart';
import 'core/constants/app_constants.dart';
import 'firebase_options.dart';

Future<void> initApp() async {
  // Set environment configuration
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Configure Crashlytics error reporting
  if (!kIsWeb) {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  // Register background FCM handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await EnvConfig.load();

  // Initialize shared preferences
  await SharedPrefs.init();

  // Initialize push notification service
  final pushService = Get.put(PushNotificationService(), permanent: true);
  await pushService.initialize();

  // Register controllers
  // Get.lazyPut(() => ThemeController());
  Get.put(ThemeController()); // instead of Get.lazyPut

  // Load translations
  Map<String, Map<String, String>> languages = {};
  for (var language in AppConstants.languages) {
    languages[language.code] = await TranslationLoader.load(language.code);
  }
  Get.put(languages, tag: 'languages');

  // Initialize localization
  Get.put(LocalizationController());

  // Initialize theme
  // await Get.find<ThemeController>().initTheme();


}
