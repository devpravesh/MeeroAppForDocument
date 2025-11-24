// ignore_for_file: strict_top_level_inference, prefer_typing_uninitialized_variables

import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:meerolink/FarmerSignUp/Model/aadhardetailsModel.dart';
import 'package:meerolink/FarmerSignUp/Model/fpolist.dart';
import 'package:meerolink/FarmerSignUp/Services/services.dart';
import 'package:meerolink/utils/Packages/storage.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:meerolink/Farmer/Model/addressModels.dart' as ad;
import 'package:uuid/uuid.dart';
import '../../Dashboard/controller/dashboardcontroller.dart';
import '../../utils/Widget/dialog_utils.dart';
import '../../utils/constants.dart';
import '../../utils/routes.dart';
import '../Model/education_level_model.dart';

class RegisterController extends NetworkClient {
  var uuid = const Uuid();
  final RxString adharverificationId = ''.obs;
  final RxString companyName = ''.obs;
  final RxString aadharno = ''.obs;
  final RxString mobileno = ''.obs;
  final RxString refid = ''.obs;
  final RxList<AadharDetailsModel> detailsfromAadhar =
      <AadharDetailsModel>[].obs;
  var selectedDistrict;
  var selectedPanchayat;
  var selectedVillage;
  var selectedBlock;

  ad.City? selectedCity;
  ad.Pincode? selectedpincode;
  RxList<ad.StateModel> stateResp = <ad.StateModel>[].obs;
  RxList<ad.CityPincodeModel> cityAndPincodeResp = <ad.CityPincodeModel>[].obs;
  RxList<EducationLevelModel> educationLevelResponse =
      <EducationLevelModel>[].obs;
  Datum? selectedEducationLevel;
  ad.State? selectedstate;
  List cityList = [].obs;
  final SecureStorage secureStorage = SecureStorage();
  var lang = Get.locale?.languageCode ?? 'en';

  @override
  void onInit() async {
    super.onInit();
    // lang = await secureStorage.readSecureStorage(key: MLconst.language) ?? "en";
    log(lang, name: "Updated Language");
    mobileno(signupQuery['mobile']);
    refid(signupQuery['ref']);
  }

  Future getstate() async {
    try {
      // isDropdownLoading(true);
      var res = await RegistrationServices().getstate(1);
      if (res != null) {
        stateResp.assign(res);
      }
    } finally {
      // isDropdownLoading(false);
    }
  }

  var iseducationlevelLoading = true.obs;

  Future getEducationlevelList() async {
    iseducationlevelLoading(true);
    try {
      var resp = await RegistrationServices().geteducationlevelList();
      if (resp != null) {
        educationLevelResponse.assign(resp);
      }
    } finally {
      iseducationlevelLoading(false);
    }
  }

  Future getCityAndPincode(var stateId) async {
    cityAndPincodeResp.clear();
    var res = await RegistrationServices().getcityAndPincode(stateId);
    if (res != null) {
      cityAndPincodeResp.assign(res);
      if (cityAndPincodeResp.isNotEmpty) {
        cityList.assign(cityAndPincodeResp[0].city);
      }
    }
  }

  Future<String> imageToBase64(var imagepath) async {
    File imagefile = File(imagepath); //convert Path to File
    Uint8List imagebytes = await imagefile.readAsBytes(); //convert to bytes
    String base64string = base64.encode(imagebytes);
    return base64string;
  }

  Future verifyOTP(otp, mobileno, aadharno) async {
    var resp = await RegistrationServices().verifyOTP(
        otp,
        mobileno,
        aadharno,
        signupQuery.isNotEmpty && signupQuery.containsKey("ref")
            ? signupQuery['ref']
            : "0");

    if (resp != null) {
      log(resp.toString(), name: "From VerifyOTP fn Controller");
      detailsfromAadhar.assign(resp);
      return resp.status;
    }
  }

  RxList<dynamic> districtList = <dynamic>[].obs;
  RxList<dynamic> blockList = <dynamic>[].obs;
  RxList<dynamic> panchayatList = <dynamic>[].obs;
  RxList<dynamic> villageList = <dynamic>[].obs;
  Future<void> getDistrict({required pincode}) async {
    // Clear the lists that depend on district
    selectedDistrict = null;
    selectedBlock = null;
    selectedPanchayat = null;
    selectedVillage = null;
    districtList.clear();
    blockList.clear();
    panchayatList.clear();
    villageList.clear();

    final response = await getdata(
      url: ApiEndPoints.getDistrictForPinCode,
      id: pincode.toString(),
      params: {},
      isCompanyId: false,
    );

    if (response.statusCode == 200) {
      districtList.assignAll(response.data['district']);
    }
  }

  Future<void> getBlock({required districtId}) async {
    // Clear the lists that depend on block

    selectedPanchayat = null;
    selectedVillage = null;
    panchayatList.clear();
    villageList.clear();

    final response = await getdata(
      url: ApiEndPoints.getBlockForDistrict,
      id: districtId.toString(),
      params: {},
      isCompanyId: false,
    );

    if (response.statusCode == 200) {
      blockList.assignAll(response.data['block']);
    }
  }

  Future<void> getPanchayat({required blockId}) async {
    // Clear the lists that depend on panchayat

    selectedVillage = null;
    villageList.clear();

    final response = await getdata(
      url: ApiEndPoints.getPanchayatForBlock,
      id: blockId.toString(),
      params: {},
      isCompanyId: false,
    );

    if (response.statusCode == 200) {
      panchayatList.assignAll(response.data["panchayat"]);
    }
  }

  Future<void> getVillage({required panchayatId}) async {
    final response = await getdata(
      url: ApiEndPoints.getVillageForPanchayat,
      id: panchayatId.toString(),
      params: {},
      isCompanyId: false,
    );

    if (response.statusCode == 200) {
      villageList.assignAll(response.data["village"]);
    }
  }

  Future getFPOListDropDown() async {
    final response = await get(
      isCompanyId: true,
      url: "/getFPOForCompanyUser",
      params: {},
    );
    try {
      logger.d(response.data);
      if (response.statusCode == 200) {
        // logger.d(response.body);
        final jsonResponse = response.data;
        List<dynamic> fpoData = jsonResponse['fpo'];
        List fpolist = fpoData.map((data) => Fpo.fromJson(data)).toList();
        return fpolist;
      } else {
        throw Exception('Failed to load data');
      }
    } on SocketException {
      throw ("No Internet Connection");
    } catch (e) {
      rethrow;
    }
  }

  Future createFarmerByCompanyAgronomist(
      {required farmerId,
      street1,
      street2,
      stateId,
      cityId,
      pincodeId,
      salutation,
      firstName,
      middleName,
      lastname,
      alternate,
      mobile,
      email,
      birthdate,
      gender,
      totalacerage,
      aadharno,
      fileExt,
      file,
      companyId,
      educationlevelId,
      marriagedate,
      districtId,
      blockId,
      panchayatId,
      villageId}) async {
    var body = {
      "farmerId": farmerId,
      "addressId": uuid.v4(),
      "street1": street1,
      "street2": street2,
      "stateId": stateId,
      "cityId": cityId,
      "pincodeId": pincodeId,
      "districtId": districtId ?? "",
      "blockId": blockId ?? "",
      "panchayatId": panchayatId ?? "",
      "villageId": villageId ?? "",
      "salutation": salutation,
      "firstName": firstName,
      "middleName": middleName,
      "lastName": lastname,
      "alternateMobile": alternate,
      "emailId": email,
      "birthDate": birthdate,
      "gender": gender,
      "totalAcreage": totalacerage,
      "createIP": "1",
      "mobileNo": mobile,
      "companyId": companyId,
      "aadharNo": aadharno,
      "fileExtension": fileExt,
      "educationLevelId": educationlevelId,
      "marraigeDate": marriagedate,
      "createBy": Get.find<DashboardController>().userId.toString(),
      "fileName": file,
    };
    try {
      log(body.toString(), name: "Query");
      final response = await post(
          url: "/createFarmerByCompanyAgronomist",
          params: body,
          isCompanyId: true);

      log(response.data.toString(), name: "Registration API");
      if (response.statusCode == 200) {
        if (response.data['status'] == "success") {
          log(response.data['msg'].toString(), name: "Status");
          await Future.delayed(const Duration(seconds: 1));
          Get.offNamedUntil(
            Routes.addFarmerPage,
            (route) => false,
          );

          // Get.back();
          DialogUtils.getsuccesssnack(response.data['msg'].toString());
        } else if (response.data['status'] == "error") {
          log(response.data['msg'].toString(), name: "Status");
          DialogUtils.getwarningsnack(response.data['msg'].toString());
        }
      } else {
        log(response.statusCode.toString());
      }
    } on Exception catch (e) {
      DialogUtils.getwarningsnack(e);
      log(e.toString());
    }
  }
}
