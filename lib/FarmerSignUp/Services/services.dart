// ignore_for_file: strict_top_level_inference

import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
import 'package:meerolink/FarmerSignUp/Model/aadhardetailsModel.dart';
import 'package:meerolink/FarmerSignUp/controller/controller.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:meerolink/utils/routes.dart';
import 'package:uuid/uuid.dart';

import '../../Farmer/Model/addressModels.dart';
import '../../utils/constants.dart';
import '../Model/education_level_model.dart';

class RegistrationServices extends NetworkClient {
  var uuid = const Uuid();
  final dio = Dio();
//  var _controller = Get.find<LoginController>();
  static var client = http.Client();
  // String queryParams = "userId=${Get.find<DashboardController>().userId}";
  Future<String> sendOTPonAadhar(var aadharno, {companyId}) async {
    var url =
        "${MLconst.apiUrl}/sendAadharRegistrationOTP?aadharNo=$aadharno&companyId=${companyId ?? Get.find<RegisterController>().refid}&lang=${Get.locale?.languageCode ?? "en"}";
    try {
      final response = await client.get(Uri.parse(url));
      log(url, name: "URL");
      logger.d(response.body);
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == 'success') {
          Get.find<RegisterController>()
              .adharverificationId(jsonResponse['msg']);
          Get.find<RegisterController>()
              .companyName(jsonResponse['companyName']);
          DialogUtils.getsuccesssnack(
              "OTP has been sent successfully to the registered mobile number."
                  .tr);
          return "success";
        } else {
          return jsonResponse['msg'].toString();
        }
      } else {
        return "Something went wrong!!!".tr;
      }
    } on SocketException {
      return "No Internet Connection".tr;
    } catch (e) {
      return "$e";
    }
  }

//storeSoilTestReportUserRecommendation
  Future verifyOTP(var otp, mobileno, aadharno, refId) async {
    log("${MLconst.apiUrl}/getAadharDetails?clientId=${Get.find<RegisterController>().adharverificationId}&otp=$otp&mobileNo=$mobileno&aadharNo=$aadharno&companyId=$refId&createIP=::1&lang=${Get.locale?.languageCode ?? "en"}",
        name: "URL");
    try {
      final response = await client.get(Uri.parse(
          "${MLconst.apiUrl}/getAadharDetails?clientId=${Get.find<RegisterController>().adharverificationId}&otp=$otp&mobileNo=$mobileno&aadharNo=$aadharno&companyId=$refId&createIP=::1&lang=${Get.locale?.languageCode ?? "en"}"));
      logger.d(response.body);
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        logger.i(jsonResponse);
        if (jsonResponse['status'] == 'success') {
          return AadharDetailsModel.fromJson(jsonResponse);
        } else {
          DialogUtils.getwarningsnack(jsonResponse['msg'].toString());
        }
      } else {
        DialogUtils.getwarningsnack(
            "Failed to load\nStatus: ${response.statusCode}");
      }
    } on SocketException {
      DialogUtils.getwarningsnack("No Internet Connection".tr);
      return "No Internet Connection".tr;
    } catch (e) {
      return "$e";
    }
  }

  getstate(var countryId) async {
    final response = await get(
      url: "/getState/$countryId?lang=${Get.locale?.languageCode ?? "en"}",
      params: {},
      isCompanyId: false,
    );
    logger.d(response.data);
    if (response.statusCode == 200) {
      return StateModel.fromJson(response.data);
    }
  }

  getcityAndPincode(var stateId) async {
    final response = await get(
        url:
            "/getCityPinCode/$stateId?lang=${Get.locale?.languageCode ?? "en"}",
        params: {},
        isCompanyId: false);

    logger.d(response.data);
    if (response.statusCode == 200) {
      return CityPincodeModel.fromJson(response.data);
    }
  }

  geteducationlevelList() async {
    final response = await get(
      url: "/getEducationlevelList?lang=${Get.locale?.languageCode ?? "en"}",
      params: {},
      isCompanyId: false,
    );
    logger.d(response.data);
    if (response.statusCode == 200) {
      return EducationLevelModel.fromJson(response.data);
    }
  }

  Future submitregistrationDatawithAadharDetails(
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
      addressId,
      companyId,
      educationlevelId,
      marraigeDate,
      districtId,
      blockId,
      panchayatId,
      villageId,
      aadhaarNumber}) async {
    var body = {
      "farmerId": farmerId,
      "aadharNo": aadhaarNumber,
      "addressId": addressId,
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
      "educationLevelId": educationlevelId,
      "marraigeDate": marraigeDate,
      "lang": Get.locale?.languageCode ?? "en"
    };
    try {
      log(body.toString(), name: "Query");

      final response = await post(
          url: ApiEndPoints.submitFarmerRegistration,
          params: body,
          isCompanyId: false);
      logger.d(response.data);
      if (response.statusCode == 200) {
        if (response.data['status'] == "success") {
          await Future.delayed(const Duration(seconds: 1));
          Get.offAllNamed(Routes.login);

          DialogUtils.getsuccesssnack(response.data['msg'].toString());
        } else if (response.data['status'] == "error") {
          Fluttertoast.showToast(
            msg: response.data['msg'].toString(),
            gravity: ToastGravity.TOP,
          );
        }
      } else {}
    } on Exception catch (e) {
      DialogUtils.getwarningsnack(e);
      logger.d(e);
    }
  }

  Future submitregistrationData(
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
      aadhaarNo,
      villageId}) async {
    var body = {
      "farmerId": farmerId,
      "addressId": uuid.v4(),
      "aadhaarNo": aadhaarNo,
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
      "fileName": file,
      "educationLevelId": educationlevelId,
      "marraigeDate": marriagedate,
      "lang": Get.locale?.languageCode ?? "en"
    };
    try {
      log(body.toString(), name: "Query");
      final response = await post(
          url: ApiEndPoints.submitFarmerRegistration,
          params: body,
          isCompanyId: false);

      logger.d(response.data);
      if (response.statusCode == 200) {
        if (response.data['status'] == "success") {
          await Future.delayed(const Duration(seconds: 1));
          Get.offAllNamed(Routes.login);

          DialogUtils.getsuccesssnack(response.data['msg'].toString());
        } else if (response.data['status'] == "error") {
          DialogUtils.getwarningsnack(response.data['msg'].toString());
        }
      } else {
        log(response.statusCode.toString());
      }
    } on Exception catch (e) {
      DialogUtils.getwarningsnack(e);
      logger.d(e.toString());
    }
  }

  Future verifyMobileNumber(dynamic mobileno) async {
    var url =
        "${MLconst.apiUrl}/verifyMobileForRegistration?mobileNo=$mobileno&lang=${Get.locale?.languageCode ?? "en"}";
    try {
      final response = await client.get(Uri.parse(url));
      log(url, name: "URL");
      logger.d(response.body);
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == 'verified') {
          DialogUtils.getsuccesssnack(jsonResponse['msg']);
          return "success";
        } else {
          return jsonResponse['msg'].toString();
        }
      } else {
        return "Something went wrong!!!".tr;
      }
    } on SocketException {
      return "No Internet Connection".tr;
    } catch (e) {
      return "$e";
    }
  }
}
