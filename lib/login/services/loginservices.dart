import 'dart:developer';

import 'package:meerolink/login/controller/logincontroller.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import '../Model/loginModel.dart';

class LoginServices {
  final dio = Dio();
  Future login(
      {required dynamic username,
      required var password,
      required var lang}) async {
    logger.d(
      // ignore: prefer_interpolation_to_compose_strings
      username + " OTP " + password,
    );
    try {
      final response = await NetworkClient().get(
          url: ApiEndPoints.otpverify,
          isCompanyId: false,
          params: {
            'mobile': "${username.trim()}",
            'otp': "$password",
            'lang': "$lang"
          });
      logger.d(response.data);
      if (response.data['status'] == "success") {
        return LoginModel.fromJson(response.data);
      } else {
        log(response.data['msg'].toString());
        Fluttertoast.showToast(
            msg: response.data['msg'].toString(), gravity: ToastGravity.TOP);
      }
    } catch (e) {
      logger.d(e.toString());
      Fluttertoast.showToast(
        gravity: ToastGravity.TOP,
        msg: 'An unexpected error occurred. Please try again later.',
      );
    }
  }

  Future sendOTP({
    @required String? mobilenumber,
  }) async {
    var controller = Get.find<LoginController>();
    try {
      // NetworkClient
      final response = await NetworkClient().get(
          url: ApiEndPoints.mobilesubmit,
          isCompanyId: false,
          params: {'mobile': mobilenumber!.trim(), 'lang': controller.lang});
      logger.d(response.data ?? "No response data");
      if (response.data['status'] == "success") {
        Get.find<LoginController>()
            .userMobile(response.data['maskedMobile'].toString());
        return response.data['status'];
      } else {
        log(response.data['msg'].toString());
        Fluttertoast.showToast(
          gravity: ToastGravity.TOP,
          msg: response.data['msg'].toString(),
        );
      }
    } catch (e) {
      // print(e.toString());
      Fluttertoast.showToast(
        gravity: ToastGravity.TOP,
        msg: 'An unexpected error occurred. Please try again later.',
      );
    }
  }
}
