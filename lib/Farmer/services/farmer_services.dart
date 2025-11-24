// ignore_for_file: strict_top_level_inference

import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/Material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:meerolink/FPO/Models/fpoProductionFilterModel.dart';
import 'package:meerolink/FPO/Models/fpoProductionItem.dart';
import 'package:meerolink/FPO/Models/fpoStorageData.dart';
import 'package:meerolink/Farmer/Model/addressModels.dart';
import 'package:meerolink/Farmer/Model/crop_variety_model.dart';
import 'package:meerolink/Farmer/Model/farmblockdetailModel.dart';
import 'package:meerolink/Farmer/Model/farmerIndexModel.dart';
import 'package:meerolink/Farmer/Model/farmerProductionList.dart';
import 'package:meerolink/Farmer/Model/plantation_crop_model.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/network_service/network_client.dart';

import '../../Dashboard/controller/dashboardcontroller.dart';
import '../../new_advisory/model/last_advisory_model.dart';
import '../Model/create_Farm_Block_data.dart';
import '../Model/crop_stage_disease_pest_model.dart';
import '../Model/education_and_farmertype_model.dart';
import '../Model/farmer_detail_model.dart';

class FarmerServices {
  final DashboardController _controller = Get.find<DashboardController>();
  geteducationandfarmertype() async {
    final response = await NetworkClient()
        .get(url: "/getFarmerCreateData", isCompanyId: false, params: {});
    if (response.statusCode == 200) {
      // log(response.body['status'].toString(), name: "Resp");
      return EducationAndFarmerTypeModel.fromJson(response.data);
    }
  }

  Future<LastAdvisoryDataModel?> getLastAdvisoryData(int farmBlockId,
      {var msiMasterId, var indicatorType}) async {
    final response = await NetworkClient().get(
      url: "/getLastAdvisoryData",
      params: {
        'farmBlockId': farmBlockId,
        'msiMasterId': msiMasterId,
        'indicatorType': indicatorType
      }, // Pass dynamic farmBlockId
      isCompanyId: false,
    );

    if (response.statusCode == 200) {
      return LastAdvisoryDataModel.fromJson(response.data);
    } else {
      return null; // Handle API failure
    }
  }

  getDiseasePestForCropStage(
      var cropid, var cropStageId, var farmBlockId) async {
    final response = await NetworkClient().get(
        // id: cropid.toString(),
        url: "/getDiseasePestForCropStage",
        params: {
          'farmerId': Get.find<DashboardController>().farmerId,
          'farmBlockId': farmBlockId,
          'cropId': cropid,
          'cropStageId': cropStageId,
        },
        isCompanyId: false);
    if (response.statusCode == 200) {
      return CropStageDiseasePestModel.fromJson(response.data);
    }
  }

  Future getFarmerReportsList() async {
    final response = await NetworkClient().get(
        url: "/getFarmerReportsList",
        params: {
          "farmerId": _controller.farmerId.toString(),
        },
        isCompanyId: false);
    logger.d(response.data);
    if (response.statusCode == 200) {
      // log(response.data['status'].toString(), name: "Resp");
      return response.data["reports"];
    }
  }

  Future deleteFarmerReports(documentId) async {
    final response = await NetworkClient().post(
        url: "/deleteFarmerReports",
        params: ({"documentId": documentId}),
        isCompanyId: false);
    logger.d(response.data);
    if (response.statusCode == 200) {
      if (response.data['status'] == "success") {
        log(response.data['msg'].toString(), name: "Status");

        DialogUtils.getsuccesssnack(
          response.data['msg'].toString(),
        );
      } else if (response.data['status'] == "error") {
        log(response.data['msg'].toString(), name: "Status");
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      }
    } else {
      log(response.statusCode.toString());
    }
  }

  Future uploadFarmerReports(fileExt, base64file, filetitle) async {
    final response = await NetworkClient().post(
        url: "/uploadFarmerReports",
        params: ({
          "farmerId": _controller.farmerId.toString(),
          "fileExtension": fileExt.toString(),
          "createBy": _controller.userId.toString(),
          "createIP": _controller.deviceimei.toString(),
          "fileTitle": filetitle.toString(),
          "fileName": base64file
        }),
        isCompanyId: false
        // data: {"fileName": base64file},
        );
    logger.d(response.data);
    if (response.statusCode == 200) {
      if (response.data['status'] == "success") {
        log(response.data['msg'].toString(), name: "Status");
        Get.back();

        DialogUtils.getsuccesssnack(
          response.data['msg'].toString(),
        );
      } else if (response.data['status'] == "error") {
        log(response.data['msg'].toString(), name: "Status");
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      }
    } else {
      log(response.statusCode.toString());
    }
  }

  getcountry() async {
    final response = await NetworkClient()
        .get(url: "/getCountry", params: {}, isCompanyId: false);
    if (response.statusCode == 200) {
      // log(response.body['status'].toString(), name: "Resp");
      return CountryModel.fromJson(response.data);
    }
  }

  getstate(var countryId) async {
    // log(Get.locale!.languageCode, name: "Lang");
    final response = await NetworkClient().get(
        id: countryId.toString(),
        url: "/getState",
        params: {
          "lang": Get.locale?.languageCode ?? "en",
        },
        isCompanyId: false);
    logger.d(response.data);
    if (response.statusCode == 200) {
      // log(response.data.toString(), name: "Resp of state");
      return StateModel.fromJson(response.data);
    }
  }

  getcityAndPincode(var stateId) async {
    final response = await NetworkClient().get(
        id: stateId.toString(),
        url: "/getCityPinCode",
        params: ({
          "lang": Get.locale?.languageCode ?? "en",
        }),
        isCompanyId: false);
    if (response.statusCode == 200) {
      logger.d(response.data);
      return CityPincodeModel.fromJson(response.data);
    }
  }

  getFarmendex(var pageNo, searchstr) async {
    final response = await NetworkClient().get(
        url: "/viewFarmerList",
        params: ({
          "search": searchstr,
          "page": pageNo,
        }),
        isCompanyId: false);
    // log(response.toString(), name: "farmer");
    if (response.statusCode == 200) {
      if (response.data['status'] == "success") {
        return FarmerIndexModel.fromJson(response.data);
      } else {
        log(response.data['msg'].toString(), name: "Status");
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      }
    }
  }

  //

  //

  // get Farmer Detail
  getFarmerDetail(var farmerId) async {
    try {
      final response = await NetworkClient().get(
          id: farmerId.toString(),
          url: "/getFarmerDetails",
          params: {},
          isCompanyId: false);
      if (response.statusCode == 200) {
        log(response.data.toString(), name: "FarmerDetails");
        if (response.data['status'] == "success") {
          return FarmerDetailModel.fromJson(response.data);
        } else {
          log(response.data['msg'].toString(), name: "Status");
          Fluttertoast.showToast(
            msg: response.data['msg'].toString(),
          );
        }
      }
    } on Exception catch (e) {
      log(e.toString());
    }
  }

  //

  ///
  ///
  ///
  ///
  ///add farm block apis
  ///
  ///
  Future getFarmBlockCreatedata() async {
    final response = await NetworkClient()
        .get(url: "/getFarmBlockCreateData", params: {}, isCompanyId: false);
    logger.d(response.data);
    if (response.statusCode == 200) {
      // log(response.data['status'].toString(), name: "Resp");
      return CreateFarmBlockDataModel.fromJson(response.data);
    }
  }

  //
  ///
  ///
  ///
  ///
  ///
  ///
  ///
  ///
  ///
  ///
  Future addFarmblock(
      farmBlockName,
      cityid,
      acerage,
      street1,
      street2,
      stateid,
      pincodeid,
      areaaspergps,
      soiltype,
      areaUnderIrrigation,
      sevenByTwelveNo,
      // irrigationid,
      // drippingspace,
      sourceWaterId,
      farmcoords,
      remarks) async {
    var qry = ({
      "farmBlockName": farmBlockName,
      "farmerId": _controller.farmerId,
      "cityId": cityid,
      "acerage": acerage,
      "street1": street1,
      "street2": street2,
      "stateId": stateid,
      "pincodeId": pincodeid,
      "areaAsPerGPS": areaaspergps,
      "soilClassificationId": soiltype,
      "areaUnderIrrigation": areaUnderIrrigation,
      "sevenByTwelveNo": sevenByTwelveNo,
      "sourceWaterId": sourceWaterId,
      "createBy": _controller.userId,
      "createIP": 1,
      "userId": _controller.userId,
      "remarks": remarks,
      "fbCoordinates": jsonEncode(farmcoords),
    });
    try {
      final response = await NetworkClient().post(
        url: "/storeFarmBlock",
        params: qry,
        isCompanyId: false,
      );

      // log(response.requestOptions.uri.toString(), name: "URL");
      logger.d(response);

      if (response.statusCode == 200) {
        if (response.data['status'] == "success") {
          Get.back();
          log(response.data['msg'].toString(), name: "Status");
          DialogUtils.getsuccesssnack(
            response.data['msg'].toString(),
          );
        } else {
          DialogUtils.getwarningsnack(
            response.data['msg'].toString(),
          );
        }
      }
    } catch (e) {
      log(e.toString());
      logger.d(e);
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  Future updateFarmBlock(
      farmBlockName,
      farmblockId,
      cityid,
      acerage,
      street1,
      street2,
      stateid,
      pincodeid,
      areaaspergps,
      soiltype,
      farmcoords,
      sourceWaterId,
      areaUnderIrrigation,
      sevenByTwelveNo,
      remark) async {
    var qry = ({
      "farmBlockName": farmBlockName,
      "cityId": cityid,
      "acerage": acerage,
      "street1": street1,
      "street2": street2,
      "stateId": stateid,
      "pincodeId": pincodeid,
      "areaAsPerGPS": areaaspergps,
      "soilClassificationId": soiltype,
      "sourceWaterId": sourceWaterId,
      "areaUnderIrrigation": areaUnderIrrigation,
      "sevenByTwelveNo": sevenByTwelveNo,
      "updateBy": _controller.userId,
      "updateIP": 1,
      "userId": _controller.userId,
      "remarks": remark,
      "fbCoordinates": jsonEncode(farmcoords),
    });
    try {
      var response = await NetworkClient().post(
          id: farmblockId.toString(),
          url: "/updateFarmBlock",
          params: qry,
          isCompanyId: false);
      if (response.statusCode == 200) {
        if (response.data['status'] == "success") {
          Get.back();
          log(response.data['msg'].toString(), name: "Status");
          Fluttertoast.showToast(
            msg: response.data['msg'].toString(),
          );
        } else if (response.data['status'] == "error") {
          Fluttertoast.showToast(
            msg: response.data['msg'].toString(),
          );
        }
      }
    } catch (e) {
      log(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  ///***************UPDATE CO-ORDINATES******************///
  Future updateFarmCoordinates(
      farmBlockName,
      farmblockId,
      cityid,
      acerage,
      street1,
      street2,
      stateid,
      pincodeid,
      areaaspergps,
      soiltype,
      farmcoords,
      sourceWaterId,
      areaUnderIrrigation,
      sevenByTwelveNo,
      remark) async {
    var qry = ({
      "farmBlockName": farmBlockName,
      "cityId": cityid,
      "acerage": acerage,
      "street1": street1,
      "street2": street2,
      "stateId": stateid,
      "pincodeId": pincodeid,
      "areaAsPerGPS": areaaspergps,
      "soilClassificationId": soiltype,
      "sourceWaterId": sourceWaterId,
      "areaUnderIrrigation": areaUnderIrrigation,
      "sevenByTwelveNo": sevenByTwelveNo,
      "updateBy": _controller.userId,
      "updateIP": 1,
      "userId": _controller.userId,
      "remarks": remark,
      "fbCoordinates": jsonEncode(farmcoords),
    });
    try {
      var response = await NetworkClient().post(
          id: farmblockId.toString(),
          url: "/updateFarmBlock",
          params: qry,
          isCompanyId: false);
      log(response.toString(), name: "Resp add farm block");

      log(response.data.toString(), name: "Status");

      if (response.statusCode == 200) {
        if (response.data['status'] == "success") {
          Get.back();
          log(response.data['msg'].toString(), name: "Status");
          Fluttertoast.showToast(
            msg: response.data['msg'].toString(),
          );
        }
      }
    } catch (e) {
      log(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  // Farm Block Detail APi

  getFarmBlockDetail(var farmblockId) async {
    final response = await NetworkClient().get(
        id: farmblockId.toString(),
        url: "/getFarmBlockDetails",
        params: {},
        isCompanyId: false);
    logger.d(response.data);
    if (response.statusCode == 200) {
      log(response.data.toString(), name: "Farmblockdetail");
      return FarmBlockDetailModel.fromJson(response.data);
    } else {
      throw Exception('Failed to load farm block detail');
    }
  }

  getCrops() async {
    final response = await NetworkClient()
        .get(url: "/getPlantationCreateData", params: {}, isCompanyId: false);
    if (response.statusCode == 200) {
      // log(response.body['status'].toString(), name: "Resp");
      return PlantationCropModel.fromJson(response.data);
    }
  }

  getCropsForFarmer() async {
    final response = await NetworkClient().post(
        url: "/getCropForFarmer",
        params: {'farmerId': Get.find<DashboardController>().farmerId},
        isCompanyId: false);
    if (response.statusCode == 200) {
      // log(response.body['status'].toString(), name: "Resp");
      return PlantationCropModel.fromJson(response.data);
    }
  }

  getcropsvariety(var cropid) async {
    final response = await NetworkClient().get(
        id: cropid.toString(),
        url: "/getCropVarietyForCrop",
        params: {
          'farmerId': Get.find<DashboardController>().farmerId,
        },
        isCompanyId: false);
    if (response.statusCode == 200) {
      logger.d(response.data);
      return CropVarietyModel.fromJson(response.data);
    }
  }

  addplantation(var farmBlockId, cropVarietyId, noOfPlants, plantationArea,
      plantationDate, cropId) async {
    var queryParams = ({
      "farmBlockId": farmBlockId,
      "cropVarietyId": cropVarietyId,
      "noOfPlants": noOfPlants,
      "plantationArea": plantationArea,
      "createIP": 1,
      "createBy": _controller.userId,
      "plantationDate": plantationDate,
      "cropId": cropId
    });
    try {
      // log(queryParams.toString(), name: "query");
      final response = await NetworkClient().post(
          url: "/storePlantation", params: queryParams, isCompanyId: false);
      if (response.statusCode == 200) {
        if (response.data['status'] == "success") {
          Get.back();
          log(response.data['msg'].toString(), name: "Status");
          Fluttertoast.showToast(
            msg: response.data['msg'].toString(),
          );
        } else {
          Fluttertoast.showToast(
            msg: response.data['msg'].toString(),
          );
        }
      }
    } catch (e) {
      log(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  //Update Plantation
  updatePlantation(var farmBlockId, cropVarietyId, noOfPlants, plantationArea,
      plantationDate, cropId) async {
    var queryParams = ({
      "farmBlockId": farmBlockId,
      "cropVarietyId": cropVarietyId,
      "noOfPlants": noOfPlants,
      "plantationArea": plantationArea,
      "createIP": 1,
      "createBy": _controller.userId,
      "plantationDate": plantationDate,
      "cropId": cropId
    });
    try {
      final response = await NetworkClient().post(
          url: "/storePlantation", params: queryParams, isCompanyId: false);
      if (response.statusCode == 200) {
        if (response.data['status'] == "success") {
          Get.back();
          log(response.data['msg'].toString(), name: "Status");
          Fluttertoast.showToast(
            msg: response.data['msg'].toString(),
          );
        } else {
          Fluttertoast.showToast(
            msg: response.data['msg'].toString(),
          );
        }
      }
    } catch (e) {
      log(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  // Close Plantation
  closePlantationCrop(cropId) async {
    var queryParams = ({
      "userId": _controller.userId,
      "createIP": 1,
      "createBy": _controller.userId,
    });
    try {
      // log(queryParams.toString(), name: "query");
      final response = await NetworkClient().post(
          url: "/updatePlantation/$cropId",
          params: queryParams,
          isCompanyId: false);
      if (response.statusCode == 200) {
        if (response.data['status'] == "success") {
          Get.back();
          log(response.data['msg'].toString(), name: "Status");
          Fluttertoast.showToast(
            msg: response.data['msg'].toString(),
          );
        } else {
          Fluttertoast.showToast(
            msg: response.data['msg'].toString(),
          );
        }
      }
    } catch (e) {
      log(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  uploadFarmerBranding(base64string, ext) async {
    var controller = Get.find<DashboardController>();
    var response = await NetworkClient().post(
        url: "${MLconst.apiUrl}/uploadFarmerBranding",
        params: {
          'fileName': base64string,
          'farmerId': controller.farmerId,
          'fileExtension': ext,
          'createBy': controller.userId,
          'createIP': controller.deviceimei,
        },
        isCompanyId: false);
    logger.d(response.data);
    if (response.statusCode == 200) {
      if (response.data['status'] == "success") {
        Get.back();
        log(response.data['msg']);
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
        // DialogUtils.getsuccesssnack(response.data['msg'].toString());
      } else {
        log(response.data['msg'].toString());
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      }
    }
  }

  //FarmerProduction

  Future apiFarmerProductionFilterData() async {
    var apiToken = _controller.api_token.toString();

    var userid = _controller.userId.toString();
    var farmerId = _controller.farmerId.toString();

    print('token is $apiToken');
    print('farmerId is $farmerId');
    print('userId is $userid');
    //26;
    // companyId ??

    try {
      //  log('$companyid&=$userid api $apiToken');

      var response = await NetworkClient().get(
          url: "/getFilters",
          params: {"farmerId": farmerId},
          isCompanyId: false);
      // logger.d(response.data);
      if (response.data['status'] == "success") {
        // isLoading.value = false;
        print(response.data.runtimeType);
        var data = jsonEncode(response.data);
        FpoProductionFiltersModel fpoProductionFiltersModel =
            fpoProductionFiltersModelFromJson(data.toString());
        return fpoProductionFiltersModel;
      } else {
        debugPrint('error is ${response.data['msg'].toString()}');
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      }
    } catch (error) {
      debugPrint(error.toString());
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }
    }
  }

  Future apiFarmerProductionData(
      {required int productionYear,
      required String season,
      required int cropId}) async {
    var apiToken = _controller.api_token.toString();

    var userid = _controller.userId.toString();
    var farmerId = _controller.farmerId.toString();

    print('token is $apiToken');
    print('farmerId is $farmerId');
    print('userId is $userid');
    print('season  is $season');
    // print(object)
    //26;
    // companyId ??

    try {
      //  log('$companyid&=$userid api $apiToken');

      var response = await NetworkClient().get(
          url: "/getFarmerProductionList",
          params: {
            "seasonId": season,
            "productionYear": productionYear,
            "farmerId": farmerId,
            "cropId": cropId,
          },
          isCompanyId: false);

      print('response is $response');
      print('response data is ${response.data}');
      // logger.d(response.data);
      if (response.data['status'] == "success") {
        // isLoading.value = false;
        print('response.data.runtimeType');
        var data = jsonEncode(response.data);
        FarmerProductionData farmerProductionData;
        farmerProductionData = farmerProductionDataFromJson(data.toString());
        print('errrr');
        return farmerProductionData;
      } else {
        //   isLoading.value = false;
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      }
    } catch (error) {
      debugPrint('error is ${error.toString()}');
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }
    }
  }

  Future apiFarmerStorageData() async {
    try {
      var response = await NetworkClient()
          .get(url: "/getCropSeasonYearList", params: {}, isCompanyId: false);
      logger.d(response.data);
      if (response.data['status'] == "success") {
        // isLoading.value = false;
        var data = jsonEncode(response.data);
        FpoStorageData fpoStorageData;
        fpoStorageData = fpoStorageDataFromJson(data.toString());

        return fpoStorageData;
      } else {
        //   isLoading.value = false;
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
        return null;
      }
    } catch (error) {
      debugPrint(error.toString());
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }
      return null;
    }
  }

  Future apiStoreProductionData(
      {required int cropId,
      required int cropVarietyId,
      required String season,
      required int productionYear,
      double? rate,
      required double quantity}) async {
    var farmerId = _controller.farmerId.toString();
    debugPrint('Sending');

    try {
      var response = await NetworkClient().post(
          url: "/storeFarmerProduction",
          params: {
            "farmerId": farmerId,
            "cropId": cropId,
            "cropVarietyId": cropVarietyId,
            "seasonId": season,
            "productionYear": productionYear,
            "quantity": quantity,
            "rate": rate
          },
          isCompanyId: false);
      // logger.d(response.data);

      print(response.toString());
      if (response.data['status'] == "success") {
        return true;
      } else {
        //   isLoading.value = false;
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
        return false;
      }
    } catch (error) {
      debugPrint(error.toString());
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }
      return null;
    }
  }

  Future apiFarmerProductionItemDetails({required int id}) async {
    try {
      var response = await NetworkClient().get(
          id: id.toString(),
          url: "/getProductiondetailById",
          params: {},
          isCompanyId: false);
      // logger.d(response.data);
      if (response.data['status'] == "success") {
        var data = jsonEncode(response.data);
        print(data);
        FpoProductionItemData fpoProductionItemData;
        fpoProductionItemData = fpoProductionItemDataFromJson(data.toString());
        var details = fpoProductionItemData.dedails;
        return details;
      } else {
        //   isLoading.value = false;
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
        return null;
      }
    } catch (error) {
      debugPrint(error.toString());
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }

      return null;
    }
  }
}
