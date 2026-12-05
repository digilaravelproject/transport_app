import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../firebase_options.dart';
import '../../../features/dashboard/controllers/home_controller.dart';
import '../../../features/notifications/controllers/notification_controller.dart';
import '../../../features/notifications/domain/models/notification_model.dart';
import '../../../routes/route_helper.dart';
import '../../theme/app_colors.dart';
import '../../utils/logger.dart';
import '../storage/shared_prefs.dart';

/// Top-level background message handler required by `firebase_messaging`.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  Logger.d('📩 Background FCM message received: ${message.messageId}');
}

class PushNotificationService extends GetxService {
  static const String _fcmTokenPrefKey = 'fcm_token';

  static PushNotificationService get instance =>
      Get.find<PushNotificationService>();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final RxnString fcmToken = RxnString();

  RemoteMessage? _pendingInitialMessage;
  bool _initialized = false;

  /// Initializes Firebase Cloud Messaging permissions, token listeners,
  /// foreground banners, background tap handlers, and terminated launch state.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      // Load cached token immediately if available
      final cachedToken = SharedPrefs.getString(_fcmTokenPrefKey);
      if (cachedToken != null && cachedToken.isNotEmpty) {
        fcmToken.value = cachedToken;
      }

      // Display heads-up notifications while app is in foreground on iOS
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        await _messaging.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }

      // Listen for foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Listen for notification taps when app is in background
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      // Listen for token rotation
      _messaging.onTokenRefresh.listen((newToken) async {
        fcmToken.value = newToken;
        await SharedPrefs.setString(_fcmTokenPrefKey, newToken);
        Logger.d('🔄 FCM Token refreshed: $newToken');
      });

      // Check if app was opened from a terminated state via notification tap
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        _pendingInitialMessage = initialMessage;
      }

      // Request notification permissions & fetch FCM token without blocking splash
      unawaited(_requestPermissionAndFetchToken());
    } catch (e) {
      Logger.e('PushNotificationService init error: $e');
    }
  }

  Future<void> _requestPermissionAndFetchToken() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      Logger.d('🔔 Notification permission status: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        final token = await getToken();
        if (token != null) {
          Logger.d('🔥 FCM Token: $token');
        }
      }
    } catch (e) {
      Logger.e('Error requesting notification permission / token: $e');
    }
  }

  /// Returns the current FCM registration token and caches it locally.
  Future<String?> getToken() async {
    try {
      final token = await _messaging.getToken();
      if (token != null && token.isNotEmpty) {
        fcmToken.value = token;
        await SharedPrefs.setString(_fcmTokenPrefKey, token);
      }
      return token;
    } catch (e) {
      Logger.e('Error fetching FCM token: $e');
      return fcmToken.value;
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      Logger.d('📢 Subscribed to topic: $topic');
    } catch (e) {
      Logger.e('Topic subscribe error ($topic): $e');
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      Logger.d('🔕 Unsubscribed from topic: $topic');
    } catch (e) {
      Logger.e('Topic unsubscribe error ($topic): $e');
    }
  }

  /// Call once the app has navigated to Dashboard so any notification tap
  /// from a terminated state routes cleanly.
  void handlePendingInitialMessage() {
    final pending = _pendingInitialMessage;
    if (pending == null) return;
    _pendingInitialMessage = null;
    Future.delayed(const Duration(milliseconds: 350), () {
      _handleNotificationTap(pending);
    });
  }

  void _handleForegroundMessage(RemoteMessage message) {
    Logger.d('📩 Foreground FCM message: ${message.data}');
    _refreshNotificationLists();

    final title = message.notification?.title ??
        message.data['title']?.toString() ??
        'New Notification';
    final body = message.notification?.body ??
        message.data['body']?.toString() ??
        message.data['message']?.toString() ??
        '';

    // On Android, show an interactive in-app banner when in foreground
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      Get.snackbar(
        title,
        body,
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.textColorPrimary,
        colorText: Colors.white,
        margin: const EdgeInsets.all(14),
        borderRadius: 14,
        duration: const Duration(seconds: 4),
        icon: Container(
          margin: const EdgeInsets.only(left: 8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Iconsax.notification,
            color: AppColors.primaryColor,
            size: 20,
          ),
        ),
        onTap: (_) {
          if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
          _handleNotificationTap(message);
        },
      );
    }
  }

  void _handleNotificationTap(RemoteMessage message) {
    Logger.d('👆 Notification tapped: ${message.data}');
    _refreshNotificationLists();

    final title = message.notification?.title ??
        message.data['title']?.toString() ??
        '';
    final body = message.notification?.body ??
        message.data['body']?.toString() ??
        message.data['message']?.toString() ??
        '';

    if (title.isEmpty && body.isEmpty) {
      Get.toNamed(RouteHelper.getNotificationsRoute());
      return;
    }

    final notificationModel = NotificationModel(
      id: int.tryParse(message.data['id']?.toString() ?? '') ?? 0,
      type: message.data['type']?.toString() ?? 'general',
      title: title,
      message: body,
      data: message.data.isNotEmpty ? Map<String, dynamic>.from(message.data) : null,
      isRead: false,
      priority: message.data['priority']?.toString() ?? 'normal',
      createdAt: (message.sentTime ?? DateTime.now()).toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
    );

    Get.toNamed(
      RouteHelper.getNotificationDetailsRoute(),
      arguments: notificationModel,
    );
  }

  void _refreshNotificationLists() {
    if (Get.isRegistered<NotificationController>()) {
      Get.find<NotificationController>().fetchNotifications(isRefresh: true);
    }
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().refreshData();
    }
  }
}
