import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'notification_listener_method_channel.dart';

abstract class NotificationListenerPlatform extends PlatformInterface {
  /// Constructs a NotificationListenerPlatform.
  NotificationListenerPlatform() : super(token: _token);

  static final Object _token = Object();

  static NotificationListenerPlatform _instance = MethodChannelNotificationListener();

  /// The default instance of [NotificationListenerPlatform] to use.
  ///
  /// Defaults to [MethodChannelNotificationListener].
  static NotificationListenerPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [NotificationListenerPlatform] when
  /// they register themselves.
  static set instance(NotificationListenerPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
