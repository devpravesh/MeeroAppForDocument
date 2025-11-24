import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:meerolink/FPO/Services/services.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Dashboard/controller/dashboardcontroller.dart';
import '../../Farmer/services/farm_services.dart';
import '../../utils/Packages/downloader.dart';
import '../../../lib copy/utils/Packages/pdfViewer.dart';
import '../../utils/Widget/dialog_utils.dart';
import '../../utils/constants.dart';
import '../../utils/network_service/api_endpoints.dart';
import '../../utils/network_service/network_client.dart';

class FpoSoilSampleController extends GetxController {
  FPOServices fpoServices = FPOServices();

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
TextEditingController searchNameController = TextEditingController();
  TextEditingController latitudeController = TextEditingController();
  TextEditingController longitudeController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();

  // TextEditingController parameterController = TextEditingController();
  TextEditingController recommendationController = TextEditingController();

  // var latitude = 0.0.obs;
  // var longitude = 0.0.obs;
var selectedParameter = ''.obs;
  String latitude = "0.0";
  String longitude = "0.0";
  //String fromDate = "", toDate = "";
  int farmerId = 0, farmBlockId = 0, cropId = 0;


  //   Future storeSoilTestReportUserRecommendation({
  //   required String soilSampleId,
  //   // required String farmerId,
  // }) async {
  //   // var link =
  //   //     "farmerId=${farmerId.toString()}&companyId=${fpoId.toString()}&userId=${Get.find<DashboardController>().userId.toString()}&lang: en";

  //   try {
  //     // isplanCreating(true);
  //     await NetworkClient().post(
  //       isCompanyId: false,
  //       url: ApiEndPoints.storeSoilTestReportUserRecommendation,
  //       params: {
  //         'companyId':Get.find<DashboardController>().role.toString()=='2'? Get.find<DashboardController>().companyId.toString():'',
  //         "soilSampleId": soilSampleId, //Get.find<DashboardController>().farmerId,
  //         "parameter": parameterController.text,
  //         'recommendation': recommendationController.text,
  //         'createIP':'-'
  //       },
  //     ).then((value) {
  //       if (value.statusCode == 200 && value.data["status"] == "success") {
  //         Fluttertoast.showToast(msg: value.data['msg']);
  //       } else {
  //         Fluttertoast.showToast(msg: value.data['msg']);
  //       }
  //     });
  //   } catch (e) {
  //     logger.d(e);
  //     Fluttertoast.showToast(msg: e.toString());
  //   } finally {
  //     // isplanCreating(false);
  //   }
  
  // }
  var isRecommendationLoading = false.obs;


  Future storeSoilTestReportUserRecommendation({
  required String soilSampleId,
}) async {
  try {
    isRecommendationLoading(true);

    final response = await NetworkClient().post(
      isCompanyId: false,
      url: ApiEndPoints.storeSoilTestReportUserRecommendation,
      params: {
        'companyId': Get.find<DashboardController>().role.toString() == '2'
            ? Get.find<DashboardController>().companyId.toString()
            : '',
        "soilSampleId": soilSampleId,
        "parameter": selectedParameter.value,
        'recommendation': recommendationController.text,
        'createIP': '-',
      },
    );

    if (response.statusCode == 200 && response.data["status"] == "success") {
      Fluttertoast.showToast(msg: response.data['msg']);
    } else {
      Fluttertoast.showToast(msg: response.data['msg']);
    }
  } catch (e) {
    logger.d(e);
    Fluttertoast.showToast(msg: e.toString());
  } finally {
    isRecommendationLoading(false);
  }
}


  getFarmerList({String? searchName}) async {
    farmerListResponse = await fpoServices.getFarmerListForSoilTest(searchName: searchName);
    if (farmerListResponse != null && farmerListResponse != false) {
      farmerList.clear();
      farmerList.addAll(farmerListResponse.farmer as Iterable);
      farmersLoading.value = false;
    } else {
      farmersLoading.value = false;
    }
  }

//   getFarmerList({String? searchName}) async {
//   // Use the searchName parameter if provided, otherwise fallback to the value from searchNameController
//   String searchQuery = searchName ?? searchNameController.text;

//   farmersLoading.value = true; // Start loading indication

//   // Call your API service with the searchQuery
//   farmerListResponse = await fpoServices.apiFarmerData(searchName: searchQuery);

//   if (farmerListResponse != null && farmerListResponse != false) {
//     farmerList.clear();
//     farmerList.addAll(farmerListResponse.farmer as Iterable);
//   }

//   farmersLoading.value = false; // Stop loading indication
// }


  getFarmBlockList({required int farmerId}) async {
    farmerBlockListResponse =
        await fpoServices.apiFarmBlockData(farmerID: farmerId);
    if (farmerBlockListResponse != null && farmerBlockListResponse != false) {
      farmerBlockList.clear();
      farmerBlockList.addAll(farmerBlockListResponse.farmBlock as Iterable);
    }
  }

  getCropList() async {
    cropListResponse = await fpoServices.apiCropList();

    if (cropListResponse != null && cropListResponse != false) {
      cropList.clear();
      cropList.addAll(cropListResponse.crops as Iterable);
      cropsLoading.value = false;
    } else {
      cropsLoading.value = false;
    }
  }

  getcurrentlatlong() async {
    PermissionStatus status = await Permission.location.request();
    if (status.isGranted) {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      latitude = position.latitude.toString();
      longitude = position.longitude.toString();
      debugPrint('lat is $latitude');
      debugPrint('long is $longitude');
      // latitudeController.text = position.latitude.toString();
      // longitudeController.text = position.longitude.toString();
    } else if (status.isDenied) {
      await Permission.location.request();
    } else if (status.isPermanentlyDenied) {
      openAppSettings();
    }
  }

  addData() async {
    addDataResponse = await fpoServices.apiAddSoilSampleData(
        farmerId: farmerId,
        farmBlockId: farmBlockId,
        date: dateController.text,
        cropId: cropId,
        latitude: latitude,
        longitude: longitude);

    if (addDataResponse != null && addDataResponse != false) {
      debugPrint('Sample No is ${addDataResponse.sampleno}');
      debugPrint('Kit sample no is ${addDataResponse.kitSampleNo}');
      isAddButtonLoading.value = false;
      Fluttertoast.showToast(msg: "Successfully added data");
      await getSoilSampleSummary();
      Get.close(1);
    } else {
      isAddButtonLoading.value = false;
    }
  }

  Future getSoilSampleSummary() async {
    soilSummaryResponse = await fpoServices.apiSoilSampleSummary(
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
    var soildetail = await FarmServices().getsoilSampleDetail(sampleId);
    if (soildetail != null) {
      soilDetailResponse = soildetail;
      return soilDetailResponse;
    }
  }

  Future<void> requestPermission() async {
    const permission = Permission.storage;

    if (await permission.isDenied) {
      final result = await permission.request();

      if (result.isGranted) {
        return;
      } else if (result.isDenied) {
        Get.find<DashboardController>().showRequestAgainDialog();
        // Permission is denied
      } else if (result.isPermanentlyDenied) {
        // Permission is permanently denied
        DialogUtils.displayToast("Need Storage Permission");
        openAppSettings();
      }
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
      var soildetailURL = await FarmServices().downloadSoilTestReport(sampleId);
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
