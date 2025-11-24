// ignore_for_file: prefer_typing_uninitialized_variables, strict_top_level_inference

import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:maps_toolkit/maps_toolkit.dart' as mp;
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/Farmer/Model/addressModels.dart' as ad;
// import 'package:../Farmer/Model/addressModels.dart' as State;
import 'package:meerolink/Farmer/Model/create_Farm_Block_data.dart';
import 'package:meerolink/Farmer/Model/crop_variety_model.dart';
import 'package:meerolink/Farmer/Model/plantationDetailsModel.dart';
import 'package:meerolink/Farmer/Model/plantation_crop_model.dart';
import 'package:meerolink/Farmer/services/farmer_services.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/api_params.dart';
import 'package:meerolink/utils/network_service/network_client.dart';

import '../Model/education_and_farmertype_model.dart';
import '../Model/farmblockdetailModel.dart';
import '../Model/farmerIndexModel.dart';
import '../Model/farmer_model.dart';

class FarmerController extends NetworkClient {
  TextEditingController searchStringController = TextEditingController();
  var salutation;
  TextEditingController firstname = TextEditingController();
  TextEditingController middlename = TextEditingController();
  TextEditingController lastname = TextEditingController();
  var fathersalutation;
  TextEditingController fatherfirstname = TextEditingController();
  TextEditingController fathermiddlename = TextEditingController();
  TextEditingController fatherlastname = TextEditingController();
  TextEditingController mobilenumber = TextEditingController();
  TextEditingController emailid = TextEditingController();
  TextEditingController gino = TextEditingController();
  var birthdate = TextEditingController();
  var gender = ''.obs;
  EducationLevel? edulevel;
  FarmerType? farmertype;
  TextEditingController street1 = TextEditingController();
  TextEditingController street2 = TextEditingController();
  var countryid;
  ad.CountryModel? selectedcountry;
  // var stateid;
  ad.City? selectedCity;
  ad.Pincode? selectedpincode;
  // var cityid;
  // var pincodeid;
  RxBool isDropdownLoading = false.obs;
  RxList<EducationAndFarmerTypeModel> educationlevel =
      <EducationAndFarmerTypeModel>[].obs;
  RxList<ad.CountryModel> countryResp = <ad.CountryModel>[].obs;
  RxList<ad.StateModel> stateResp = <ad.StateModel>[].obs;
  RxList<ad.CityPincodeModel> cityAndPincodeResp = <ad.CityPincodeModel>[].obs;
  ad.State? selectedstate;
  var stateId;
  var cityandPincode;
  List cityList = [].obs;
  var farmblockId;

  Future<List<FarmerModel>> getAllFarmerList({String? searchName}) async {
    try {
      final response = await NetworkClient().get(
        isCompanyId: true,
        url: "/getFarmerListForSoilTest",
        params: {
          "userId": Get.find<DashboardController>().userId,
          "search": searchStringController.text, // Dynamic search text
          "lang": "en",
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final jsonResponse = response.data;
        logger.d(jsonResponse);
        // Check if 'farmer' key exists and is a list
        if (jsonResponse['farmer'] is List) {
          List<dynamic> farmerData = jsonResponse['farmer'];
          List<FarmerModel> farmerList =
              farmerData.map((data) => FarmerModel.fromJson(data)).toList();
          return farmerList;
        } else {
          logger.e(
              "Unexpected data format: 'farmer' key is missing or not a list");
          throw Exception("Unexpected data format.");
        }
      } else {
        logger.e("Failed to load data: ${response.statusCode}");
        throw Exception('Failed to load data');
      }
    } on SocketException {
      logger.e("No Internet Connection");
      throw Exception("No Internet Connection");
    } catch (e) {
      logger.e("Error: $e");
      rethrow;
    }
  }

  geteducationandfarmertype() async {
    try {
      isDropdownLoading(true);
      var res = await FarmerServices().geteducationandfarmertype();
      if (res != null) {
        educationlevel.assign(res);
        // log(educationlevel.toString());
      }
    } finally {
      getCOUNTRY();
      isDropdownLoading(false);
    }
  }

  getCOUNTRY() async {
    try {
      // isDropdownLoading(true);
      var res = await FarmerServices().getcountry();
      if (res != null) {
        countryResp.assign(res);
        // log(educationlevel.toString());
      }
    } finally {
      // isDropdownLoading(false);
    }
  }

  getstate(var countryID) async {
    try {
      log(Get.locale!.languageCode, name: "Lang");
      // isDropdownLoading(true);
      var res = await FarmerServices().getstate(countryID);
      if (res != null) {
        stateResp.assign(res);
      }
    } finally {
      // isDropdownLoading(false);
    }
  }

  var pincodeList = [];
  getCityAndPincode(var stateId) async {
    cityAndPincodeResp.clear();
    pincodeList.clear();
    try {
      isDropdownLoading(true);
      var res = await FarmerServices().getcityAndPincode(stateId);
      logger.d(res);
      if (res != null) {
        cityAndPincodeResp.assign(res);
        if (cityAndPincodeResp.isNotEmpty) {
          cityList.assign(cityAndPincodeResp[0].city);
          pincodeList.addAll(cityAndPincodeResp[0].pincode.toSet().toList());
        }
      }
    } finally {
      isDropdownLoading(false);
    }
  }

  //

  //

  // Image to Base54 Converter

  Future<String> imageToBase64(var imagepath) async {
    File imagefile = File(imagepath); //convert Path to File
    Uint8List imagebytes = await imagefile.readAsBytes(); //convert to bytes
    String base64string = base64.encode(imagebytes);
    return base64string;
  }

  //

  //

  //

  //
  RxBool isFarmerAdding = true.obs;

// Farmer List
  RxList<FarmerIndexModel> farmerlist = <FarmerIndexModel>[].obs;
  RxBool isFarmersLoading = true.obs;
  RxBool isFarmersNextLoading = false.obs;

  RxInt currentPage = 1.obs;

  // RxList<FarmerDetailModel> farmerDetail = <FarmerDetailModel>[].obs;
  // RxBool isFarmerDetailLoading = true.obs;
  // getFarmerDetail(var farmerId) async {
  //   try {
  //     isFarmerDetailLoading(true);
  //     var resp = await FarmerServices().getFarmerDetail(farmerId);
  //     if (resp != null) {
  //       farmerDetail.assign(resp);
  //     }
  //   } finally {
  //     isFarmerDetailLoading(false);
  //   }
  // }

  final RxList<CreateFarmBlockDataModel> createFarmBlockDataResp =
      <CreateFarmBlockDataModel>[].obs;

  RxList? listOfLatLong = [].obs;
  RxList listOfLatLongformap = [].obs;
  clearlatlongvarible() {
    listOfLatLong!.clear();
    listOfLatLongformap.clear();
  }

  TextEditingController singlelatlong = TextEditingController();
  RxBool getsoilandirrigationdata = true.obs;

  Future getSoilIrrigation() async {
    getsoilandirrigationdata(true);
    try {
      var res = await FarmerServices().getFarmBlockCreatedata();
      if (res != null) {
        createFarmBlockDataResp.assign(res);
      }
    } finally {
      getsoilandirrigationdata(false);
    }
  }

  getlatlongfromMap(var lat, long) {
    log("$lat $long", name: "LatLong from Controller");
    listOfLatLongformap.add({"lat": lat, "long": long});
    listOfLatLong = listOfLatLongformap;
    log(listOfLatLong.toString());
    calculateArea();
  }

  List<AllFBCoordinates> allFBCoordinates = [];

  RxDouble calculatedArea = 0.0.obs;
  calculateArea() {
    if (listOfLatLong!.isNotEmpty) {
      List<mp.LatLng> calcArea = [];
      for (var element in listOfLatLong!) {
        calcArea.add(
          mp.LatLng(
              double.parse(element["lat"]), double.parse(element["long"])),
        );
      }
      var areaInSquareMeters = mp.SphericalUtil.computeArea(calcArea);
      calculatedArea.value = (areaInSquareMeters * 0.00025);
      log((areaInSquareMeters * 0.00025).toString(), name: "AreaInAcres");
    } else {
      log("Please add farmer latlong to calculate area", name: "AreaInPolygon");
    }
  }

  ///
  ///
  ///
  ///
  ///
  ///
  ///
  /// Farm Block Detail
  ///
  RxList<FarmBlockDetailModel> farmBlockDetailResp =
      <FarmBlockDetailModel>[].obs;
  RxBool farmBlockisLoading = true.obs;
  Future getFarmBlockDetails(farmblockID) async {
    try {
      farmBlockisLoading(true);
      var resp = await FarmerServices().getFarmBlockDetail(farmblockID);
      if (resp != null) {
        farmBlockDetailResp.assign(resp);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
    } finally {
      farmBlockisLoading(false);
    }
  }

  ///
  ///
  ///
  ///
  ///
  ///
  ///
  // Plantation

  RxList<PlantationCropModel> plantationCropList = <PlantationCropModel>[].obs;
  RxList<CropVarietyModel> cropVarietyList = <CropVarietyModel>[].obs;
  getPlantationCrops() async {
    var resp = await FarmerServices().getCrops();
    if (resp != null) {
      plantationCropList.assign(resp);
    }
  }

  getcropvariety(var cropId) async {
    var resp = await FarmerServices().getcropsvariety(cropId);
    if (resp != null) {
      cropVarietyList.assign(resp);
    } else {
      isPlantationDetailsLoading.value = false;
    }
  }

  closePlantationCrop(var cropId) async {
    var resp = await FarmerServices().closePlantationCrop(cropId);
  }

  // Video/Link Upload
  var switchValue = false.obs;
  var isButtonLoading = false.obs;
  var file;
  late PlatformFile fileData;
  TextEditingController fileController = TextEditingController();
  TextEditingController linkController = TextEditingController();

  //Update plantation details

  PlantationDetails? plantationDetails;
  /*
 
 
  "cropId": 41,
        "cropVarietyId": 47,
        "noOfPlants": 700,
        "plantationArea": "",
        "fromDate": "",
        "toDate": "",
        "cropName": "Rice",
        "cropVarietyName": "Green"
  */

  TextEditingController updateCropController = TextEditingController();
  TextEditingController updatePlantationAreaController =
      TextEditingController();
  TextEditingController updateDateController = TextEditingController();
  TextEditingController updatePlantationNumber = TextEditingController();
  String cropVariety = "";
  var cropVarietyId;
  var cropId;
  var isPlantationDetailsLoading = false.obs;
  CropVariety? cropVarietyObj;
  int index = 0;

  clearUpdateControllers() {
    updateCropController.clear();
    updatePlantationAreaController.clear();
    updateDateController.clear();
    updatePlantationNumber.clear();
    cropVariety = "";
    cropVarietyId = null;
    cropId = null;
    isPlantationDetailsLoading.value = false;
    cropVarietyObj = null;
    plantationDetails = null;
    index = 0;
  }

  getPlantationDetails(var id) async {
    clearUpdateControllers();
    isPlantationDetailsLoading.value = true;

    Map<String, dynamic> data = {};

    await get(
            url: ApiEndPoints.getPlantationDetailsById,
            params: data,
            isCompanyId: false,
            id: id.toString())
        .then((value) async {
      plantationDetails = plantationDetailsFromJson(value.toString());

      if (plantationDetails!.status == "success") {
        cropVariety = plantationDetails!.getDetailById!.cropVarietyName ?? "";

        cropVarietyId = plantationDetails!.getDetailById!.cropVarietyId;

        cropId = plantationDetails!.getDetailById!.cropId;
        updatePlantationNumber.text =
            (plantationDetails!.getDetailById!.noOfPlants ?? '').toString();
        updateDateController.text =
            (plantationDetails!.getDetailById!.fromDate ?? '').toString();
        updatePlantationAreaController.text =
            (plantationDetails!.getDetailById!.plantationArea != null) &&
                    (plantationDetails!.getDetailById!.plantationArea == "0.00")
                ? ""
                : plantationDetails!.getDetailById!.plantationArea ?? '';
        updateCropController.text =
            plantationDetails!.getDetailById!.cropName ?? '';
        cropVarietyList.clear();

        await getcropvariety(plantationDetails!.getDetailById!.cropId);

        if (cropVarietyList.isNotEmpty) {
          if (cropVarietyList[0].cropVariety!.isNotEmpty) {
            for (int i = 0; i < cropVarietyList[0].cropVariety!.length; i++) {
              // index = 0;
              debugPrint(
                  '${cropVarietyList[0].cropVariety![i].cropVarietyName}');
              if (cropVarietyList[0].cropVariety![i].cropVarietyName ==
                  cropVariety) {
                index = i;
              }
            }
          }
        }

        isPlantationDetailsLoading.value = false;
      } else {
        isPlantationDetailsLoading.value = false;
      }
    }).catchError((error) {
      debugPrint('$error');
      debugPrint("Error in get plantation by  id");
      isPlantationDetailsLoading.value = false;
      plantationDetails = null;
      //return null;
    });
  }

  var isPlantationUpdated = false.obs;

  updatePlantationDetails({
    required int id,
    required int farmblockId,
  }) async {
    isPlantationUpdated.value = true;
    Map<String, dynamic> data = {};
    data[ApiParams.id] = id;
    data[ApiParams.farmBlockId] = farmblockId;
    data[ApiParams.cropVarietyId] = cropVarietyId ?? "";
    data[ApiParams.noOfPlants] = updatePlantationNumber.text;
    data[ApiParams.plantationArea] = updatePlantationAreaController.text;
    data[ApiParams.plantationDate] = updateDateController.text;
    data[ApiParams.plantationToDate] = '';
    data[ApiParams.updateBy] =
        int.parse(Get.find<DashboardController>().userId.toString());
    data[ApiParams.updateIP] = '-';

    await post(
      url: ApiEndPoints.updatePlantationDetails,
      params: data,
      isCompanyId: false,
    ).then((value) async {
      if (value.data['status'] == "success") {
        Fluttertoast.showToast(msg: value.data['msg']);
        await getFarmBlockDetails(farmblockId);
        isPlantationUpdated.value = false;
        Get.back();
      } else {
        isPlantationUpdated.value = false;
        Fluttertoast.showToast(msg: value.data['msg']);
      }
    }).catchError((error) {
      Fluttertoast.showToast(msg: "Error is $error");
      isPlantationUpdated.value = false;
    });
  }

  Future updateFarmCoordinates({var fid, var areaaspergps, var coords}) async {
    return await post(
            url: ApiEndPoints.updateFarmBlockCoordinates,
            id: fid.toString(),
            params: {
              "updateBy": Get.find<DashboardController>().userId,
              "updateIP": Get.find<DashboardController>().deviceimei,
              "areaAsPerGPS": areaaspergps,
              "fbCoordinates": jsonEncode(coords)
            },
            isCompanyId: false)
        .then((value) async {
      if (value.data['status'] == 'success') {
        log('Added Successfull coordinates');
        Fluttertoast.showToast(msg: '${value.data['msg']}');
        Get.close(1);
        return value.data['msg'];
      } else if (value.data['status'] == 'error') {
        // isPushingOnS3Bucket.value = false;
        Fluttertoast.showToast(msg: '${value.data['msg']}');
        return value.data['msg'];
      } else {
        Fluttertoast.showToast(msg: 'Something went wrong');
        return 'Something went wrong';
      }
    });
  }
}
