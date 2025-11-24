import 'dart:developer';
import 'dart:io';

// import 'package:get/get.dart';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import 'package:meerolink/Farmer/Controller/farmer_controller.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/network_service/network_client.dart';

import '../../Dashboard/controller/dashboardcontroller.dart';
import '../../utils/constants.dart';
import '../Farm/Farm Assets/Model/farmassets_model.dart';
import '../Model/farmlistmodel.dart';
import '../Model/soilsamplesummaryModel.dart';

class FarmServices {
  final DashboardController _controller = Get.find<DashboardController>();

  Future<FarmListResponse> getFarmList() async {
    try {
      final response = await NetworkClient().get(
          id: _controller.farmerId.toString(),
          url: "/getFarmBlockList",
          isCompanyId: false,
          params: {});
      if (response.statusCode == 200) {
        if (response.data['status'] == "success") {
          final farmListModel = FarmListModel.fromJson(response.data);
          return FarmListResponse(
            isSuccess: true,
            message: "Data fetched successfully".tr,
            data: farmListModel,
          );
        } else {
          log(response.data['msg'].toString(), name: "Status");
          DialogUtils.getwarningsnack(response.data['msg'].toString());
          return FarmListResponse(
            isSuccess: false,
            message: response.data['msg'].toString(),
          );
        }
      } else {
        throw Exception("Something went wrong!!!".tr);
      }
    } on SocketException {
      throw ("No Internet Connection".tr);
    } catch (e) {
      rethrow;
    }
  }

  Future getsoilSampleList({fromDate, toDate}) async {
    var response = await NetworkClient().get(
        url: "/getSoilSampleListForFarmer",
        params: {"farmerId": Get.find<DashboardController>().farmerId},
        isCompanyId: false);
    if (response.statusCode == 200) {
      return SoilSampleSummaryForFarmerModel.fromJson(response.data);
    }
  }

  Future getsoilSampleDetail(sampleId) async {
    var response = await NetworkClient().get(
        id: sampleId.toString(),
        url: "/soilsampledetailById",
        params: {},
        isCompanyId: false);
    if (response.statusCode == 200) {
      logger.d(response.data);
      return response.data;
    }
  }

  Future getFarmAssetList() async {
    var response = await NetworkClient()
        .get(url: "/getFarmAssetList", params: {}, isCompanyId: false);
    if (response.statusCode == 200) {
      return FarmAssetsModel.fromJson(response.data);
    }
  }

  Future getFarmerFarmAssets() async {
    var response = await NetworkClient().get(
        url: "/getFarmerFarmAssets",
        params: {"farmerId": Get.find<DashboardController>().farmerId},
        isCompanyId: false);
    if (response.statusCode == 200) {
      return response.data;
    }
  }

  Future getListForAdditionalInfo() async {
    var response = await NetworkClient()
        .get(url: "/getListForAdditionalInfo", params: {}, isCompanyId: false);
    if (response.statusCode == 200) {
      return response.data;
    }
  }

  Future getFarmerAdditionalInfo(farmerId) async {
    final controller = Get.find<DashboardController>();

    var response = await NetworkClient().get(
        url: "/getFarmerAdditionalInfo",
        params: {
          "farmerId": farmerId ?? controller.farmerId,
        },
        isCompanyId: false);
    if (response.statusCode == 200) {
      return response.data;
    }
  }

  Future deleteFarmerFarmAsset(assetsId) async {
    var response = await NetworkClient().post(
        url: "/deleteFarmerFarmAsset",
        params: {"ffaId": assetsId},
        isCompanyId: false);
    if (response.statusCode == 200) {
      if (response.data["status"] == "success") {
        DialogUtils.getsuccesssnack(response.data['msg']);
      } else {
        DialogUtils.getwarningsnack(response.data['msg']);
      }
      return response.data;
    }
  }

  Future storeFarmerAdditionalInfo(
      {additionalBuss,
      giNo,
      typeofAggId,
      salesOfp,
      isproduceExp,
      srcOfP,
      pCost,
      ref1,
      ref2}) async {
    final controller = Get.find<DashboardController>();
    var response = await NetworkClient().post(
        url: "/storeFarmerAdditionalInfo",
        params: {
          "farmerId": controller.farmerId,
          "additionalBusiness": additionalBuss,
          "giNo": giNo,
          "typeOfAgricultureId": typeofAggId,
          "salesOfProduce": salesOfp,
          "isProduceExported": isproduceExp,
          "sourceOfProcurement": srcOfP,
          "procurementCost": pCost,
          "reference1": ref1,
          "reference2": ref2,
          "createBy": controller.userId,
          "createIP": controller.deviceimei
        },
        isCompanyId: false);
    if (response.statusCode == 200) {
      if (response.data["status"] == "success") {
        Get.back();
        DialogUtils.getsuccesssnack(response.data['msg']);
      } else {
        DialogUtils.getwarningsnack(response.data['msg']);
      }
      return response.data;
    }
  }

  Future storeFarmerFarmAsset(assetsId, qty) async {
    var controller = Get.find<DashboardController>();
    var response = await NetworkClient().post(
        url: "/storeFarmerFarmAsset",
        params: {
          "faId": assetsId,
          "farmerId": controller.farmerId,
          "quantity": qty,
          "createBy": controller.userId,
          "userId": controller.userId,
          "createIP": controller.deviceimei
        },
        isCompanyId: false);
    if (response.statusCode == 200) {
      if (response.data["status"] == "success") {
        DialogUtils.getsuccesssnack(response.data['msg']);
      } else {
        DialogUtils.getwarningsnack(response.data['msg']);
      }
      return response.data;
    }
  }

  Future downloadSoilTestReport(sampleId) async {
    var response = await NetworkClient().get(
        url: "/downloadSoilTestReport",
        params: {"id": sampleId},
        isCompanyId: false);
    if (response.statusCode == 200) {
      return response.data;
    }
  }

  uploadFarmBlockVideo(
      var farmblockId, farmBlockVideoFile, fileName, option, url) async {
    final filename = "${DateTime.now().millisecondsSinceEpoch}$fileName";
    var farmerController = Get.find<FarmerController>();
    try {
      Dio dio = Dio();
      if (option == "VideoUpload") {
        Map<String, dynamic> headers = {
          'x-api-key': 'vvpN3hWjOK5XcW1LEsf355qMx4e2A2LV4ySxr0EQ',
          'Content-Type': 'video/mp4'
        };

        Options options = Options(
          headers: headers,
        );

        List<int> fileBytes = await farmBlockVideoFile.readAsBytes();
        var url1 = "${MLconst.farmblockVideo_S3_URL}/$farmblockId/$filename";

        debugPrint('url is $url1');
        final response = await dio
            .put(url1, data: fileBytes, options: options)
            .then((value) {
          farmerController.isButtonLoading.value = false;
          debugPrint('s3 bucket file update message ${value.statusMessage}');
          debugPrint('s3 bucket file update statuscode ${value.statusCode}');
          if (value.statusCode == 200) {
            debugPrint('success uploading');
            upLoadVideo(
                farmblockId: farmblockId,
                option: option,
                filename: filename,
                url: url);
          } else {
            debugPrint(
                'error uploading to s3 bucket and it is ${value.statusMessage}');
          }
        }).catchError((e) {
          // logger.d(e);
          farmerController.isButtonLoading.value = false;
          Fluttertoast.showToast(msg: 'Error uploading file');
          logger.d('Error in s3 bucket is $e');
        });
      } else {
        upLoadVideo(
            farmblockId: farmblockId,
            option: option,
            filename: filename,
            url: url);
      }
    } catch (e) {
      DialogUtils.displayToast('Error $e');
      logger.d(e);
    }
  }

  upLoadVideo(
      {required var farmblockId,
      required var option,
      required var filename,
      required url}) async {
    try {
      var respo = await NetworkClient().post(
        url: "/videoUpload",
        isCompanyId: false,
        params: {
          "farmBlockId": farmblockId,
          "fileName": option == "VideoUpload" ? filename : "",
          "createBy": _controller.userId,
          "userId": _controller.userId,
          "createIP": _controller.deviceimei,
          "option": option,
          "url": option == "VideoLink" ? url : ""
        },
      );
      logger.d(respo.data);
      if (respo.statusCode == 200) {
        var controller = Get.find<FarmerController>();
        controller.fileController.clear();
        controller.linkController.clear();
        controller.switchValue.value = false;
        controller.file = null;

        controller.farmBlockisLoading.value = true;
        controller.getFarmBlockDetails(farmblockId);

        DialogUtils.getsuccesssnack(respo.data['msg']);

        if (option == "VideoUpload") {
          Get.close(1);
        } else {
          Get.close(2);
        }
      } else {
        Fluttertoast.showToast(msg: respo.data['msg']);
      }
    } catch (error) {
      log('Error in upLoadVideo function for videoUpload api');
    }
  }
}
