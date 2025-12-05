import 'package:isar/isar.dart';

part 'notification_entity.g.dart';

@collection
class NotificationEntity {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late String packageName;

  @Index()
  late DateTime timestamp;

  @Index(type: IndexType.value, caseSensitive: false)
  String? title;

  @Index(type: IndexType.value, caseSensitive: false)
  String? content;

  @Index()
  String? icon; // Base64 encoded app icon

  @Index()
  String? notificationImage; // Base64 encoded notification picture

  bool isRead = false;
}
