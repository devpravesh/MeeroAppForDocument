import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:meerolink/FPO/Models/listoffarmer.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:meerolink/Farmer/Model/addressModels.dart' as ad;

import '../../Farmer/services/farmer_services.dart';
import '../../utils/constants.dart';
import '../../utils/network_service/api_endpoints.dart';

class FPOController extends NetworkClient {
  ad.City? selectedCity;
  ad.Pincode? selectedpincode;
  // var cityid;
  // var pincodeid;
  RxBool isDropdownLoading = true.obs;
  RxList<ad.StateModel> stateResp = <ad.StateModel>[].obs;
  RxList<ad.CityPincodeModel> cityAndPincodeResp = <ad.CityPincodeModel>[].obs;
  ad.State? selectedstate;
  List cityList = [].obs;

  var showFilter = false.obs;

  File? companyLogoImage;
  File? idProofOfContactPersone;
  File? fpoRegistrationCertificate;

  RxBool isNFTcreating = false.obs;
  RxBool isFarmersLoading = true.obs;
  RxBool isFarmersNextLoading = false.obs;
  RxInt currentPage = 1.obs;
  var lastPage = false.obs;
  var farmerCount;
  TextEditingController searchStringController = TextEditingController();
  RxList<ListOfFarmerModel> farmerIndexlist = <ListOfFarmerModel>[].obs;
  List? farmerlist;

  Future getFarmerList(statusId) async {
    currentPage.value = 1;
    try {
      isFarmersLoading(true);
      var resp = await get(
        url: ApiEndPoints.getFarmerList,
        // shouldCache: true,
        params: {
          "status": statusId,
          "search": searchStringController.text,
          "page": currentPage.value,
        },
        isCompanyId: true,
      );
      logger.d(resp.data);
      if (resp.data != null) {
        farmerIndexlist.assign(ListOfFarmerModel.fromJson(resp.data));
        lastPage(farmerIndexlist[0].lastPage ?? true);
        if (currentPage.value == 1) {
          farmerCount = resp.data['farmerCount']!;
          farmerlist =
              resp.data['farmer']!.map((e) => Farmer.fromJson(e)).toList();
        } else {
          farmerlist!
              .addAll(resp.data['farmer']!.map((e) => Farmer.fromJson(e)));
        }
        return farmerlist;
      }
    } catch (e) {
      rethrow;
    } finally {
      isFarmersLoading(false);
    }
  }

  Future getNextFarmerList(statusId) async {
    try {
      isFarmersNextLoading(true);
      var resp = await get(
        url: ApiEndPoints.getFarmerList,
        params: {
          "status": statusId,
          "search": searchStringController.text,
          "page": currentPage.value,
        },
        isCompanyId: true,
      ).catchError((error) {
        debugPrint(error);
        return error;
      });

      if (resp.data != null) {
        farmerIndexlist.assign(ListOfFarmerModel.fromJson(resp.data));
        lastPage(farmerIndexlist[0].lastPage!);

        farmerlist!.addAll(resp.data['farmer']!.map((e) => Farmer.fromJson(e)));
      }
    } finally {
      isFarmersNextLoading(false);
    }
  }

  getstate() async {
    try {
      // isDropdownLoading(true);
      var res = await FarmerServices().getstate(1);
      if (res != null) {
        stateResp.assign(res);
      }
    } finally {
      // isDropdownLoading(false);
    }
  }

  getCityAndPincode(var stateId) async {
    cityAndPincodeResp.clear();
    var res = await FarmerServices().getcityAndPincode(stateId);
    if (res != null) {
      cityAndPincodeResp.assign(res);
      if (cityAndPincodeResp.isNotEmpty) {
        cityList.assign(cityAndPincodeResp[0].city);
      }
    }
  }

  Future<String> imageToBase64(var imagepath) async {
    try {
      File imagefile = File(imagepath ?? ""); //convert Path to File
      Uint8List imagebytes = await imagefile.readAsBytes();
//convert to bytes
      String base64string = base64.encode(imagebytes);
      return base64string;
    } on Exception catch (e) {
      log(e.toString());
      return e.toString();
    }
  }

  Text status(recType) {
    switch (recType) {
      case "-1":
        return Text(
          "Rejected".tr,
          style: const TextStyle(color: Colors.red),
        );
      case "1":
        return Text("Approved".tr,
            style: const TextStyle(color: MLColors.green));
      case "0":
        return Text("Pending".tr,
            style: const TextStyle(color: MLColors.warning));
      default:
        return Text("$recType");
    }
  }

  //Hide and show farmer details

  var isFarmerFilterSelected = false.obs;
}
