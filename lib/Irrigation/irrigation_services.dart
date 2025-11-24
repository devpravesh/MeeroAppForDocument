import 'dart:developer';

import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/Irrigation/Model/irrigationsummary_model.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart' as getx;

class IrrigationServices {
  static Future getIrrigation(
      {required userid,
      required farmblockId,
      required toDate,
      required fromDate}) async {
    try {
      debugPrint('farmBlock is ${farmblockId.toString()}');
      Response response = await NetworkClient().get(
          url: "/irrigationSummary",
          params: ({
            "farmBlockId": farmblockId,
            "toDate": toDate,
            "fromDate": fromDate,
          }),
          isCompanyId: false);
      logger.d(response.data);
      if (response.data['status'] == "success") {
        return IrrigationSummary.fromJson(response.data);
      } else {
        log(response.data['msg'].toString());
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      }
    } catch (e) {
      Fluttertoast.showToast(gravity: ToastGravity.TOP, msg: e.toString());
      print(e.toString());
    }
  }

  static Future addIrrigation(
      var farmblockId, userid, qtyinltr, date, fromtime, totime, type) async {
    try {
      Response response = await NetworkClient().post(
          url: "/irrigationSave",
          params: ({
            "farmBlockId": farmblockId.toString(),
            "irrigationDate": date.toString(),
            "fromTime": fromtime.toString(),
            "toTime": totime.toString(),
            "quantityInLitre": qtyinltr.toString(),
            "createBy": userid.toString(),
            "createIP": "192.168.10.104",
            "irrigationId": type.toString()
          }),
          isCompanyId: false);
      if (response.data['status'] == "success") {
        getx.Get.back();
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      } else {
        log(response.data['msg'].toString());
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      }
    } catch (e) {
      Fluttertoast.showToast(gravity: ToastGravity.TOP, msg: e.toString());
      print(e.toString());
    }
  }
}
