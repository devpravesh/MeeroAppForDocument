// ignore_for_file: prefer_typing_uninitialized_variables

import 'package:meerolink/Farmer/services/farm_services.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ViewSoilTestController extends NetworkClient {
  var isSummaryLoading = true.obs;
  var soilSummaryList = List<dynamic>.empty(growable: true).obs;

  var soilDetailResponse;
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();
  Future getSoilReportForCompanyList() async {
    var soilSummaryResponse = await get(
        url: ApiEndPoints.getSoilReportForCompanyList,
        params: {
          "fromDate": startDateController.text,
          "toDate": endDateController.text,
        },
        isCompanyId: true);

    if (soilSummaryResponse.statusCode == 200) {
      soilSummaryList.clear();
      soilSummaryList
          .addAll(soilSummaryResponse.data['soilsample'] as Iterable);
      isSummaryLoading.value = false;
    } else {
      isSummaryLoading.value = false;
    }
  }

  Future getSoilSampleDetails(sampleId) async {
    var soildetail = await FarmServices().getsoilSampleDetail(sampleId);
    if (soildetail != null) {
      soilDetailResponse = soildetail;
      return soilDetailResponse;
    }
  }
}
