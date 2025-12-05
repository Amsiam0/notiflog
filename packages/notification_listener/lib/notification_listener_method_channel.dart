import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'notification_listener_platform_interface.dart';

/// An implementation of [NotificationListenerPlatform] that uses method channels.
class MethodChannelNotificationListener extends NotificationListenerPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('notification_listener');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
