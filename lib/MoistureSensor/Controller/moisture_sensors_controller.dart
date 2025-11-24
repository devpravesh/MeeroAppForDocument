import 'package:meerolink/MoistureSensor/Model/moisture_sensor_detail.dart';
import 'package:get/get.dart';

import '../Model/farmerlist_model.dart';
import '../Model/moisture_sensor_model.dart';
import '../Services/moistureSensorServices.dart';

class MoistureSensorController extends GetxController {
  RxList<MoistureSensorModel> moistureSensorsResp = <MoistureSensorModel>[].obs;
  RxBool isSensorsLoading = true.obs;
  getMoistureSensors() async {
    try {
      isSensorsLoading(true);
      var resp = await MoistureSensorServices().getMoistureSensors(1);
      if (resp != null) {
        moistureSensorsResp.assign(resp);
      }
    } finally {
      isSensorsLoading(false);
    }
  }

  RxList<FarmerListModel> farmerlistResp = <FarmerListModel>[].obs;
  // RxBool isSensorsLoading = true.obs;
  getfarmers() async {
    try {
      // isSensorsLoading(true);
      var resp = await MoistureSensorServices().getfarmer("");
      if (resp != null) {
        farmerlistResp.assign(resp);
      }
    } finally {
      // isSensorsLoading(false);
    }
  }

  final RxList<MoistureSensorDetailModel> sensorDetailResp =
      <MoistureSensorDetailModel>[].obs;
  RxBool isSensordetailLoading = true.obs;
  // getmoistureSensordetail(id) async {
  //   try {
  //     isSensordetailLoading(true);
  //     var resp = await MoistureSensorServices().getmoistureSensordetail(id);
  //     if (resp != null) {
  //       sensorDetailResp.assign(resp);
  //     }
  //   } finally {
  //     isSensordetailLoading(false);
  //   }
  // }

  // final RxList<FarmBlockDetailModel> farmblockList =
  //     <FarmBlockDetailModel>[].obs;
}
