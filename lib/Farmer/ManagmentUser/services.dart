import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:meerolink/utils/network_service/network_client.dart';

import '../../FPO/Models/listoffarmer.dart';

class ManagmentUserServices {
  var dio = Dio();
  Future<List<Farmer>> getfarmerList({statusId, search, companyId}) async {
    log(companyId.toString());
    try {
      // var data = json.encode({"role": "FPO Management User"});
      var response = await NetworkClient().get(
        url: '/getFarmerList',
        isCompanyId: true,
        params: {},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = response.data;
        final List<dynamic> companyData = jsonResponse['farmer'];

        List<Farmer> companies =
            companyData.map((data) => Farmer.fromJson(data)).toList();
        return companies;
      } else {
        throw Exception("Something went wrong!!!".tr);
      }
    } on SocketException {
      throw ("No Internet Connection".tr);
    } on HttpException {
      throw ("HTTP Error");
    } catch (e) {
      rethrow;
    }
  }
}
