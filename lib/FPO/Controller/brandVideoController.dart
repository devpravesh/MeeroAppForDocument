import 'dart:io';

import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/FPO/Models/brandVideoDetails.dart';
import 'package:meerolink/FPO/Models/cropVideoList.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/api_params.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

class BrandVideoController extends NetworkClient {
  var dashBoardController = Get.find<DashboardController>();

  late CropWiseBrandVideoListResponse cropWiseBrandVideoListResponse;
  BrandVideoDetailsResponse? brandVideoDetailsResponse;

  var isLoading = false.obs;
  var isError = false.obs;
  var isCropDetailsLoadingError = false.obs;
  var isCropDetailsLoading = false.obs;
  var cropId = 0;

  var imageFilePath = '';
  File? imageFile;
  var imageExtension = 'jpg';
  var cropBrandVideoList = List<dynamic>.empty(growable: true).obs;

  TextEditingController linkController = TextEditingController();
  TextEditingController videoFileController = TextEditingController();

  late PlatformFile videoFileData;
  var videoFilePath = '';
  File? videoFile;
  var switchValue = false.obs;

  var isButtonLoading = false.obs;

  initVariables() {
    imageFilePath = '';
    imageFile = null;
    videoFilePath = '';
    videoFile = null;
    linkController.clear();
    videoFileController.clear();
    switchValue.value = false;
    isButtonLoading.value = false;
    cropId = 0;
  }

  Future getCropBrandVideoList() async {
    Map<String, dynamic> data = {};
    data[ApiParams.companyId] = dashBoardController.companyId.toString();

    await get(
            url: ApiEndPoints.getCropWiseBrandVideoList,
            params: data,
            isCompanyId: false)
        .then((value) {
      cropWiseBrandVideoListResponse =
          cropWiseBrandVideoListResponseFromJson(value.toString());
      if (cropWiseBrandVideoListResponse.status == "success") {
        cropBrandVideoList.clear();
        cropBrandVideoList.addAll(
            cropWiseBrandVideoListResponse.cropBrandVideoList as Iterable);
        isError.value = false;
        isLoading.value = false;
      } else {
        Fluttertoast.showToast(
            msg: cropWiseBrandVideoListResponse.status ?? 'Error');

        isError.value = false;
        isLoading.value = false;
      }
    }).catchError((error) {
      isError.value = true;
      isLoading.value = false;
      debugPrint('Error in getCropBrandVideoList is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: "No Internet Connection".tr);
      }
    });
  }

  getCropVideoDetails() async {
    Map<String, dynamic> data = {};
    data[ApiParams.companyId] = dashBoardController.companyId.toString();
    data[ApiParams.cropId] = cropId;
    debugPrint('Data is ${data.toString()}');
    await get(
            url: ApiEndPoints.getCropWiseBrandVideoDetails,
            params: data,
            isCompanyId: false)
        .then((value) {
      brandVideoDetailsResponse =
          brandVideoDetailsResponseFromJson(value.toString());
      if (brandVideoDetailsResponse != null) {
        if (brandVideoDetailsResponse!.status == "success") {
          isCropDetailsLoading.value = false;
          isCropDetailsLoadingError.value = false;
        } else {
          isCropDetailsLoading.value = false;
          isCropDetailsLoadingError.value = true;
          Fluttertoast.showToast(
              msg: brandVideoDetailsResponse!.status ?? 'Error');

          isCropDetailsLoadingError.value = false;
          isCropDetailsLoading.value = false;
        }
      }
    }).catchError((error) {
      isCropDetailsLoadingError.value = true;
      isCropDetailsLoading.value = false;
      debugPrint('Error in getCropWiseBrandVideoDetails is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: "No Internet Connection".tr);
      }
    });
  }

  uploadCropLevelVideo(
      // var farmblockId, farmBlockVideoFile, fileName, option, url
      {required option}) async {
    try {
      Dio dio = Dio();

      if (option == "VideoUpload") {
        final filename =
            "${DateTime.now().millisecondsSinceEpoch}${videoFileData.name}";
        Map<String, dynamic> headers = {
          'x-api-key': 'vvpN3hWjOK5XcW1LEsf355qMx4e2A2LV4ySxr0EQ',
          'Content-Type': 'video/mp4'
        };

        Options options = Options(
          headers: headers,
        );

        List<int> fileBytes = await videoFile!.readAsBytes();

        var url1 =
            "${MLconst.cropLevelUrl}/${dashBoardController.companyId}/$cropId/$filename";

        debugPrint('url is $url1');
        final response = await dio
            .put(url1, data: fileBytes, options: options)
            .then((value) {
          isButtonLoading.value = false;
          debugPrint('s3 bucket file update message ${value.statusMessage}');
          debugPrint('s3 bucket file update statuscode ${value.statusCode}');
          if (value.statusCode == 200) {
            debugPrint('success uploading');

            // upLoadVideo(
            //     farmblockId: farmblockId,
            //     option: option,
            //     filename: filename,
            //     url: url);
            uploadVideo(fileName: filename);
          } else {
            debugPrint(
                'error uploading to s3 bucket and it is ${value.statusMessage}');
          }
        }).catchError((e) {
          isButtonLoading.value = false;
          Fluttertoast.showToast(msg: 'Error uploading file');
          logger.d('Error in s3 bucket is $e');
        });
      } else {
        // upLoadVideo(
        //   farmblockId: farmblockId,
        //   option: option,
        //   filename: '',
        // );
        uploadVideo(fileName: '');
      }
    } catch (e) {
      DialogUtils.displayToast('Error $e');
      logger.d(e);
    }
  }

  uploadVideo({required var fileName}) async {
    Map<String, dynamic> data = {};
    data[ApiParams.companyId] = dashBoardController.companyId.toString();
    data[ApiParams.cropId] = cropId;
    data[ApiParams.fileExtension] = switchValue.value == false ? 'mp4' : '';
    data[ApiParams.option] =
        switchValue.value == false ? 'VideoUpload' : 'VideoLink';
    data[ApiParams.url] = switchValue.value == false ? '' : linkController.text;
    data[ApiParams.videoFileName] = switchValue.value == false ? fileName : '';
    data[ApiParams.createBy] = dashBoardController.userId;
    data[ApiParams.createIP] = dashBoardController.deviceimei;
    logger.d('uploading data is $data');
    await post(
            url: ApiEndPoints.uploadCropWiseBrandVideo,
            params: data,
            isCompanyId: false)
        .then((response) async {
      debugPrint('value is $response');
      if (response.statusCode == 200) {
        DialogUtils.getsuccesssnack(response.data['msg']);
        isButtonLoading.value = false;
        if (switchValue.value == false) {
          isLoading.value = true;
          await getCropBrandVideoList();
          initVariables();
          Get.close(1);
        } else {
          isLoading.value = true;
          await getCropBrandVideoList();
          initVariables();
          Get.close(2);
        }
      } else {
        isButtonLoading.value = false;
        Fluttertoast.showToast(msg: response.data['msg']);
      }
    }).catchError((error) {
      Fluttertoast.showToast(msg: 'Something went wrong'.tr);
      isCropDetailsLoadingError.value = true;
      isCropDetailsLoading.value = false;
      debugPrint('Error in getCropWiseBrandVideoDetails is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
    });

    // if (response.statusCode == 200) {
    //   isButtonLoading.value = false;
    //   if (switchValue.value == false) {
    //     isLoading.value = true;
    //     await getCropBrandVideoList();
    //     initVariables();
    //     Get.close(1);
    //   } else {
    //     isLoading.value = true;
    //     await getCropBrandVideoList();
    //     initVariables();
    //     Get.close(2);
    //   }
    // } else {
    //   isButtonLoading.value = false;
    // }
  }
}
