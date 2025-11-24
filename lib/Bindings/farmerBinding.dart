import 'package:meerolink/Farmer/Controller/farmer_controller.dart';
import 'package:meerolink/Farmer/packaging/controller.dart';
import 'package:get/get.dart';

class FarmerBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FarmerController>(() => FarmerController());
  }
}

class FarmerPackagingBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<FarmerPackagingController>(() => FarmerPackagingController());
  }
}
