import 'package:meerolink/FPO/Controller/fpoController.dart';
import 'package:get/get.dart';

class FPOBinding implements Bindings {
  @override
  void dependencies() {
    Get.put<FPOController>(FPOController());
  }
}
