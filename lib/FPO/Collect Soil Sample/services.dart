import 'dart:io';

import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../Dashboard/controller/dashboardcontroller.dart';
import '../../utils/constants.dart';
import 'pendingsoilsample_model.dart';

class SoilSampleServices {
  static final dio = Dio();
  static Future<PendingSoilSampleModel> getPendingSoilSample() async {
    try {
      final response = await NetworkClient().get(
        url: ApiEndPoints.getPendingSoilSample,
        isCompanyId: true,
        params: {},
      );
      if (response.statusCode == 200) {
        final jsonResponse = response.data;
        return PendingSoilSampleModel.fromJson(jsonResponse);
      } else {
        throw Exception("Something went wrong!!!".tr);
      }
    } on SocketException {
      throw ("No Internet Connection".tr);
    } catch (e) {
      logger.d(e);
      rethrow;
    }
  }

  static Future storeSampleData(receiveddata) async {
    // var data = {
    //   'data': receiveddata.toString(),
    // };
    try {
      var response = await NetworkClient().post(
        url: '/storeSoilTestReport',
        isCompanyId: true,
        params: {'data': receiveddata.toString()},
      );
      logger.d(response.data);
      if (response.statusCode == 200) {
        logger.d(response.data);
        final jsonResponse = response.data;
        return jsonResponse;
      } else {
        throw Exception('Something Went wrong!!!'.tr);
      }
    } on SocketException {
      throw ("No Internet Connection".tr);
    } catch (e) {
      rethrow;
    }
  }
}
