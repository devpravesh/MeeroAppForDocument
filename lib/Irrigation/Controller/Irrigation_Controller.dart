import 'dart:developer';

import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/Irrigation/Model/irrigationsummary_model.dart';
import 'package:meerolink/Irrigation/irrigation_services.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

import '../../utils/network_service/api_endpoints.dart';
import '../../utils/network_service/network_client.dart';

class IrrigationController extends NetworkClient {
  var showFilter = false.obs;
  final DashboardController _dashboardController =
      Get.find<DashboardController>();
  RxList<IrrigationSummary> irrigationsummaryresp = <IrrigationSummary>[].obs;
  RxBool isLoading = true.obs;
  @override
  void onInit() {
    log(_dashboardController.moisturesensors.toString());
    if (_dashboardController.moisturesensors != null) {
      getIrrigationSummary(
          _dashboardController.moisturesensors!.isNotEmpty
              ? _dashboardController.moisturesensors![0]['farmBlockId']
              : "",
          null,
          null);
    } else {
      isLoading.value = false;
    }

    super.onInit();
  }

  Future getIrrigationSummary(var farmBlockid, todate, fromdate) async {
    try {
      isLoading(true);
      final resp = await IrrigationServices.getIrrigation(
        userid: _dashboardController.userId,
        farmblockId: farmBlockid,
        toDate: todate,
        fromDate: fromdate,
      );

      if (resp != null) {
        // log(resp.toString(), name: "from controller");
        irrigationsummaryresp.assign(resp);
      }
    } finally {
      isLoading(false);
    }
  }

  var irrigationaDropdownValues;
  RxBool dropdownLoding = true.obs;
  Future getIrrigationaDropDownValues() async {
    dropdownLoding(true);
    try {
      var response = await get(
        url: ApiEndPoints.getirrigationmaster,
        isCompanyId: false,
        params: {},
      );
      logger.d(response.data);
      if (response.statusCode == 200) {
        if (response.data['status'] == "success") {
          irrigationaDropdownValues = response.data['irrigationSystem'];
        } else {
          Fluttertoast.showToast(msg: response.data['msg'].toString());
        }
      } else {
        Fluttertoast.showToast(
            msg: 'Failed to fetch data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      logger.d(e);
      Fluttertoast.showToast(msg: 'An error occurred: $e');
    } finally {
      dropdownLoding(false);
    }
  }
}
