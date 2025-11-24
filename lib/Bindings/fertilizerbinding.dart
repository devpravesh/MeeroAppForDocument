import 'package:get/get.dart';

import '../Farmer/FertilizerAndPesticide/Controller/controller.dart';

class FertilizerBinding implements Bindings {
  @override
  void dependencies() {
    Get.put<FertilizerController>(FertilizerController());
  }
}
