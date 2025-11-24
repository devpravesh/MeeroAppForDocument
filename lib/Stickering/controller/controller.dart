// ignore_for_file: prefer_typing_uninitialized_variables

import 'dart:async';
import 'dart:convert';
import 'dart:developer';

// import 'package:MeeroSure/Services/services.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:meerolink/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// import 'package:flutter_qr_reader/flutter_qr_reader.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:meerolink/Stickering/Model/stickeringdetail.dart';
import '../../utils/Widget/qrreaderview.dart';
import '../Model/farmandcropvariety.dart';
import '../Model/feedbackdetail.dart';
import '../Model/feedbackmodel.dart';
import '../Model/packaging_detail.dart' as pkg;
import '../Model/stickering.dart';
import '../Model/stickering_fpo_model.dart';
import '../services/stickeringservices.dart';

// ignore: constant_identifier_names
enum SubOption { Sequence, Random }

class StickeringController extends NetworkClient {
  // final SecureStorage secureStorage = SecureStorage();
  var showFilter = false.obs;
  var showFilterForFeedBackList = false.obs;
  RxList<StickeringModel> stickeringListResponse = <StickeringModel>[].obs;

  RxList<StickeringCategoryModel> stickeringCategoryListResponse =
      <StickeringCategoryModel>[].obs;
  RxList<FarmerCropPackhouseModel> farmerCropAndPackhouseResponse =
      <FarmerCropPackhouseModel>[].obs;
  RxList<StickeringDetailModel> stickeringDetailResponse =
      <StickeringDetailModel>[].obs;
  TextEditingController fromscansrnoencodedvalue = TextEditingController();
  TextEditingController toscansrnoencodedvalue = TextEditingController();
  TextEditingController mainQRCodeController = TextEditingController();
  TextEditingController subQRCountController = TextEditingController();

  var fromscansrnodecodedvalue;
  var toscansrnodecodedvalue;
  // QrReaderViewController? _controller;
  GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  var isLoading = false.obs;
  var isstickeringLoading = false.obs;
  var fname;
  var lname;
  var title;
  var userid;
  var token;
  var companyId;

  Future getStickering(var fromdate, todate) async {
    // await Services().stickeringServices();
    try {
      isstickeringLoading(true);
      var stickering =
          await StickeringServices().stickeringServices(fromdate, todate);
      log(stickering.toString(), name: "List of meeTags");
      stickeringListResponse.assign(stickering);
    } finally {
      isstickeringLoading(false);
    }
  }

  Future getstickeringsCategory(var fromdate, todate) async {
    try {
      isstickeringLoading(true);
      var stickering =
          await StickeringServices().getstickeringsCategory(fromdate, todate);
      // log(stickering);
      stickeringCategoryListResponse.assign(stickering);
    } finally {
      isstickeringLoading(false);
    }
  }

  Future getStickeringDetail(var stickeringId) async {
    // await Services().stickeringServices();
    try {
      isstickeringLoading(true);
      var stickering =
          await StickeringServices().stickeringDetailServices(stickeringId);
      stickeringDetailResponse.assign(stickering);
    } finally {
      isstickeringLoading(false);
    }
  }

  var stickeringCategoryDetailResponse;
  // var stickeringCategoryDetailResponse;
  Future getCategoryStickeringDetail(var stickeringId) async {
    // await Services().stickeringServices();
    try {
      isstickeringLoading(true);
      await get(
              url: "/stickerings/viewCategory/$stickeringId",
              params: {},
              isCompanyId: false)
          .then((value) {
        stickeringCategoryDetailResponse =
            pkg.packagingDetailModelFromJson(value.toString());
      });
    } catch (e) {
      log(e.toString());
    } finally {
      isstickeringLoading(false);
    }
  }

  Future addstickering(
      {var decfromsrno,
      dectosrno,
      cropid,
      cropvarietyid,
      farmerid,
      farmblockid,
      packhouseid,
      packagingdate,
      batchOrSlotNo,
      expiryDate,
      ripeningDate}) async {
    // await Services().stickeringServices();
    try {
      // log("conttrl");

      isstickeringLoading(true);
      var stickering = await StickeringServices().addStickeringServices(
          decfromsrno,
          dectosrno,
          cropid,
          cropvarietyid,
          farmerid,
          farmblockid,
          packhouseid,
          packagingdate,
          batchOrSlotNo,
          expiryDate,
          ripeningDate);
      // stickeringDetailResponse.assign(stickering);
    } finally {
      isstickeringLoading(false);
    }
  }

  Future getfarmerCropAndPackhouseDetail() async {
    try {
      isLoading(true);
      var resp = await StickeringServices().farmerscropandPackhouseServices();
      farmerCropAndPackhouseResponse.assign(resp);
    } finally {
      isLoading(false);
    }
  }

  bool _showScanView = false;
  // Future stopScan() async {
  //   if (_controller != null) {
  //     await _controller?.stopCamera();
  //     _showScanView = false;
  //   }
  // }

  // Future startScan() async {
  //   assert(_controller != null);
  //   _controller?.startCamera((String result, _) async {
  //     await stopScan();
  //     showDialog(
  //       context: scaffoldKey.currentContext!,
  //       builder: (context) {
  //         return AlertDialog(
  //           title: Text('scan result'.tr),
  //           content: Text(result),
  //         ).build(context);
  //       },
  //     );
  //   });
  // }

  Future<bool> permission() async {
    if (_openAction) return false;
    _openAction = true;
    var status = await Permission.camera.status;
    print(status);
    if (status.isDenied || status.isPermanentlyDenied) {
      status = await Permission.camera.request();
      print(status);
    }

    if (status.isRestricted) {
      await Future.delayed(const Duration(seconds: 3));
      openAppSettings();
      _openAction = false;
      return false;
    }

    if (!status.isGranted) {
      _openAction = false;
      return false;
    }
    _openAction = false;
    return true;
  }

  bool _openAction = false;
  openmodal(context, forTo) async {
    if (false == await permission()) {
      return;
    }

    //   // setState(() {
    _showScanView = true;
    //   // });
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) {
        return QrcodeReaderView(onScan: (result) async {
          log(result, name: "AfterScan");
          if (result.isNotEmpty && Utils.getIdFromUrl(result) != null) {
            var decvalue = Utils.strTobase64(result);
            var encvalue = strTobase64encode(decvalue);
            forTo != true
                ? fromscansrnodecodedvalue = decvalue
                : toscansrnodecodedvalue = decvalue;
            log(decvalue.toString(), name: "decoded wala");
            log(encvalue.toString(), name: "encoded wala");
            forTo != true
                ? fromscansrnoencodedvalue.text = encvalue
                : toscansrnoencodedvalue.text = encvalue;

            Navigator.of(context).pop();
          } else {
            Fluttertoast.showToast(msg: "Please Scan Valid QR".tr);
          }
        });
        // );
      },
    ).then((value) async {
      // await stopScan();
    });
  }

  Future<String?> openQRScanner(context) async {
    if (false == await permission()) {
      return null;
    }

    Completer<String?> completer = Completer<String?>();

    _showScanView = true;
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) {
        return QrcodeReaderView(
          onScan: (result) async {
            log(result, name: "From openQRScanner()");
            // Navigator.of(context).pop();
            completer.complete(result);
          },
        );
      },
    );
    // _showScanView = false;
    // stopScan();
    return completer.future;
  }

  Future<void> scanMainQRcode(ctx) async {
    String? scannedValue = await openQRScanner(ctx);
    Navigator.of(ctx).pop();
// if(scannedValue != null || scannedValue.isBlank){

// }
    log(scannedValue.toString(), name: "FromMainQRFunc");
    if (scannedValue != null && scannedValue.isNotEmpty) {
      if (Utils.getIdFromUrl(scannedValue) != null) {
        try {
          var value = Utils.getIdFromUrl(scannedValue);
          mainQRCodeController.text = value!;
        } on Exception catch (e) {
          Fluttertoast.showToast(msg: e.toString());
        }
      } else {
        Fluttertoast.showToast(msg: "Please Scan Valid QR".tr);
      }
    } else {
      Fluttertoast.showToast(msg: "Please Scan Valid QR".tr);
    }
  }

  RxList totalsubmeeTags = [].obs;
  void getTotalScannedQr(String value) {
    var str = Uri.parse(value);
    log(str.toString());
    // Check if the query parameters contain 'id'
    if (str.queryParameters.containsKey('id')) {
      var idValue = str.queryParameters['id'];
      log(idValue.toString());

      // Check if the id is not already in the list
      if (!totalsubmeeTags.contains(idValue)) {
        totalsubmeeTags.add(idValue);
        HapticFeedback.heavyImpact();
      } else {
        // Handle the case when the id is already in the list
      }
    } else {
      Fluttertoast.showToast(msg: "Please Scan Valid QR".tr);
      // Handle the case when 'id' is not present in the QR code
    }
    // log(totalsubmeeTags.toString());
  }

  void addPackagingOfcategory({
    required String decodedFromSrNo,
    required String decodedToSrNo,
    required String cropId,
    required String cropVarietyId,
    required String packagingDate,
    required String packhouseId,
    required String batchLotNo,
    required String expiryDate,
    required String subQRCount,
    required SubOption subOption,
    required String decodedFromSrNoSub,
    required String decodedToSrNoSub,
    required String decodedSubStr,
  }) async {
    String subOptionString = subOption.toString().split('.').last;
    await post(
        url: ApiEndPoints.addcategorystickering,
        isCompanyId: true,
        params: {
          "decodedFromSrNo": decodedFromSrNo,
          "decodedToSrNo": decodedToSrNo,
          "cropId": cropId,
          "cropVarietyId": cropVarietyId,
          "packagingDate": packagingDate,
          "packhouseId": packhouseId,
          "batchLotNo": batchLotNo,
          "expiryDate": expiryDate,
          "subQRCount": subQRCount,
          "subOption": subOptionString,
          "decodedFromSrNoSub":
              subOption == SubOption.Sequence ? decodedFromSrNoSub : "",
          "decodedToSrNoSub":
              subOption == SubOption.Sequence ? decodedToSrNoSub : "",
          "decodedSubStr": subOption == SubOption.Random ? decodedSubStr : "",
          "createIP": "127.8.8.0",
          "createMachine": "Mobile",
        }).then((value) {
      log(value.toString(), name: "From API");
      if (value.data['status'] == "success") {
        Get.back();
        Fluttertoast.showToast(msg: value.data['msg'].toString());
      } else if (value.data['status'] == "error") {
        Fluttertoast.showToast(msg: value.data['msg'].toString());
      }
    });
  }

  String getAlldecodedvalueInString() {
    List<String> decodedList = totalsubmeeTags.map((base64String) {
      List<int> bytes = base64.decode(base64String);
      return utf8.decode(bytes);
    }).toList();

    return (decodedList.join(","));
  }

  // String strTobase64(var result) {
  //   try {
  //     var value = Utils.getIdFromUrl(result);
  //     Codec<String, String> stringToBase64 = utf8.fuse(base64);
  //     String decoded = stringToBase64.decode(value);
  //     return decoded;
  //   } catch (e) {
  //     Get.back();
  //     log(e.toString());
  //     Get.snackbar("QR Not Valid".tr, "Please Scan Valid QR".tr,
  //         backgroundColor: Colors.red[400], colorText: Colors.white);
  //     return "";
  //   }
  // }

  String strTobase64fordetail(var result) {
    try {
      // var value = result.split("id=");
      Codec<String, String> stringToBase64 = utf8.fuse(base64);
      String decoded = stringToBase64.decode(result);
      return decoded;
    } on Exception catch (e) {
      log(e.toString());
      return "NA";
    }
  }

  String strTobase64encode(var result) {
    try {
      // var value = result.split("id=");
      Codec<String, String> stringToBase64 = utf8.fuse(base64);
      String encoded = stringToBase64.encode(result);
      return encoded;
    } on Exception catch (e) {
      // Get.back();
      log(e.toString());
      Get.snackbar("QR Not Valid".tr, "Please Scan Valid QR".tr);
      return "";
    }
  }

  var isloadingfeedback = false.obs;

  RxList<FeedbacklistModel> feedbackListResp = <FeedbacklistModel>[].obs;
  RxList<FeedbackdetailModel> feedbackDetailResp = <FeedbackdetailModel>[].obs;

  Future getFeedback({var fromdate, todate}) async {
    try {
      isloadingfeedback(true);
      var stickering = await StickeringServices()
          .feedbacklistServices(fromdate: fromdate, todate: todate);
      feedbackListResp.assign(stickering);
    } catch (e) {
      log(e.toString());
    } finally {
      isloadingfeedback(false);
    }
  }

  Future getFeedbackDetail(var feedbackid) async {
    feedbackDetailResp.clear();
    // await Services().stickeringServices();
    try {
      isloadingfeedback(true);
      var stickering =
          await StickeringServices().feedbackDetailServices(feedbackid);
      feedbackDetailResp.assign(stickering);
      // log(feedbackDetailResp[0].farmer.toString());
    } catch (e) {
      log("$e");
    } finally {
      isloadingfeedback(false);
    }
  }
}
