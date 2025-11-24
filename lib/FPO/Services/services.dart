import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/FPO/Models/addSoilSampleResponse.dart';
import 'package:meerolink/FPO/Models/fpoPendingApproval.dart';
import 'package:meerolink/FPO/Models/fpoProductionData.dart';
import 'package:meerolink/FPO/Models/fpoProductionFilterModel.dart';
import 'package:meerolink/FPO/Models/fpoProductionItem.dart';
import 'package:meerolink/FPO/Models/fpoStorageData.dart';
import 'package:meerolink/FPO/Models/fpoapprovaldetails.dart' as FPOdetail;
import 'package:meerolink/FPO/Models/fposummarylist.dart';
import 'package:meerolink/FPO/Models/listoffarmer.dart';
import 'package:meerolink/FPO/Models/notificationdetail.dart';
import 'package:meerolink/FPO/Models/notificationlist.dart';
import 'package:meerolink/FPO/Models/pendingfarmerrequestforfpo.dart'
    as pendingfarmer;
import 'package:meerolink/FPO/Models/pendingfporequestforfarmer.dart'
    as pendingfpo;
import 'package:meerolink/FPO/Models/soilCropList.dart';
import 'package:meerolink/FPO/Models/soilSampleSummary.dart';
import 'package:meerolink/Farmer/Model/farmlistmodel.dart';
import 'package:meerolink/Views/profileModel.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:meerolink/FPO/Models/listoffarmerdetails.dart' as farmerlist;

import '../../FarmerSignUp/Model/fpo_model.dart';
import '../../FarmerSignUp/Model/fpolist.dart';
import '../../FarmerSignUp/Model/maapped_fpo_faarmer_list.dart';
import '../../utils/network_service/api_endpoints.dart';
import '../../utils/network_service/network_client.dart';

enum AssignRemove {
  assign,
  remove,
}

enum AcceptOrReject { Accepted, Reject }

class FPOServices {
  Future fpoFarmerMapping({
    required String fpoId,
    required String farmerId,
  }) async {
    // var link =
    //     "farmerId=${farmerId.toString()}&companyId=${fpoId.toString()}&userId=${Get.find<DashboardController>().userId.toString()}&lang: en";

    try {
      // isplanCreating(true);
      await NetworkClient().post(
        isCompanyId: false,
        url: ApiEndPoints.submitCompanyFarmerSoilTestMapping,
        params: {
          "farmerId": farmerId, //Get.find<DashboardController>().farmerId,
          "companyId": fpoId,
        },
      ).then((value) {
        if (value.statusCode == 200 && value.data["status"] == "success") {
          Fluttertoast.showToast(msg: value.data['msg']);
        } else {
          Fluttertoast.showToast(msg: value.data['msg']);
        }
      });
    } catch (e) {
      logger.d(e);
      Fluttertoast.showToast(msg: e.toString());
    } finally {
      // isplanCreating(false);
    }
  }

  Future<List<FpoModel>> getFPOListDropDown() async {
    final response = await NetworkClient().get(
      isCompanyId: false,
      url: "/getCompanyFarmerSoilTestMapping",
      params: {},
    );
    try {
      logger.d(response.data);
      if (response.statusCode == 200) {
        // logger.d(response.body);
        final jsonResponse = response.data;
        List<dynamic> fpoData = jsonResponse['company'];
        List<FpoModel> fpolist =
            fpoData.map((data) => FpoModel.fromJson(data)).toList();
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

  Future<List<MappedFPOFarmerModel>> getCompanyFarmerSoilTestMapping() async {
    try {
      final response = await NetworkClient().get(
        url: "/getCompanyFarmerSoilTestMapping",
        isCompanyId: false,
        params: {
          'farmerId': Get.find<DashboardController>().farmerId,
          // 'lang': Get.find<DashboardController>().language,
        },
      );

      if (response.statusCode == 200) {
        if (response.data['status'] == "success") {
          final jsonResponse = response.data;
          List<dynamic> fpoData = jsonResponse['mappedCompany'];
          logger.d(fpoData);
          List<MappedFPOFarmerModel> fpoList = fpoData
              .map((data) => MappedFPOFarmerModel.fromJson(data))
              .toList();

          return fpoList;
        } else {
          log(response.data['msg'].toString(), name: "Status");
          DialogUtils.getwarningsnack(response.data['msg'].toString());
          return []; // Return an empty list in case of failure
        }
      } else {
        throw Exception("Something went wrong!!!".tr);
      }
    } on SocketException {
      throw Exception("No Internet Connection".tr);
    } catch (e) {
      log("Error in getCompanyFarmerSoilTestMapping: $e");
      return []; // Return an empty list instead of throwing to prevent crashes
    }
  }

  //   Future<FarmListResponse> getCompanyFarmerSoilTestMapping() async {
  //   try {
  //     final response = await NetworkClient().get(
  //         // id: _controller.farmerId.toString(),
  //         url: "/getCompanyFarmerSoilTestMapping",
  //         isCompanyId: false,
  //         params: {
  //           'farmerId':Get.find<DashboardController>().farmerId,
  //           'lang':Get.find<DashboardController>().language,
  //         });
  //     if (response.statusCode == 200) {
  //       if (response.data['status'] == "success") {
  //         final farmListModel = FarmListModel.fromJson(response.data);
  //         return FarmListResponse(
  //           isSuccess: true,
  //           message: "Data fetched successfully".tr,
  //           data: farmListModel,
  //         );
  //       } else {
  //         log(response.data['msg'].toString(), name: "Status");
  //         DialogUtils.getwarningsnack(response.data['msg'].toString());
  //         return FarmListResponse(
  //           isSuccess: false,
  //           message: response.data['msg'].toString(),
  //         );
  //       }
  //     } else {
  //       throw Exception("Something went wrong!!!".tr);
  //     }
  //   } on SocketException {
  //     throw ("No Internet Connection".tr);
  //   } catch (e) {
  //     rethrow;
  //   }
  // }

  var header =
      ({"api-token": Get.find<DashboardController>().api_token.toString()});
  Future<List<Company>> getFPOApprovalList() async {
    try {
      final response = await NetworkClient().get(
          url: "/getFPOPendingApprovalList", params: {}, isCompanyId: true);
      if (response.statusCode == 200) {
        logger.d(response.data);
        final Map<String, dynamic> jsonResponse = response.data;
        final List<dynamic> companyData = jsonResponse['company'];

        List<Company> companies =
            companyData.map((data) => Company.fromJson(data)).toList();
        return companies;
      } else {
        throw Exception("Something went wrong!!!".tr);
      }
    } on SocketException {
      throw ("No Internet Connection");
    } catch (e) {
      rethrow;
    }
  }

  Future<List<FPO>> getFPOList(
      {String stateId = "", String search = ""}) async {
    try {
      final response = await NetworkClient().get(
          url: "/getFPOSummaryList",
          isCompanyId: true,
          params: {"stateId": stateId.toString(), "search": search.toString()});

      if (response.statusCode == 200) {
        logger.d(response.data);
        final Map<String, dynamic> jsonResponse = response.data;
        final List<dynamic> companyData =
            jsonResponse['fpo'] ?? jsonResponse['farmer'];

        List<FPO> companies =
            companyData.map((data) => FPO.fromJson(data)).toList();
        return companies;
      } else {
        throw Exception("Something went wrong!!!".tr);
      }
    } on SocketException {
      throw ("No Internet Connection");
    } catch (e) {
      logger.e(e);
      rethrow;
    }
  }

  addfposervices({
    street1,
    street2,
    stateId,
    cityId,
    pincodeId,
    title,
    loginId,
    salutation,
    fname,
    mname,
    lname,
    mno,
    email,
    file,
    fileext,
    gstno,
    panno,
    // licenseno
    shortname,
    cinNo,
    estDate,
    bankname,
    acholder,
    accountno,
    ifscCode,
    branchname,
    idprooffilename,
    rcfilename,
    idProoffileExt,
    rcFileExt,
  }) async {
    var body = {
      'fileName': file.toString(),
      'street1': street1.toString(),
      'street2': street2.toString(),
      'stateId': stateId.toString(),
      'cityId': cityId.toString(),
      'pincodeId': pincodeId.toString(),
      'title': title.toString(),
      'loginId': loginId.toString(),
      'salutation': salutation.toString(),
      'firstName': fname.toString(),
      'middleName': mname.toString(),
      'lastName': lname.toString(),
      'mobile': mno.toString(),
      'emailId': email.toString(),
      'createBy': Get.find<DashboardController>().userId.toString(),
      'createIP': '::1',
      'fileExtension': fileext,
      'gstin': gstno.toString(),
      'pan': panno.toString(),
      'shortName': shortname,
      'cinNo': cinNo,
      'establishmentDate': estDate,
      'bankName': bankname,
      'accountHolderName': acholder,
      'accountNo': accountno,
      'ifscCode': ifscCode,
      'branchName': branchname,
      'idProofFileName': idprooffilename,
      'rcFileName': rcfilename,
      'idProofFileExtension': idProoffileExt,
      'rcFileExtension': rcFileExt,
    };

    final response = await NetworkClient().post(
      url: "/storeFPO",
      isCompanyId: true,
      params: body,
    );
    // log(body);
    logger.d(response.data);
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = response.data;
      if (jsonResponse['status'] == 'error') {
        DialogUtils.displayToast(jsonResponse['msg']);
      } else {
        Get.back();
        DialogUtils.getsuccesssnack(jsonResponse['msg']);
      }
    }
  }

  Future<FPOdetail.Company> getFPOApprovalDetail(fpoId, recType) async {
    final response = await NetworkClient().get(
        url: "/getFPOApprovalDetails/$fpoId/$recType",
        isCompanyId: true,
        params: {});
    try {
      logger.d(response.data);
      if (response.statusCode == 200) {
        // logger.d(response.data);
        final jsonResponse = response.data;
        final companyData = jsonResponse['company'];
        FPOdetail.Company company = FPOdetail.Company.fromJson(companyData);
        return company;
      } else {
        throw Exception("Something went wrong!!!".tr);
      }
    } on SocketException {
      throw ("No Internet Connection");
    } catch (e) {
      rethrow;
    }
  }

  Future sendLinkToFarmer(var mobileno, companyId, sentByType) async {
    try {
      final response = await NetworkClient().get(
          url: "/sendLinkToFarmer",
          params: {
            "mobileNo": mobileno.toString(),
            "sentBy": "${Get.find<DashboardController>().userId}",
            "sentByType": sentByType
          },
          isCompanyId: true);
      logger.d(response.data);
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = response.data;
        if (jsonResponse['status'] == 'error') {
          if (jsonResponse['statuscode'] == "LINKALREADYSENT") {
            Get.defaultDialog(
                title: "Alert".tr,
                content: Text(jsonResponse['msg']),
                actions: [
                  OutlinedButton(
                      onPressed: () {
                        resendLinkToFarmer(mobileno, companyId, sentByType);
                        Get.back();
                      },
                      child: Text("Yes".tr)),
                  OutlinedButton(
                      onPressed: () {
                        Get.back();
                      },
                      child: Text("Close".tr))
                ]);
            return false;
          } else {
            DialogUtils.getwarningsnack(jsonResponse['msg']);
            if (jsonResponse['statuscode'] == "MOBILEEXISTS") {
              return true;
            }
          }
        } else {
          DialogUtils.getsuccesssnack(jsonResponse['msg']);
        }
      } else {
        DialogUtils.getwarningsnack(
            ' ${'Something went wrong'.tr} \nStatus Code ${response.statusCode}');
      }
    } finally {
      // Get.find<FPOController>().isNFTcreating(false);
    }
  }

  Future resendLinkToFarmer(var mobileno, companyId, sentByType) async {
    try {
      final response = await NetworkClient().get(
          url: "/reSendLinkToFarmer",
          params: {
            "mobileNo": mobileno.toString(),
            "sentBy": "${Get.find<DashboardController>().userId}",
            "sentByType": sentByType
          },
          isCompanyId: true);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = response.data;
        if (jsonResponse['status'] == 'error') {
          DialogUtils.getwarningsnack(jsonResponse['msg']);
        } else {
          DialogUtils.getsuccesssnack(jsonResponse['msg']);
        }
      } else {
        DialogUtils.getwarningsnack(
            '${'Something went wrong'.tr} \nStatus Code ${response.statusCode}');
      }
    } finally {}
  }

  Future<farmerlist.ListOfFarmerDetailsModel> getFarmerDetail(
      farmerId, recType, companyId) async {
    var recTypeId;
    if (recType == "Pending for FPO Approval") {
      recTypeId = 1;
    } else if (recType == "Pending for Admin Approval") {
      recTypeId = 2;
    } else if (recType == "Approved") {
      recTypeId = 3;
    } else if (recType == "Rejected") {
      recTypeId = -1;
    }
    final response = await NetworkClient().get(
      isCompanyId: true,
      url: "/getFarmerDetails/$farmerId/$recTypeId/$companyId",
      params: {},
    );
    try {
      // debugPrint(response.data);
      logger.d(response.data);
      if (response.statusCode == 200) {
        // logger.d(response.data);
        final jsonResponse = response.data;
        final companyData = jsonResponse;
        farmerlist.ListOfFarmerDetailsModel company =
            farmerlist.ListOfFarmerDetailsModel.fromJson(companyData);
        return company;
      } else {
        throw Exception("Something went wrong!!!".tr);
      }
    } on SocketException {
      throw ("No Internet Connection");
    } catch (e) {
      logger.d(e);
      rethrow;
    }
  }

  Future updatefarmerstatus(status, farmerId) async {
    var body = "userId=${Get.find<DashboardController>().userId}&";
    try {
      var url = "/${"updateFarmerApprovalByFPO"}?$body";
      final response = await NetworkClient().post(
        url: "/updateFarmerApprovalByFPO",
        isCompanyId: true,
        params: {
          "status": status.toString(),
          "farmerId": farmerId.toString(),
          "createBy": Get.find<DashboardController>().userId,
          "createIP": "127.0.0.1"
        },
      );
      log(url, name: "URL");
      logger.d(response.data);
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = response.data;
        Get.back();
        if (jsonResponse['status'] == 'error') {
          DialogUtils.getwarningsnack(jsonResponse['msg']);
        } else {
          DialogUtils.getsuccesssnack(jsonResponse['msg']);
        }
      } else {
        DialogUtils.getwarningsnack(
            '${'Something went wrong'.tr} \nStatus Code ${response.statusCode}');
      }
    } finally {}
  }

  assignManagementRole(companyId, farmerId,
      {required AssignRemove work}) async {
    var body =
        "farmerId=${farmerId.toString()}&createBy=${Get.find<DashboardController>().userId}&createIP=127.0.0.1";
    try {
      var assignurl = "/assignManagementRole?$body";
      var removeurl = "/removeManagementRole?$body";
      final response = await NetworkClient().post(
          url: work == AssignRemove.assign ? assignurl : removeurl,
          params: {},
          isCompanyId: true);
      logger.d(response.data);
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = response.data;
        if (jsonResponse['status'] == 'success') {
          Get.back();
          DialogUtils.getsuccesssnack(jsonResponse['msg']);
        } else {
          Get.back();
          DialogUtils.getwarningsnack(jsonResponse['msg']);
        }
      } else {
        DialogUtils.getwarningsnack(
            '${'Something went wrong'.tr} \nStatus Code ${response.statusCode}');
      }
    } finally {}
  }

  Future sentJoinRequestToFarmer(var mobileno, companyId) async {
    var body =
        "mobile=${mobileno.toString()}&createIP=${Get.find<DashboardController>().deviceimei}";

    // Get.find<FPOController>().isNFTcreating(true);
    final response = await NetworkClient()
        .post(url: "/submitFPORequest?$body", params: {}, isCompanyId: true);
    log("/submitFPORequest?$body", name: "URL");
    logger.d(response.data);
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = response.data;
      if (jsonResponse['status'] == 'success') {
        DialogUtils.getsuccesssnack(jsonResponse['msg']);
        return jsonResponse['msg'];
      } else {
        DialogUtils.getwarningsnack(jsonResponse['msg']);
        return jsonResponse['msg'];
      }
    } else {
      DialogUtils.getwarningsnack(
          '${'Something went wrong'.tr} \nStatus Code ${response.statusCode}');
    }
  }

  Future<pendingfarmer.PendindFarmerRequestForFpoModel>
      getPendingFarmerRequestForFPO() async {
    var url =
        "/pendingRequestForFPO/${Get.find<DashboardController>().companyId}";
    log(url, name: "URL");
    final response =
        await NetworkClient().get(url: url, params: {}, isCompanyId: true);
    try {
      logger.d(response.data);
      if (response.statusCode == 200) {
        // logger.d(response.data);
        final jsonResponse = response.data;
        log(jsonResponse['status']);
        if (jsonResponse['status'] == "success") {
          return pendingfarmer.PendindFarmerRequestForFpoModel.fromJson(
              jsonResponse);
        } else {
          throw Exception(jsonResponse['status']);
        }
      } else {
        throw Exception("Something went wrong!!!".tr);
      }
    } on SocketException {
      throw ("No Internet Connection");
    } catch (e) {
      rethrow;
    }
  }

  Future<pendingfpo.PendindFpoRequestForFarmerModel>
      getPendingFPORequestForFarmer() async {
    final response = await NetworkClient().get(
        id: Get.find<DashboardController>().farmerId.toString(),
        url: "/pendingRequestForFarmer",
        params: {},
        isCompanyId: true);
    logger.d(response);
    try {
      logger.d(response.data);
      if (response.statusCode == 200) {
        // logger.d(response.data);
        final jsonResponse = response.data;
        if (jsonResponse['status'] == "success") {
          return pendingfpo.PendindFpoRequestForFarmerModel.fromJson(
              jsonResponse);
        } else {
          throw Exception(jsonResponse['status']);
        }
      } else {
        throw Exception("Something went wrong!!!".tr);
      }
    } on SocketException {
      throw ("No Internet Connection");
    } catch (e) {
      rethrow;
    }
  }

  Future<Profile> getFPODetails(comapanyId) async {
    var url = "/getCompanyDetails/$comapanyId";
    log(url, name: "URL");
    final response =
        await NetworkClient().get(url: url, params: {}, isCompanyId: true);
    try {
      logger.d(response.data);
      if (response.statusCode == 200) {
        // logger.d(response.data);
        final jsonResponse = response.data;
        if (jsonResponse['status'] == "success") {
          return Profile.fromJson(jsonResponse['profile']);
        } else {
          throw Exception(jsonResponse['status']);
        }
      } else {
        throw Exception("Something went wrong!!!".tr);
      }
    } on SocketException {
      throw ("No Internet Connection");
    } catch (e) {
      rethrow;
    }
  }

  Future approveOrReject(id, AcceptOrReject status) async {
    var body =
        "status=${status == AcceptOrReject.Accepted ? "Accepted" : "Rejected"}&id=${id.toString()}&createIP=${Get.find<DashboardController>().deviceimei}";
    final response = await NetworkClient()
        .post(url: "/acceptRejectRequest?$body", params: {}, isCompanyId: true);
    log("/acceptRejectRequest?$body", name: "URL");
    logger.d(response.data);
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = response.data;
      if (jsonResponse['status'] == 'success') {
        Get.back();
        DialogUtils.getsuccesssnack(jsonResponse['msg']);
        return jsonResponse['msg'];
      } else {
        Get.back();
        DialogUtils.getwarningsnack(jsonResponse['msg']);
        return jsonResponse['msg'];
      }
    } else {
      DialogUtils.getwarningsnack(
          '${'Something went wrong'.tr} \nStatus Code ${response.statusCode}');
    }
  }

  

  /// FPO Notification
  ///
  ///
  ///
  ///
  ///
  Future<NotificationListModel> getFPONotificationList() async {
    var url =
        "/getFPONotificationList?farmerId=${Get.find<DashboardController>().farmerId}";
    log(url, name: "URL");
    final response =
        await NetworkClient().get(url: url, params: {}, isCompanyId: true);
    try {
      logger.d(response.data);
      if (response.statusCode == 200) {
        final jsonResponse = response.data;
        if (jsonResponse['status'] == "success") {
          return NotificationListModel.fromJson(jsonResponse);
        } else {
          throw Exception(jsonResponse['status']);
        }
      } else {
        throw Exception("Something went wrong!!!".tr);
      }
    } on SocketException {
      throw ("No Internet Connection");
    } catch (e) {
      rethrow;
    }
  }

  Future apiFpoProductionFilterData() async {
    try {
      //  log('$companyid&=$userid api $apiToken');

      var response = await NetworkClient().get(
          url: "/getfilterDataForProductionFPO", params: {}, isCompanyId: true);
      // logger.d(response.data);
      if (response.data['status'] == "success") {
        // isLoading.value = false;
        print(response.data.runtimeType);
        var data = jsonEncode(response.data);
        FpoProductionFiltersModel fpoProductionFiltersModel;
        fpoProductionFiltersModel =
            fpoProductionFiltersModelFromJson(data.toString());
        return fpoProductionFiltersModel;
      } else {
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      }
    } catch (error) {
      debugPrint(error.toString());
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }
    }
  }

  Future apiFpoProductionData(
      {required int productionYear,
      required String season,
      required int cropId}) async {
    try {
      //  log('$companyid&=$userid api $apiToken');

      var response = await NetworkClient().get(
          url: "/getFPOProductionList",
          params: {
            "seasonId": season,
            "productionYear": productionYear,
            "cropId": cropId,
          },
          isCompanyId: true);

      // logger.d(response.data);
      if (response.data['status'] == "success") {
        // isLoading.value = false;
        print('response.data.runtimeType');
        var data = jsonEncode(response.data);
        FpoProductionData fpoProductionData;
        fpoProductionData = fpoProductionDataFromJson(data.toString());
        print('errrr');
        return fpoProductionData;
      } else {
        //   isLoading.value = false;
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      }
    } catch (error) {
      debugPrint('error is ${error.toString()}');
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }
    }
  }

  Future apiFpoStorageData() async {
    try {
      //  log('$companyid&=$userid api $apiToken');

      var response = await NetworkClient()
          .get(url: "/getCropSeasonYearList", params: {}, isCompanyId: true);
      // logger.d(response.data);
      debugPrint('crop list is $response');

      if (response.data['status'] == "success") {
        // isLoading.value = false;
        var data = jsonEncode(response.data);
        FpoStorageData fpoStorageData;
        fpoStorageData = fpoStorageDataFromJson(data.toString());

        return fpoStorageData;
      } else {
        //   isLoading.value = false;
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
        return null;
      }
    } catch (error) {
      debugPrint(error.toString());
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }
      return null;
    }
  }

  Future apiStoreProductionData(
      {required int cropId,
      required int cropVarietyId,
      required String season,
      required int productionYear,
      double? rate,
      required double quantity}) async {
    try {
      var response = await NetworkClient().post(
          url: "/storeFPOProduction",
          params: {
            "cropId": cropId,
            "cropVarietyId": cropVarietyId,
            "seasonId": season,
            "productionYear": productionYear,
            "quantity": quantity,
            "rate": rate
          },
          isCompanyId: true);
      // logger.d(response.data);

      print(response.toString());
      if (response.data['status'] == "success") {
        DialogUtils.getsuccesssnack(response.data['msg'].toString());
        return true;
      } else {
        //   isLoading.value = false;
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
        return false;
      }
    } catch (error) {
      debugPrint(error.toString());
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }
      return null;
    }
  }

  Future apiFpoProductionItemDetails({required int id}) async {
    try {
      //  log('$companyid&=$userid api $apiToken');

      var response = await NetworkClient().get(
          id: id.toString(),
          url: "/fpoProductiondetailById",
          params: {},
          isCompanyId: true);
      // logger.d(response.data);
      if (response.data['status'] == "success") {
        var data = jsonEncode(response.data);
        print(data);
        FpoProductionItemData fpoProductionItemData;
        fpoProductionItemData = fpoProductionItemDataFromJson(data.toString());
        var details = fpoProductionItemData.dedails;
        return details;
      } else {
        //   isLoading.value = false;
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
        return null;
      }
    } catch (error) {
      debugPrint(error.toString());
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }

      return null;
    }
  }

  Future apiFarmerData({String? searchName}) async {
    try {
      var response = await NetworkClient().get(
          url: "/getFarmerList",
          params: {"status": 3, "search": searchName ?? ""},
          isCompanyId: true);
      if (response.data['status'] == "success") {
        // isLoading.value = false;
        var data = jsonEncode(response.data);

        ListOfFarmerModel listOfFarmerModel;
        listOfFarmerModel = listOfFarmerModelFromJson(data.toString());
        print(data);
        return listOfFarmerModel;
      } else {
        //   isLoading.value = false;
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
        return false;
      }
    } catch (error) {
      debugPrint(error.toString());
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }

      return null;
    }
  }

  Future getFarmerListForSoilTest({String? searchName}) async {
    try {
      var response = await NetworkClient().get(
          url: "/getFarmerListForSoilTest",
          params: {"status": 3, "search": searchName ?? ""},
          isCompanyId: true);
      if (response.data['status'] == "success") {
        // isLoading.value = false;
        var data = jsonEncode(response.data);

        ListOfFarmerModel listOfFarmerModel;
        listOfFarmerModel = listOfFarmerModelFromJson(data.toString());
        print(data);
        return listOfFarmerModel;
      } else {
        //   isLoading.value = false;
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
        return false;
      }
    } catch (error) {
      debugPrint(error.toString());
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }

      return null;
    }
  }

  Future apiFarmBlockData({required int farmerID}) async {
    try {
      var response = await NetworkClient().get(
          id: farmerID.toString(),
          url: "/getFarmBlockList",
          params: {},
          isCompanyId: true);
      // logger.d(response.data);
      if (response.data['status'] == "success") {
        // isLoading.value = false;
        var data = jsonEncode(response.data);

        FarmListModel farmListModel;
        farmListModel = farmListModelFromJson(data.toString());
        return farmListModel;
      } else {
        //   isLoading.value = false;
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
        return false;
      }
    } catch (error) {
      debugPrint(error.toString());
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }

      return null;
    }
  }

  Future apiCropList() async {
    try {
      var response = await NetworkClient()
          .get(url: "/getCropList", params: {}, isCompanyId: true);
      logger.d(response.data);
      if (response.data['status'] == "success") {
        // isLoading.value = false;
        var data = jsonEncode(response.data);

        SoilCropList soilCropList;
        soilCropList = soilCropListFromJson(data.toString());
        return soilCropList;
      } else {
        //   isLoading.value = false;
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
        return false;
      }
    } catch (error) {
      debugPrint(error.toString());
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }

      return null;
    }
  }

  Future apiAddSoilSampleData(
      {required int farmerId,
      required int farmBlockId,
      required String date,
      required int cropId,
      required String latitude,
      required String longitude}) async {
    try {
      var response = await NetworkClient().post(
          url: "/storeSoilSample",
          params: {
            "farmerId": farmerId,
            "farmBlockId": farmBlockId,
            "sampleDate": date,
            "cropId": cropId,
            "latitude": latitude,
            "longitude": longitude,
          },
          isCompanyId: true);

      // logger.d(response.data);
      if (response.data['status'] == "success") {
        // isLoading.value = false;
        var data = jsonEncode(response.data);

        SoilSampleData soilSampleData;
        soilSampleData = soilSampleDataFromJson(data.toString());
        return soilSampleData;
      } else {
        //   isLoading.value = false;
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
        return false;
      }
    } catch (error) {
      debugPrint(error.toString());
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }

      return null;
    }
  }

  Future apiSoilSampleSummary(
      {required String fromDate, required String toDate}) async {
    try {
      var response = await NetworkClient().get(
          url: "/getSoilSampleList",
          params: {
            "fromDate": fromDate,
            "toDate": toDate,
          },
          isCompanyId: true);

      logger.d(response.data);
      if (response.data['status'] == "success") {
        // isLoading.value = false;
        var data = jsonEncode(response.data);
        SoilDataSummary soilDataSummary;
        soilDataSummary = soilDataSummaryFromJson(data.toString());
        return soilDataSummary;
      } else {
        //   isLoading.value = false;
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
        return false;
      }
    } catch (error) {
      debugPrint(error.toString());
      // isLoading.value = false;
      if (error is DioException) {
        if (error.error is SocketException) {
          Fluttertoast.showToast(msg: "Internet not available");
        }
      }

      return null;
    }
  }
}
