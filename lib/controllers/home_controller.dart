import 'package:get/get.dart';
import '../services/notification_service.dart';
import '../models/notification_entity.dart';

class HomeController extends GetxController {
  final NotificationService _service = Get.find<NotificationService>();

  // Expose notifications to UI
  RxList<NotificationEntity> get notifications => _service.notifications;

  @override
  void onReady() {
    super.onReady();
    checkPermission();
  }

  void checkPermission() async {
    bool granted = await _service.isPermissionGranted();
    if (!granted) {
      Get.defaultDialog(
        title: "Permission Required",
        middleText: "We need notification access to track your history.",
        textConfirm: "Grant",
        onConfirm: () {
          _service.requestPermission();
          Get.back();
        },
        textCancel: "Later",
      );
    }
  }

  void clearAll() {
    _service.clearAll();
  }

  void delete(int id) {
    _service.deleteNotification(id);
  }
}
