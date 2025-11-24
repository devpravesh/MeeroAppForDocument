import 'package:get/get.dart';
import '../MoistureSensor/Controller/moisture_sensors_controller.dart';

class MoistureSensorsBinding implements Bindings {
  @override
  void dependencies() {
    Get.put<MoistureSensorController>(MoistureSensorController());
  }
}
