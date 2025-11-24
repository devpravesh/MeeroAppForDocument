import 'dart:developer';
import 'dart:io';

import 'package:get/get.dart';
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/Farmer/FertilizerAndPesticide/Models/farmblock_and_cropvariety.dart';
import 'package:meerolink/Farmer/FertilizerAndPesticide/Models/fertilizer_detail.dart';
import 'package:meerolink/Farmer/FertilizerAndPesticide/Models/fertilizerlistmodel.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/network_service/network_client.dart';

class FertilizerServices {
  final DashboardController _dashboardController =
      Get.find<DashboardController>();

  Future<FertilizerListModel> getFertilizers(frmDate, toDate) async {
    var qry = {
      "farmerId": _dashboardController.farmerId.toString(),
      "fromDate": frmDate,
      "toDate": toDate,
    };
    try {
      final response = await NetworkClient().get(
          url: "/viewFertilizerPesticideConsumptionList",
          params: qry,
          isCompanyId: false);
      if (response.statusCode == 200) {
        return FertilizerListModel.fromJson(response.data);
      } else {
        throw "Something Went Wrong!!! with${response.statusCode}";
      }
    } on SocketException {
      throw ("No Internet Connection".tr);
    } catch (e) {
      log("Error: ${e.toString()}");
      rethrow;
    }
  }

  Future<FertilizerDetailModel> getFertilizerdetails(id) async {
    try {
      final response = await NetworkClient().get(
          id: id.toString(),
          url: "/getFertilizerPesticideConsumptionById",
          isCompanyId: false,
          params: {});

      logger.d(response.data);
      if (response.statusCode == 200) {
        return FertilizerDetailModel.fromJson(response.data);
      } else {
        throw "Something Went Wrong!!! with${response.statusCode}";
      }
    } on SocketException {
      throw ("No Internet Connection".tr);
    } catch (e) {
      log("Error: ${e.toString()}");
      rethrow;
    }
  }

  Future<FarmblockAndCropVarietyModel> getFarmblockAndCropVariety() async {
    try {
      final response = await NetworkClient().get(
          id: _dashboardController.farmerId.toString(),
          url: "/getFarmBlockAndCropVarietyList",
          isCompanyId: false,
          params: {});

      logger.d(response.data);
      if (response.statusCode == 200) {
        return FarmblockAndCropVarietyModel.fromJson(response.data);
      } else {
        throw "Something Went Wrong!!! with${response.statusCode}";
      }
    } on SocketException {
      throw ("No Internet Connection".tr);
    } catch (e) {
      log("Error: ${e.toString()}");
      rethrow;
    }
  }

  Future addFertilizer(
      {required farmblockid,
      required cropvarietyid,
      required recordType,
      required date,
      required name,
      required areacovered,
      required qty,
      required cost}) async {
    var queryParams = ({
      "farmerId": _dashboardController.farmerId,
      "farmBlockId": farmblockid,
      "farmBlockCroppingPatternId": cropvarietyid,
      "recordType": recordType,
      "consumptionDate": date,
      "consumeName": name,
      "areaCovered": areacovered,
      "quantity": qty,
      'cost': cost,
    });
    try {
      final response = await NetworkClient().post(
          url: "/storeFertilizerPesticideConsumption",
          params: queryParams,
          isCompanyId: false);
      logger.d(response.data);
      if (response.statusCode == 200) {
        if (response.data['status'] == "success") {
          Get.back();
          DialogUtils.getsuccesssnack(response.data['msg']);
        } else {
          DialogUtils.getwarningsnack(response.data['msg']);
        }
      }
    } catch (e) {
      log(e.toString());
      DialogUtils.getwarningsnack(e.toString());
    }
  }
}
