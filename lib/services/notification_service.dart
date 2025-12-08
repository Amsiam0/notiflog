import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/notification_entity.dart';
import '../models/selected_app.dart';

class NotificationService extends GetxService {
  static const platform = MethodChannel('com.example.notiflog/notifications');
  static const eventChannel = EventChannel(
    'com.example.notiflog/notification_stream',
  );

  late Isar isar;
  final RxList<NotificationEntity> notifications = <NotificationEntity>[].obs;

  Future<NotificationService> init() async {
    await _initDb();
    return this;
  }

  Future<void> _initDb() async {
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open([
      NotificationEntitySchema,
      SelectedAppSchema,
    ], directory: dir.path);

    // Load initial data
    _loadNotifications();

    // Start listening to native stream
    _startListening();
  }

  void _loadNotifications() async {
    final stored = await isar.notificationEntitys
        .where()
        .sortByTimestampDesc()
        .findAll();
    notifications.assignAll(stored);
  }

  void _startListening() {
    eventChannel.receiveBroadcastStream().listen(
      (dynamic event) {
        if (event is Map) {
          final data = Map<String, dynamic>.from(event);
          _saveNotification(data);
        }
      },
      onError: (dynamic error) {
        if (kDebugMode) {
          print("Error receiving notification: $error");
        }
      },
    );
  }

  Future<void> _saveNotification(Map<String, dynamic> data) async {
    final packageName = data['package'] as String? ?? 'unknown';
    final title = data['title'] as String?;
    final content = data['text'] as String?;
    final icon = data['icon'] as String?;
    final image = data['image'] as String?;
    final timestamp =
        data['timestamp'] as int? ?? DateTime.now().millisecondsSinceEpoch;

    // Filter empty messages
    if ((content == null || content.trim().isEmpty) &&
        (image == null || image.trim().isEmpty)) {
      return;
    }

    // Check if package is whitelisted
    final prefs = await SharedPreferences.getInstance();
    final whitelist = prefs.getStringList('whitelist') ?? [];

    // Also check Isar for whitelist as we migrated
    final savedApps = await isar.selectedApps.where().findAll();
    final isarWhitelist = savedApps.map((e) => e.packageName).toSet();

    if (whitelist.isEmpty && isarWhitelist.isEmpty) {
      // If nothing selected, maybe save nothing? Or save all?
      // User requirement: "select which applications... should be tracked"
      // So if nothing selected, save nothing.
      return;
    }

    if (!whitelist.contains(packageName) &&
        !isarWhitelist.contains(packageName)) {
      return;
    }

    final notification = NotificationEntity()
      ..packageName = packageName
      ..title = title
      ..content = content
      ..timestamp = DateTime.fromMillisecondsSinceEpoch(timestamp)
      ..icon = icon
      ..notificationImage = image;

    final existing = await isar.notificationEntitys.where().findAll();

    if (existing.any(
      (n) =>
          n.timestamp == notification.timestamp &&
          n.packageName == notification.packageName &&
          n.title == notification.title &&
          n.content == notification.content,
    )) {
      if (kDebugMode) {
        print("Duplicate notification detected, skipping save.");
      }
      return;
    }

    await isar.writeTxn(() async {
      await isar.notificationEntitys.put(notification);
    });

    notifications.insert(0, notification);
  }

  Future<bool> requestPermission() async {
    try {
      final bool result = await platform.invokeMethod(
        'requestNotificationPermission',
      );
      return result;
    } on PlatformException catch (e) {
      if (kDebugMode) {
        print("Failed to request permission: '${e.message}'.");
      }
      return false;
    }
  }

  Future<bool> isPermissionGranted() async {
    try {
      return await platform.invokeMethod('isNotificationPermissionGranted');
    } on PlatformException catch (_) {
      return false;
    }
  }

  Future<void> clearAll() async {
    await isar.writeTxn(() async {
      await isar.notificationEntitys.clear();
    });
    notifications.clear();
  }

  Future<void> deleteNotification(Id id) async {
    await isar.writeTxn(() async {
      await isar.notificationEntitys.delete(id);
    });
    notifications.removeWhere((n) => n.id == id);
  }
}
