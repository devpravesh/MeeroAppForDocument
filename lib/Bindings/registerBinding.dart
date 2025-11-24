import 'package:get/get.dart';
import 'package:meerolink/DigiLocker/digilocker_controller.dart';

import '../FarmerSignUp/controller/controller.dart';

class RegisterBinding implements Bindings {
  @override
  void dependencies() {
    Get.put<RegisterController>(RegisterController());
    Get.put<DigilockerController>(DigilockerController());
  }
}
