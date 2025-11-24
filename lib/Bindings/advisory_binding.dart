import 'package:get/get.dart';
import 'package:meerolink/Advisory/controller/advisory_controller.dart';
import 'package:meerolink/new_advisory/controller/advisory_controller_farmer.dart';

class AdvisoryBinding implements Bindings {
  @override
  void dependencies() {
    Get.put<AllAdvisoryController>(AllAdvisoryController());
    Get.put<AdvisoryController>(AdvisoryController());
  }
}
