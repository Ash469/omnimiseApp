import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import '../screens/verification/verification_detail_screen.dart';
import '../screens/requests/contact_response_screen.dart';
import '../screens/requests/background_check_response_screen.dart';

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.data,
    required this.timestamp,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'data': data,
        'timestamp': timestamp.toIso8601String(),
        'isRead': isRead,
      };

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        id: json['id'],
        title: json['title'],
        body: json['body'],
        data: Map<String, dynamic>.from(json['data'] ?? {}),
        timestamp: DateTime.parse(json['timestamp']),
        isRead: json['isRead'] ?? false,
      );
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const String _storageKey = 'cached_notifications_v1';

  // Android Channel for local notifications
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel', // id
    'High Importance Notifications', // title
    description:
        'This channel is used for important notifications.', // description
    importance: Importance.max,
  );

  // For Inbox logic
  final List<NotificationModel> _notifications = [];
  final ValueNotifier<int> unreadCount = ValueNotifier<int>(0);

  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications);

  Future<void> init() async {
    if (_initialized) return;

    // 1. Setup Local Notifications
    await _setupLocalNotifications();

    // 2. Load cached notifications
    await _loadFromStorage();

    // 3. Request Permission
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // 4. Handle Foreground Messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _addToInbox(message);
      _showForegroundNotification(message);
    });

    // 5. Handle Notification Clicks
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationClick(message);
    });

    // 6. Handle Initial Message
    RemoteMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationClick(initialMessage);
    }

    _initialized = true;
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? encoded = prefs.getString(_storageKey);
      if (encoded != null) {
        final List<dynamic> decoded = jsonDecode(encoded);
        _notifications.clear();
        _notifications.addAll(
          decoded.map((item) => NotificationModel.fromJson(item)).toList(),
        );

        // Update unread count
        unreadCount.value = _notifications.where((n) => !n.isRead).length;
      }
    } catch (e) {
      print('Error loading notifications: $e');
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encoded = jsonEncode(
        _notifications.map((n) => n.toJson()).toList(),
      );
      await prefs.setString(_storageKey, encoded);
    } catch (e) {
      print('Error saving notifications: $e');
    }
  }

  Future<void> _setupLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Optional: Local notification click handling
      },
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);
  }

  void _addToInbox(RemoteMessage message) {
    if (message.notification == null) return;

    final newNotif = NotificationModel(
      id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: message.notification?.title ?? 'Notification',
      body: message.notification?.body ?? '',
      data: message.data,
      timestamp: DateTime.now(),
    );

    _notifications.insert(0, newNotif);
    unreadCount.value++;
    _saveToStorage(); // Persist
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1 && !_notifications[index].isRead) {
      _notifications[index].isRead = true;
      unreadCount.value = (unreadCount.value - 1).clamp(0, 999);
      _saveToStorage(); // Persist
    }
  }

  void clearAll() {
    _notifications.clear();
    unreadCount.value = 0;
    _saveToStorage(); // Persist
  }

  Future<String?> getToken() async {
    return await _fcm.getToken();
  }

  void _showForegroundNotification(RemoteMessage message) {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null) {
      // Show ONLY in system tray/status bar
      _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            icon: android?.smallIcon ?? '@mipmap/ic_launcher',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
    }
  }

  void _handleNotificationClick(RemoteMessage message) {
    _markMessageAsReadByData(message.data);

    Future.delayed(const Duration(milliseconds: 500), () {
      final String? type = message.data['type'];
      final String? requestId =
          message.data['requestId'] ?? message.data['request_id'];

      if (requestId != null) {
        if (type == 'verification_request_incoming' ||
            type == 'verification_request_update') {
          navigatorKey.currentState?.push(
            MaterialPageRoute(
              builder: (_) => VerificationDetailScreen(requestId: requestId),
            ),
          );
        } else if (type == 'contact_request_incoming') {
          navigatorKey.currentState?.push(
            MaterialPageRoute(
              builder: (_) => ContactResponseScreen(requestId: requestId),
            ),
          );
        } else if (type == 'background_check_incoming') {
          navigatorKey.currentState?.push(
            MaterialPageRoute(
              builder: (_) =>
                  BackgroundCheckResponseScreen(requestId: requestId),
            ),
          );
        }
      }
    });
  }

  void _markMessageAsReadByData(Map<String, dynamic> data) {
    final requestId = data['requestId'] ?? data['request_id'];
    if (requestId != null) {
      final index = _notifications.indexWhere((n) =>
          n.data['requestId'] == requestId ||
          n.data['request_id'] == requestId);
      if (index != -1) markAsRead(_notifications[index].id);
    }
  }
}
