import 'package:get/get.dart';

import '../login/controller/logincontroller.dart';
import '../utils/checkupdate.dart';

class LoginBinding implements Bindings {
  @override
  void dependencies() {
    Get.put<LoginController>(
      LoginController(),
    );
    // Get.put<CheckVersionController>(CheckVersionController());
  }
}
