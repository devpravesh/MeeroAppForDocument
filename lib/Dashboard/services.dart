import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:meerolink/Dashboard/Models/contactusmodel.dart';
import 'package:meerolink/Views/profileModel.dart';
import 'package:meerolink/utils/error_handling.dart';
import 'package:meerolink/utils/network_service/api_params.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:dio/dio.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart' as G;
import 'package:http/http.dart' as http;

import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/utils/constants.dart';

import '../login/Model/loginModel.dart';
import '../utils/Widget/dialog_utils.dart';
import 'Models/dailydataModel.dart';
import 'Models/monthlydatamodel.dart';
import 'Models/weeklydataModel.dart';

class DashboardServices {
  static final DashboardController _controller =
      G.Get.find<DashboardController>();

  Future daydata(var gatewayId) async {
    try {
      final response = await NetworkClient().get(
          url: '/daydata',
          params: {"gatewayId": gatewayId},
          isCompanyId: false);

      if (response.data['status'] == "success") {
        return DailydataModel.fromJson(response.data);
      } else {
        Fluttertoast.showToast(msg: response.data['msg'].toString());
      }
    } catch (e) {
      log(e.toString(), name: "FromDaydaya");
    }
  }

  Future weekdata(var gatewayId) async {
    try {
      final response = await NetworkClient().get(
          url: '/weekdata',
          params: {"gatewayId": gatewayId},
          isCompanyId: false);

      if (response.data['status'] == "success") {
        return WeeklydataModel.fromJson(response.data);
      } else {
        Fluttertoast.showToast(msg: response.data['msg'].toString());
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
      log(e.toString(), name: "Fromweek");
    }
  }

  Future monthdata(var gatewayId) async {
    try {
      final response = await NetworkClient().get(
          url: '/monthdata',
          params: {"gatewayId": gatewayId},
          isCompanyId: false);

      if (response.data['status'] == "success") {
        return MonthlydataModel.fromJson(response.data);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
      log(e.toString(), name: "FromMonth");
    }
  }

  Future getProfile() async {
    try {
      Response response = await NetworkClient()
          .get(url: "/viewProfiles", params: {}, isCompanyId: false);
      logger.d(response.data);

      // log(response.data.toString(), name: "from services");
      if (response.data['status'] == "success") {
        return ProfileModel.fromJson(response.data);
      } else {
        log(response.data['msg'].toString());
      }
    } catch (error) {
      if (error is DioError) {
        if (error.error is SocketException) {
          ErrorModel("No Internet Connection".tr, 502);
          _controller.error = "No Internet Connection".tr.obs;
          // Fluttertoast.showToast(msg: "Internet not available");
        } else {
          ErrorModel(error.error.toString(), 101);
        }
      } else {
        ErrorModel(error.toString(), 502);
      }
    }
  }

  Future getContactusdetails() async {
    try {
      Response response = await NetworkClient()
          .get(url: "/viewContactUs", params: {}, isCompanyId: false);
      logger.d(response.data);
      log(response.realUri.toString(), name: "Request");
      if (response.data['status'] == "success") {
        return ContactUsModel.fromJson(response.data);
      } else {
        log(response.data['msg'].toString());
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      }
    } catch (error) {
      if (error is DioError) {
        if (error.error is SocketException) {
          ErrorModel("No Internet Connection".tr, 502);
          _controller.error = "No Internet Connection".tr.obs;
          // Fluttertoast.showToast(msg: "Internet not available");
        } else {
          ErrorModel(error.error.toString(), 101);
        }
      } else {
        ErrorModel(error.toString(), 502);
      }
    }
  }

  refreshlogindata() async {
    try {
      final response = await NetworkClient()
          .get(url: '/refreshlogindata', params: {}, isCompanyId: false);
      logger.d(response.data);
      log(response.statusCode.toString(), name: "statusCode");
      if (response.data['status'] == "success") {
        return LoginModel.fromJson(response.data);
      } else {
        log(response.data['msg'].toString());
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      }
    } on DioException catch (error) {
      logger.d(error);
      _controller.error!(error.error.toString());
      if (error.error is SocketException) {
        ErrorModel("No Internet Connection".tr, 502);
        _controller.error = "No Internet Connection".tr.obs;
        // Fluttertoast.showToast(msg: "Internet not available");
      } else {
        ErrorModel(error.error.toString(), 101);
      }

      // Fluttertoast.showToast(msg: error.toString());
    }
  }

  pushNotificationToken(var fcmtoken, devicetype, modelNo) async {
    var querypara = ({
      "fcm_token": fcmtoken,
      "device_type": devicetype,
      "model_no": modelNo,
    });

    try {
      final response = await NetworkClient()
          .post(url: '/sendfcmtoken', params: querypara, isCompanyId: false);
      log(response.data, name: "resp");
      if (response.data['status'] == "success") {
        log("Token sended to Server", name: "Push Notification Token");
      } else {
        log(response.data['msg'].toString());
      }
    } catch (e) {
      // log(e.toString(), name: "pushNotificationToken");
    }
  }

  Future sendRequestToFPO(String fpoCode) async {
    var querypara = ({
      "fpoCode": fpoCode,
      "farmerId": _controller.farmerId,
      "createIP": _controller.deviceimei,
    });
    log(querypara.toString(), name: "send Request");
    final response = await NetworkClient().post(
        url: '/submitFarmerRequest', params: querypara, isCompanyId: false);
    logger.d(response.data);
    if (response.statusCode == 200) {
      if (response.data['status'] == 'error') {
        DialogUtils.getwarningsnack(response.data['msg']);
        return "error";
      } else {
        DialogUtils.getsuccesssnack(response.data['msg']);
        return "success";
      }
    }
  }

  Future updateLanguage(
    String language,
  ) async {
    try {
      final response = await NetworkClient().post(
          url: '/updateProfileLanguage',
          params: {"lang": language},
          isCompanyId: false);
      logger.d(response.data);
      if (response.statusCode == 200) {
        if (response.data['status'] == 'error') {
          DialogUtils.getwarningsnack(response.data['msg']);
          return "error";
        } else {
          log('language update success');
        }
      }
    } catch (error) {
      logger.d(error);
      // DialogUtils.getwarningsnack('Something went wrong'.tr);
    }
  }
}
