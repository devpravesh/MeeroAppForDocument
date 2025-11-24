import 'package:get/get.dart';

import '../Irrigation/Controller/Irrigation_Controller.dart';

class IrrigationBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<IrrigationController>(() => IrrigationController());
  }
}
