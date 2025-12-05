import 'package:flutter_test/flutter_test.dart';
import 'package:notification_listener/notification_listener.dart';
import 'package:notification_listener/notification_listener_platform_interface.dart';
import 'package:notification_listener/notification_listener_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockNotificationListenerPlatform
    with MockPlatformInterfaceMixin
    implements NotificationListenerPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final NotificationListenerPlatform initialPlatform =
      NotificationListenerPlatform.instance;

  test('$MethodChannelNotificationListener is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelNotificationListener>());
  });

  test('getPlatformVersion', () async {
    NotificationListenerPlugin notificationListenerPlugin =
        NotificationListenerPlugin();
    MockNotificationListenerPlatform fakePlatform =
        MockNotificationListenerPlatform();
    NotificationListenerPlatform.instance = fakePlatform;

    expect(await notificationListenerPlugin.getPlatformVersion(), '42');
  });
}
