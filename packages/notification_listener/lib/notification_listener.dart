import 'notification_listener_platform_interface.dart';

class NotificationListenerPlugin {
  Future<String?> getPlatformVersion() {
    return NotificationListenerPlatform.instance.getPlatformVersion();
  }
}
