import 'dart:developer';
import 'dart:io';

import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/utils/Packages/downloader.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../lib copy/utils/Packages/pdfViewer.dart';
import '../services/farm_services.dart';

class FarmerSoilSampleController extends GetxController {
  FarmServices farmerServices = FarmServices();

  //Farmer List
  var farmerListResponse;
  var farmerBlockListResponse;
  var cropListResponse;
  var addDataResponse;
  var soilSummaryResponse;
  var soilDetailResponse;

  var farmerList = List<dynamic>.empty(growable: true).obs;
  var farmerBlockList = List<dynamic>.empty(growable: true).obs;
  var cropList = List<dynamic>.empty(growable: true).obs;
  var soilSummaryList = List<dynamic>.empty(growable: true).obs;

  var farmersLoading = true.obs;
  var cropsLoading = true.obs;
  var isAddButtonLoading = false.obs;
  var isSummaryLoading = true.obs;
  var isDetailScreenLoading = false.obs;

  TextEditingController latitudeController = TextEditingController();
  TextEditingController longitudeController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();

  // var latitude = 0.0.obs;
  // var longitude = 0.0.obs;

  String latitude = "0.0";
  String longitude = "0.0";
  //String fromDate = "", toDate = "";
  int farmerId = 0, farmBlockId = 0, cropId = 0;

  getSoilSampleSummary() async {
    soilSummaryResponse = await farmerServices.getsoilSampleList(
        fromDate: startDateController.text, toDate: endDateController.text);

    if (soilSummaryResponse != null && soilSummaryResponse != false) {
      soilSummaryList.clear();
      soilSummaryList.addAll(soilSummaryResponse.soilsample as Iterable);
      isSummaryLoading.value = false;
    } else {
      isSummaryLoading.value = false;
    }
  }

  Future getSoilSampleDetails(sampleId) async {
    var soildetail = await farmerServices.getsoilSampleDetail(sampleId);
    if (soildetail != null) {
      soilDetailResponse = soildetail;
      return soilDetailResponse;
    }
  }

  Future<void> requestPermission() async {
    const permission = Permission.storage;

    if (await permission.isGranted) {
      log(permission.isGranted.toString());
      // Permission is already granted
      return;
    }

    final result = await permission.request();
    log(result.toString());
    if (result.isGranted) {
      // Permission granted
      return;
    } else if (result.isDenied) {
      // Permission is denied
      Get.find<DashboardController>().showRequestAgainDialog();
    } else if (result.isPermanentlyDenied) {
      // Permission is permanently denied
      DialogUtils.displayToast("Need Storage Permission");
      openAppSettings();
    }
  }

  Future getDownloadURLOfSample(sampleId) async {
    var directory;
    bool fileexist = false;
    // await requestPermission();

    if (Platform.isIOS) {
      directory = await getApplicationDocumentsDirectory();
    }
    await checkFileExistOrNot("SoilSampleTest${sampleId}Report.pdf")
        .then((value) {
      if (value) {
        Get.to(() => PDFViewerPage(
            pdfAssetPath: Platform.isIOS
                ? "${directory.path}/SoilSampleTest${sampleId}Report.pdf"
                : "/storage/emulated/0/Download/SoilSampleTest${sampleId}Report.pdf"));
        fileexist = true;
      }
    });
    if (!fileexist) {
      var soildetailURL = await farmerServices.downloadSoilTestReport(sampleId);
      if (soildetailURL != null) {
        await download(
                soildetailURL["path"], "SoilSampleTest${sampleId}Report.pdf")
            .then((value) {
          Get.to(() => PDFViewerPage(
              pdfAssetPath: Platform.isIOS
                  ? "${directory.path}/SoilSampleTest${sampleId}Report.pdf"
                  : "/storage/emulated/0/Download/SoilSampleTest${sampleId}Report.pdf"));
        });
      }
    }
  }
}
