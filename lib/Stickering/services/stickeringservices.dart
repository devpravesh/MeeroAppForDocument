import 'dart:developer';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart' as G;

import '../../Dashboard/controller/dashboardcontroller.dart';
import '../../utils/constants.dart';
import '../Model/farmandcropvariety.dart';
import '../Model/feedbackdetail.dart';
import '../Model/feedbackmodel.dart';
import '../Model/stickering.dart';
import '../Model/stickering_fpo_model.dart';
import '../Model/stickeringdetail.dart';

class StickeringServices {
  Future stickeringServices(var fromdate, todate) async {
    Response response;
    try {
      response = await NetworkClient().get(
          url: '/stickerings',
          params: {"fromDate": fromdate, "toDate": todate},
          isCompanyId: false);

      logger.d(response.data);
      if (response.data['status'] == "success") {
        return StickeringModel.fromJson(response.data);
      } else {
        Fluttertoast.showToast(msg: response.data['msg'].toString());
      }
    } on DioException catch (e) {
      log(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  Future getstickeringsCategory(var fromdate, todate) async {
    Response response;
    try {
      response = await NetworkClient().get(
          url: '/stickeringsCategory',
          params: {"fromDate": fromdate, "toDate": todate},
          isCompanyId: false);
      if (response.data['status'] == "success") {
        return StickeringCategoryModel.fromJson(response.data);
      } else {
        Fluttertoast.showToast(msg: response.data['msg'].toString());
      }
    } on DioError catch (e) {
      log(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  Future stickeringDetailServices(var stickeringId) async {
    Response response;
    try {
      response = await NetworkClient().get(
          url: '/stickerings/view/$stickeringId',
          params: {},
          isCompanyId: false);
      logger.d(response.data);
      if (response.data['status'] == "success") {
        return StickeringDetailModel.fromJson(response.data);
      } else {
        Fluttertoast.showToast(msg: response.data['msg'].toString());
      }
    } on DioException catch (e) {
      log(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  Future stickeringDetailCategoryServices(var stickeringId) async {
    Response response;
    try {
      response = await NetworkClient().get(
          url: '/stickerings/viewCategory/$stickeringId',
          params: {},
          isCompanyId: false);
      if (response.data['status'] == "success") {
        return response.data;
      } else {
        Fluttertoast.showToast(msg: response.data['msg'].toString());
      }
    } on DioException catch (e) {
      log(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  // getting farmer crop and packhouse drop down
  Future farmerscropandPackhouseServices() async {
    Response response;
    try {
      response = await NetworkClient()
          .get(url: '/farmersnpackhouse', params: {}, isCompanyId: false);
      logger.d(response.data);
      if (response.data['status'] == "success") {
        return FarmerCropPackhouseModel.fromJson(response.data);
      } else {
        Fluttertoast.showToast(msg: response.data['msg'].toString());
      }
    } on DioException catch (e) {
      log(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  Future addStickeringServices(
      var decfromsrno,
      dectosrno,
      cropid,
      cropvarietyid,
      farmerid,
      farmblockid,
      packhouseid,
      packagingdate,
      batchOrSlotNo,
      expiryDate,
      ripeningDate,
      {String? companyId}) async {
    final dashboardController = G.Get.find<DashboardController>();

    Response response;

    try {
      response = await NetworkClient().post(
          url: '/addstickering',
          params: {
            "companyId": companyId ?? dashboardController.companyId,
            "decodedFromSrNo": decfromsrno,
            "decodedToSrNo": dectosrno,
            "cropId": cropid,
            "cropVarietyId": cropvarietyid,
            "farmerId": farmerid,
            "farmBlockId": farmblockid,
            "packhouseId": packhouseid,
            "packagingDate": packagingdate,
            "batchLotNo": batchOrSlotNo,
            "expiryDate": expiryDate,
            "ripeningDate": ripeningDate,
            "createIP": G.Get.find<DashboardController>().deviceimei,
            "createMachine": "Android"
          },
          isCompanyId: false);
      logger.i(response.requestOptions.queryParameters);
      if (response.data['status'] == "success") {
        G.Get.back();
        DialogUtils.getsuccesssnack(response.data['msg'].toString());
        return response.data;
      } else {
        DialogUtils.getwarningsnack(response.data['msg'].toString());
      }
    } on DioException catch (e) {
      logger.d(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  // feedback services
  Future feedbacklistServices({var fromdate, todate}) async {
    final dashboardController = G.Get.find<DashboardController>();

    Response response;
    try {
      response = await NetworkClient().get(
          url: '/feedbacklist',
          params: {
            "companyId": dashboardController.companyId,
            "fromDate": fromdate ?? "",
            "toDate": todate ?? ""
          },
          isCompanyId: false);

      log(response.data.toString(), name: "from services");
      if (response.data['status'] == "success") {
        return FeedbacklistModel.fromJson(response.data);
      } else {
        Fluttertoast.showToast(msg: response.data['msg'].toString());
      }
    } catch (e) {
      log(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  Future feedbackDetailServices(var feedbackid) async {
    final dashboardController = G.Get.find<DashboardController>();

    Response response;
    try {
      response = await NetworkClient().get(
          id: feedbackid.toString(),
          url: '/feedbackdetail',
          params: {},
          isCompanyId: false);
      logger.d(response.requestOptions.queryParameters);
      logger.d(dashboardController.api_token);
      if (response.data['status'] == "success") {
        return FeedbackdetailModel.fromJson(response.data);
      } else {
        Fluttertoast.showToast(msg: response.data['msg'].toString());
      }
    } on DioException catch (e) {
      log(e.toString());
      Fluttertoast.showToast(msg: e.toString());
    }
  }
}
