import 'package:get/get.dart';

import '../Dashboard/controller/dashboardcontroller.dart';
import '../WeatherApp/controller/global_controller.dart';

class DashboardBinding implements Bindings {
  @override
  void dependencies() {
    Get.put<DashboardController>(
      DashboardController(),permanent: true
    );
    Get.put<GlobalController>(GlobalController());
    // Get.put<CheckVersionController>(CheckVersionController());
  }
}
