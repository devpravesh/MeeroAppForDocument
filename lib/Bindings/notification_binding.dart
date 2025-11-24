import 'package:get/get.dart';
import 'package:meerolink/notifications/controller/notification_controller.dart';

class NotificationBinding implements Bindings {
  @override
  void dependencies() {
    Get.put<NotificationController>(NotificationController());
  }
}
