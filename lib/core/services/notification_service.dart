import 'dart:convert';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../services/api_service.dart';
import '../../views/chat/lead_chat_screen.dart';
import '../../views/chat/unread_chats_screen.dart';
import '../../views/leads/lead_detail_screen.dart';
import 'storage_service.dart';

/// Top-level background handler required by Firebase Messaging.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    if (kDebugMode) {
      debugPrint('[FCM Background] id=${message.messageId}, data=${message.data}');
    }
    // Display data-only FCM messages in the tray when OS didn't get a `notification` block.
    if (message.notification == null) {
      final data = Map<String, dynamic>.from(message.data);
      final content = NotificationService.extractNotificationContent(
        data: data,
      );
      if (content.title.isNotEmpty || content.body.isNotEmpty) {
        await NotificationService.instance.ensureLocalNotificationsInitialized();
        final leadId = int.tryParse((data['lead_id'] ?? data['leadId'] ?? '').toString());
        await NotificationService.instance.showLocalNotification(
          id: leadId ?? message.hashCode,
          title: content.title,
          body: content.body,
          data: data,
        );
      }
    }
  } catch (e) {
    if (kDebugMode) {
      debugPrint('[FCM Background] init error: $e');
    }
  }
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static const String channelId = 'tmr_high_importance_channel';
  static const String channelName = 'TMR Properties Alerts';
  static const String channelDesc =
      'Real-time alerts for new property leads and incoming WhatsApp messages.';

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final ApiService _apiService = ApiService();

  bool _initialized = false;
  bool _localNotificationsInitialized = false;
  Future<void>? _syncInFlight;
  String? _lastSyncedAuthToken;
  String? _lastSyncedFcmToken;
  Map<String, dynamic>? _pendingNavigationData;

  /// Extract normalized title and body from FCM notification + data payloads.
  static ({String title, String body}) extractNotificationContent({
    String? notificationTitle,
    String? notificationBody,
    Map<String, dynamic> data = const {},
  }) {
    final rawTitle = notificationTitle ?? data['title']?.toString() ?? '';
    final rawBody =
        notificationBody ??
        data['body']?.toString() ??
        data['message']?.toString() ??
        data['text']?.toString() ??
        '';
    final title = rawTitle.trim().isNotEmpty ? rawTitle.trim() : 'TMR Properties';
    final body = rawBody.trim();
    return (title: title, body: body);
  }

  /// Currently opened WhatsApp chat lead ID, used to suppress duplicate popup banners
  /// and trigger instant in-chat sync instead.
  int? activeChatLeadId;

  /// Callback invoked when a push notification arrives while the app is in foreground.
  void Function(Map<String, dynamic> data)? onForegroundData;

  Future<void> init() async {
    if (_initialized) return;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      await ensureLocalNotificationsInitialized();

      // Foreground messages -> show heads-up local notification + refresh UI
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Background -> user tapped notification
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        handleNotificationTap(message.data);
      });

      // Listen for FCM token rotation (classic FCM token used by backend message.token)
      // ignore: deprecated_member_use
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
        await StorageService.saveFcmToken(newToken);
        await _sendTokenToBackend(newToken);
      });

      _initialized = true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[NotificationService] Initialization skipped or failed: $e');
      }
      return;
    }

    try {
      // Ensure iOS displays banners even in foreground
      await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[NotificationService] Foreground options error (non-fatal): $e');
      }
    }

    try {
      // Terminated -> app launched by tapping notification
      final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        _pendingNavigationData = Map<String, dynamic>.from(initialMessage.data);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[NotificationService] getInitialMessage error (non-fatal): $e');
      }
    }
  }

  /// Initialize local notifications & Android high-importance channel idempotently.
  Future<void> ensureLocalNotificationsInitialized() async {
    if (_localNotificationsInitialized) return;
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          try {
            final decoded = jsonDecode(payload);
            if (decoded is Map) {
              handleNotificationTap(Map<String, dynamic>.from(decoded));
            }
          } catch (_) {}
        }
      },
    );

    if (!kIsWeb && Platform.isAndroid) {
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          channelId,
          channelName,
          description: channelDesc,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );
    }
    _localNotificationsInitialized = true;
  }

  /// Request runtime notification permissions once an Activity is mounted.
  Future<void> requestPermissions() async {
    try {
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (!kIsWeb && Platform.isAndroid) {
        await ensureLocalNotificationsInitialized();
        final androidPlugin = _localNotifications
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.requestNotificationsPermission();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[NotificationService] Permission request error: $e');
      }
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final data = Map<String, dynamic>.from(message.data);
    final notification = message.notification;

    final type = (data['type'] ?? '').toString().toLowerCase();
    final leadId = int.tryParse((data['lead_id'] ?? data['leadId'] ?? '').toString());
    final isActiveChat =
        (type.contains('whatsapp') || type.contains('chat')) &&
        leadId != null &&
        leadId == activeChatLeadId;

    final content = extractNotificationContent(
      notificationTitle: notification?.title,
      notificationBody: notification?.body,
      data: data,
    );

    if (!isActiveChat && (content.title.isNotEmpty || content.body.isNotEmpty)) {
      if (!kIsWeb && Platform.isAndroid) {
        await showLocalNotification(
          id: leadId ?? message.hashCode,
          title: content.title,
          body: content.body,
          data: data,
        );
      }
    }

    onForegroundData?.call(data);
  }

  Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        icon: '@mipmap/ic_launcher',
      );
      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      const details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
      );

      await _localNotifications.show(
        id,
        title,
        body,
        details,
        payload: data != null ? jsonEncode(data) : null,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[NotificationService] showLocalNotification error: $e');
      }
    }
  }

  /// Fetch current device FCM token and upload to backend if user is authenticated.
  Future<void> syncFcmTokenWithBackend({bool force = false}) {
    if (_syncInFlight != null) {
      return _syncInFlight!;
    }
    final future = _performSyncFcmToken(force: force);
    _syncInFlight = future.whenComplete(() {
      if (identical(_syncInFlight, future)) {
        _syncInFlight = null;
      }
    });
    return _syncInFlight!;
  }

  Future<void> _performSyncFcmToken({bool force = false}) async {
    if (!_initialized) {
      await init();
    }
    if (!_initialized) return;

    final authToken = StorageService.getToken();
    if (authToken == null || authToken.isEmpty) return;

    try {
      // ignore: deprecated_member_use
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken == null || fcmToken.isEmpty) return;

      await StorageService.saveFcmToken(fcmToken);

      if (!force &&
          _lastSyncedAuthToken == authToken &&
          _lastSyncedFcmToken == fcmToken) {
        return;
      }

      await _sendTokenToBackend(fcmToken);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[NotificationService] syncFcmToken error: $e');
      }
    }
  }

  Future<void> _sendTokenToBackend(String fcmToken) async {
    final authToken = StorageService.getToken();
    if (authToken == null || authToken.isEmpty) return;

    try {
      final deviceType = kIsWeb
          ? 'web'
          : (Platform.isIOS ? 'ios' : 'android');
      await _apiService.saveFcmToken(
        fcmToken: fcmToken,
        deviceType: deviceType,
      );
      _lastSyncedAuthToken = authToken;
      _lastSyncedFcmToken = fcmToken;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[NotificationService] saveFcmToken API failed (non-fatal): $e');
      }
    }
  }

  /// Unregister FCM token on backend before clearing user session on logout.
  Future<void> unregisterFcmToken() async {
    final authToken = StorageService.getToken();
    String? fcmToken = StorageService.getFcmToken();
    if ((fcmToken == null || fcmToken.isEmpty) && _initialized) {
      try {
        // ignore: deprecated_member_use
        fcmToken = await FirebaseMessaging.instance.getToken();
      } catch (_) {}
    }

    if (authToken != null &&
        authToken.isNotEmpty &&
        fcmToken != null &&
        fcmToken.isNotEmpty) {
      try {
        await _apiService.removeFcmToken(fcmToken: fcmToken);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[NotificationService] removeFcmToken API failed (non-fatal): $e');
        }
      }
    }

    _lastSyncedAuthToken = null;
    _lastSyncedFcmToken = null;
    await StorageService.clearFcmToken();
  }

  /// Processes any notification tap that launched the app from a terminated state.
  void consumePendingNotificationNavigation() {
    if (_pendingNavigationData == null) return;
    final data = _pendingNavigationData!;
    _pendingNavigationData = null;
    handleNotificationTap(data);
  }

  /// Deep-links from notification payload to the corresponding lead or WhatsApp chat screen.
  void handleNotificationTap(Map<String, dynamic> data) {
    final authToken = StorageService.getToken();
    if (authToken == null || authToken.isEmpty) return;

    final nav = navigatorKey.currentState;
    if (nav == null) {
      _pendingNavigationData = data;
      return;
    }

    final type = (data['type'] ?? '').toString().toLowerCase();
    final leadId = int.tryParse((data['lead_id'] ?? data['leadId'] ?? '').toString());
    final leadName = (data['lead_name'] ?? data['leadName'] ?? 'Property Lead').toString();
    final phone = (data['phone'] ?? '').toString();

    if (type.contains('whatsapp') || type.contains('chat')) {
      if (leadId != null && leadId > 0) {
        nav.push(
          MaterialPageRoute(
            builder: (_) => LeadChatScreen(
              leadId: leadId,
              leadName: leadName,
              phone: phone,
            ),
          ),
        );
      } else {
        nav.push(
          MaterialPageRoute(builder: (_) => const UnreadChatsScreen()),
        );
      }
      return;
    }

    if (leadId != null && leadId > 0) {
      nav.push(
        MaterialPageRoute(
          builder: (_) => LeadDetailScreen(leadId: leadId),
        ),
      );
    }
  }
}
