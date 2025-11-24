import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/Stickering/services/stickeringservices.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:meerolink/utils/utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_qr_reader/flutter_qr_reader.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Stickering/Model/stickeringdetail.dart';
import '../../utils/Widget/qrreaderview.dart';
import 'Model/farmerPackagingIndex.dart' as fpk;
import 'Model/fpoForFarmerPackagingDropdown.dart' as fpolistforfarmer;

class FarmerPackagingController extends NetworkClient {
  final _dahboardController = Get.find<DashboardController>();
  var isFarmerPackagingLoading = true.obs;
  var isFPOdataLoading = true.obs;
  var farmerPackagingList = <fpk.Stickering>[].obs;
  var fPOForFarmerPackagingList = <fpolistforfarmer.Fpo>[].obs;
  var cropList = <fpolistforfarmer.Crop>[].obs;
  var cropVarietyList = <fpolistforfarmer.Cropvariety>[].obs;
  fpolistforfarmer.Cropvariety? selectedCropVarietyForDropDwon;
  // QrReaderViewController? _controller;
  var packhouseList = <fpolistforfarmer.Packhouse>[].obs;
  var farmblockForFarmerPackagingList = <fpolistforfarmer.FarmBlock>[].obs;
  GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  var showFilter = false.obs;
  @override
  void onInit() {
    super.onInit();
    // getFPOForFarmerPackaging();
    getFarmerPackagingList();
  }

  Future getFarmerPackagingList(
      {String toDate = "", String fromDate = ""}) async {
    isFarmerPackagingLoading(true);
    await get(
            url: ApiEndPoints.stickeringsFarmer,
            params: {
              "farmerId": _dahboardController.farmerId,
              "toDate": toDate,
              "fromDate": fromDate
            },
            isCompanyId: false)
        .then((value) {
      if (value.statusCode == 200) {
        if (value.data["status"] == "success") {
          farmerPackagingList.clear();
          var allStickersOfFarmer =
              fpk.farmerPackagingIndexModelFromJson(value.toString());
          farmerPackagingList(allStickersOfFarmer.stickerings);
          // allStickersOfFarmer.stickerings?.forEach((element) {
          // });
        }
      }
    });
    isFarmerPackagingLoading(false);
  }

  Future getFPOForFarmerPackaging() async {
    isFPOdataLoading(true);
    await get(
            url: ApiEndPoints.getFPOForFarmer,
            params: {
              "farmerId": _dahboardController.farmerId,
            },
            isCompanyId: false)
        .then((value) {
      if (value.statusCode == 200) {
        if (value.data["status"] == "success") {
          farmblockForFarmerPackagingList.clear();
          fPOForFarmerPackagingList.clear();
          var alldropdowndata = fpolistforfarmer
              .fpoForFarmerPackagingDropDownModelFromJson(value.toString());
          farmblockForFarmerPackagingList(alldropdowndata.farmBlock);
          fPOForFarmerPackagingList(alldropdowndata.fpo);
        }
      }
    });
    isFPOdataLoading(false);
  }

  var isPackagingLoading = false.obs;
  Future addPackaging(
      {var decfromsrno,
      dectosrno,
      cropid,
      cropvarietyid,
      farmblockid,
      packhouseid,
      packagingdate,
      batchOrSlotNo,
      expiryDate,
      companyId,
      ripeningDate}) async {
    try {
      isPackagingLoading(true);
      var packaging = await StickeringServices().addStickeringServices(
          decfromsrno,
          dectosrno,
          cropid,
          cropvarietyid,
          _dahboardController.farmerId,
          farmblockid,
          packhouseid,
          packagingdate,
          batchOrSlotNo,
          expiryDate,
          ripeningDate,
          companyId: companyId.toString());
    } finally {
      isPackagingLoading(false);
    }
  }

  RxList<StickeringDetailModel> stickeringDetailResponse =
      <StickeringDetailModel>[].obs;
  var ispkgdetailLoading = true.obs;

  Future getPackagingDetail(pkgId) async {
    ispkgdetailLoading(true);
    var packaging = await StickeringServices().stickeringDetailServices(pkgId);
    stickeringDetailResponse.assign(packaging);
    ispkgdetailLoading(false);
  }

  var bigStickerList;
  Future getBigStickerList(pkgId) async {
    ispkgdetailLoading(true);
    await get(
            url: "${ApiEndPoints.getBiggerStickerList}/$pkgId",
            params: {},
            isCompanyId: false)
        .then((value) {
      if (value.statusCode == 200) {
        if (value.data["status"] == "success") {
          bigStickerList = value.data;
        }
      }
    });
    ispkgdetailLoading(false);
  }

  Future addBigSticker({id, decodedfromSrNo, decodedTosrNo}) async {
    var value = await post(
        url: ApiEndPoints.addBiggerStickering,
        params: {
          "id": id,
          "decodedFromSrNo": decodedfromSrNo,
          "decodedToSrNo": decodedTosrNo,
          "createIP": _dahboardController.deviceimei,
          "createMachine": "Mobile"
        },
        isCompanyId: false);
    log(value.toString());
    if (value.statusCode == 200) {
      return value.data;
    } else {
      Fluttertoast.showToast(msg: value.statusCode.toString());
      return value.statusCode;
    }
  }

  ///? ._______________ Below For Scanning _____________.//!
  ///
  ///
  ///
  ///
  ///
  ///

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

  bool _showScanView = false;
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

  TextEditingController fromscansrnoencodedvalue = TextEditingController();
  TextEditingController toscansrnoencodedvalue = TextEditingController();
  var fromscansrnodecodedvalue;
  var toscansrnodecodedvalue;
  openmodal(context, forTo) async {
    if (false == await permission()) {
      return;
    }

    _showScanView = true;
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

  // String strTobase64(var result) {
  //   try {
  //     var value = Utils.getIdFromUrl(result);
  //     Codec<String, String> stringToBase64 = utf8.fuse(base64);
  //     if (value != null) {
  //       String decoded = stringToBase64.decode(value);
  //       return decoded;
  //     } else {
  //       Get.back();
  //       Get.snackbar("QR Not Valid".tr, "Please Scan Valid QR".tr,
  //           backgroundColor: Colors.red[400], colorText: Colors.white);
  //       return "";
  //     }
  //   } catch (e) {
  //     Get.back();
  //     log(e.toString());
  //     Get.snackbar("QR Not Valid".tr, "Please Scan Valid QR".tr,
  //         backgroundColor: Colors.red[400], colorText: Colors.white);
  //     return "";
  //   }
  // }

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
            completer.complete(result);
          },
        );
      },
    );
    return completer.future;
  }
}
