import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

import '../../utils/network_service/api_endpoints.dart';
import '../../utils/network_service/api_params.dart';
import '../../utils/network_service/network_client.dart';
import '../model/bmc_data.dart';
import '../model/bmc_dataList.dart';
import '../model/pie_chart.dart';

class BMCController extends NetworkClient {
  final dateController = TextEditingController();
  final fromTimeController = TextEditingController();
  final toTimeController = TextEditingController();

  var bmcData = List<dynamic>.empty(growable: true).obs;
  var gridList = <PercentagePieChart>[];
  var compressorList = <PercentagePieChart>[];
  var gridCompressorList = List<dynamic>.empty(growable: true).obs;
  // List<dynamic>.empty(growable: true).obs;

  BMCDataModel? bmcDataModel;

  var isBMCDataLoading = false.obs;
  var bMCDataSuccessState = false.obs;
  var bMCDataServerError = false.obs;

  String formattedStartTime = '';
  String formattedEndTime = '';
  String date = '';

  int bmcId = 0;
  TimeOfDay? fromTime;
  TimeOfDay? toTime;
  DateTime? dateTime;

  var bmcIdForWeatherLocation = '';
  var bmcNameForWeatherLocation = '';
  var bmcName = '';

  bmcDetailsInitValues() {
    isBMCDataLoading = false.obs;
    bMCDataSuccessState = false.obs;
    bMCDataServerError = false.obs;
    bmcData.clear();
    gridList.clear();
    compressorList.clear();
    gridCompressorList.clear();
    dateController.clear();
    fromTimeController.clear();
    toTimeController.clear();
    formattedStartTime = '';
    formattedEndTime = '';
    date = '';
    bmcId = 0;
    fromTime = null;
    toTime = null;
    dateTime = null;
    bmcIdForWeatherLocation = '';
    bmcNameForWeatherLocation = '';
    bmcName = '';
  }

  //Get bmcData
  Future getBMCData() async {
    bmcData.clear();
    gridCompressorList.clear();
    gridList.clear();
    compressorList.clear();
    bmcIdForWeatherLocation = '';
    bmcNameForWeatherLocation = '';
    Map<String, dynamic> data = {};
    data[ApiParams.bmcId] = bmcId;
    data[ApiParams.recordDate] = date;
    data[ApiParams.fromTime] = formattedStartTime;
    data[ApiParams.toTime] = formattedEndTime;

    await get(
            url: ApiEndPoints.bmcDataDashboard,
            params: data,
            isCompanyId: false)
        .then((value) {
      bmcDataModel = bMCDataModelFromJson(value.toString());
      if (bmcDataModel!.status == "success") {
        bmcData.addAll(bmcDataModel!.bmcData as Iterable);
        if (bmcData.isNotEmpty) {
          bmcIdForWeatherLocation = bmcId.toString();
          bmcNameForWeatherLocation = bmcName;
        }
        gridCompressorList.addAll(bmcDataModel!.gridCompressor as Iterable);

        gridList.add(PercentagePieChart(
            'ON',
            double.parse(bmcDataModel!.gridCompressor![0].gridOnPerc ?? '0'),
            Colors.green));
        gridList.add(PercentagePieChart(
            'OFF',
            double.parse(bmcDataModel!.gridCompressor![0].gridOffPerc ?? '0'),
            Colors.red));
        compressorList.add(PercentagePieChart(
            'ON',
            double.parse(
                bmcDataModel!.gridCompressor![0].compressorOnPerc ?? '0'),
            Colors.green));

        compressorList.add(PercentagePieChart(
            'OFF',
            double.parse(
                bmcDataModel!.gridCompressor![0].compressorOffPerc ?? '0'),
            Colors.red));

        isBMCDataLoading.value = false;
        bMCDataServerError.value = false;
      } else {
        debugPrint('value is ${value.data['msg']}');
        isBMCDataLoading.value = false;
        bMCDataServerError.value = false;
      }
    }).catchError((err) {
      Fluttertoast.showToast(msg: 'server error');
      isBMCDataLoading.value = false;
      bMCDataServerError.value = true;
    });
  }

//Index
  // var nextdataIsLoading = false.obs;
  // var lastPage = false;
  // RxInt currentPage = 1.obs;
  // var bmcCustomerList = List<dynamic>.empty(growable: true).obs;
  // BMCCustomerList? bmcCustomerListModel;
  // var isListLoading = false.obs;
  // var bmcListError = false.obs;

  // updatePage() async {
  //   if (!lastPage) {
  //     nextdataIsLoading(true);
  //     currentPage++;
  //     try {
  //       await getBMCCustomerList(clearPrevValue: false);
  //     } catch (error) {
  //       nextdataIsLoading(false);
  //     }

  //     nextdataIsLoading(false);
  //   }
  // }

  // getBMCCustomerList({required bool clearPrevValue}) async {
  //   Map<String, dynamic> data = {};
  //   //data[ApiParams.page] = currentPage.value;
  //   await get(url: ApiEndPoints.getBMCList, params: data, isCompanyId: false)
  //       .then((value) {
  //     if (clearPrevValue) {
  //       bmcCustomerList.clear();
  //     }

  //     bmcCustomerListModel = bMCCustomerListFromJson(value.toString());
  //     if (bmcCustomerListModel!.status == "success") {
  //       bmcCustomerList.addAll(bmcCustomerListModel!.bmc as Iterable);
  //       lastPage = bmcCustomerListModel!.lastPage ?? false;
  //       customerCount = bmcCustomerListModel!.totalCount ?? 0;

  //       isListLoading.value = false;
  //       bmcListError.value = false;
  //       debugPrint('value is ${value.toString()}');
  //     } else {
  //       debugPrint('value is ${value.toString()}');
  //       isListLoading.value = false;
  //       bmcListError.value = false;
  //     }
  //   }).catchError((err) {
  //     Fluttertoast.showToast(msg: 'server error');
  //     isListLoading.value = false;
  //     bmcListError.value = true;
  //   });
  // }

  //Get BMC DropDown

  var bmcListDataLoading = false.obs;
  var bmcListDataError = false.obs;
  BmcListDataModel? bmcListDataModel;
  var bmcList = List<dynamic>.empty(growable: true).obs;

  // int companyId = 0;

  bmcDataInit() {
    bmcListDataError.value = false;
    bmcListDataModel = null;
    bmcList.clear();
  }

  getBmcList() async {
    Map<String, dynamic> data = {};
    // data[ApiParams.companyId] = companyId;
    await get(
            url: ApiEndPoints.getBMCMappingDetails,
            params: data,
            isCompanyId: true)
        .then((value) {
      bmcListDataModel = bmcListDataModelFromJson(value.toString());
      if (bmcListDataModel!.status == "success") {
        bmcList.addAll(bmcListDataModel!.bmc as Iterable);

        bmcListDataLoading.value = false;
        bmcListDataError.value = false;
        debugPrint('value is ${value.toString()}');
      } else {
        debugPrint('value is ${value.toString()}');
        bmcListDataLoading.value = false;
        bmcListDataError.value = true;
      }
    }).catchError((err) {
      Fluttertoast.showToast(msg: 'server error');
      bmcListDataLoading.value = false;
      bmcListDataError.value = true;
    });
  }
}
