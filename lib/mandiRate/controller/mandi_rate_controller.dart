import 'package:meerolink/mandiRate/model/addItemtoWatchList.dart';
import 'package:meerolink/mandiRate/model/district.dart';
import 'package:meerolink/mandiRate/model/grade.dart';
import 'package:meerolink/mandiRate/model/mandi.dart';
import 'package:meerolink/mandiRate/model/mandiRateDetailsModel.dart';
import 'package:meerolink/mandiRate/model/mandiRateFilter.dart';
import 'package:meerolink/mandiRate/model/mandi_commodities.dart';
import 'package:meerolink/mandiRate/model/removeItemFromWatchList.dart';
import 'package:meerolink/mandiRate/model/state_commodity.dart';
import 'package:meerolink/mandiRate/model/variety.dart';
import 'package:meerolink/mandiRate/model/watchListMandiRateModel.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/api_params.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:meerolink/mandiRate/model/mandiRateFilter.dart' as mf;

class MandiRateController extends NetworkClient {
  int selectedIndex = -1;
  bool isError = false;
  String yesterday = 'yesterday'.tr;
  String lastWeek = 'last7Days'.tr;
  String lastFifteenDays = 'last15Days'.tr;
  String lastMonth = 'last1Month'.tr;
  String custom = 'custom'.tr;

  List<String> filterList = [];

  TextEditingController commodityController = TextEditingController();
  TextEditingController startDateController = TextEditingController();
  TextEditingController endDateController = TextEditingController();

  late StateCommodityModel stateCommodity;
  late DistrictModel districtModel;
  late MandiModel mandiModel;
  late VarietyModel varietyModel;
  late GradeModel gradeModel;
  late MandiCommoditiesModel mandiCommoditiesModel;
  late AddItemToWatchListModel addItemToWatchListModel;
  late RemoveItemToWatchListModel removeItemFromWatchListModel;
  late WatchListMandiRateModel watchListMandiRateModel;
  late MandiRateFilterDataModel mandiRateFilterDataModel;
  MandiRateDetailsModel? mandiRateDetailsModel;

  var stateList = List<dynamic>.empty(growable: true).obs;
  var cropList = List<dynamic>.empty(growable: true).obs;
  var districtList = List<dynamic>.empty(growable: true).obs;
  var mandiList = List<dynamic>.empty(growable: true).obs;
  var varietyList = List<dynamic>.empty(growable: true).obs;
  var gradeList = List<dynamic>.empty(growable: true).obs;
  var mandiCommoditiesList = List<dynamic>.empty(growable: true).obs;
  var watchListMandiRate = List<dynamic>.empty(growable: true).obs;
  var mandiRateFilterList = List<mf.Data>.empty(growable: true).obs;

  int stateId = 0, watchListPostId = 0, removeWatchListItemId = 0;
  String commodity = '',
      // variety = '',
      // market = '',
      // grade = '',
      districtId = '',
      // district = '',
      fromDate = '',
      toDate = '',
      mandiRateDetailId = '';

  int districtSelectedIndex = -1,
      mandiSelectedIndex = -1,
      varietySelectedIndex = -1,
      gradeSelectedIndex = -1;

  var district = ''.obs;
  var market = ''.obs;
  var variety = ''.obs;
  var grade = ''.obs;

  var isDistrictLoading = false.obs;
  var isMandiLoading = false.obs;
  var isVarietyLoading = false.obs;
  var isGradeLoading = false.obs;
  var isMandiCommoditiesLoading = false.obs;
  var isWatchListLoading = true.obs;
  var isFilterDataLoading = true.obs;
  var isMandiRateDetailsLoading = true.obs;
  var isGraphSelected = false.obs;

  var option = ''.obs;

  var filterGrade = ''.obs;
  var filterVariety = ''.obs;
  var filterMarket = ''.obs;
  var filterDistrict = ''.obs;

  var tempFilterGrade = ''.obs;
  var tempFilterVariety = ''.obs;
  var tempFilterMarket = ''.obs;
  var tempFilterDistrict = ''.obs;

  clearChip() {
    tempFilterGrade.value = '';
    tempFilterVariety.value = '';
    tempFilterMarket.value = '';
    tempFilterDistrict.value = '';
    filterGrade.value = '';
    filterVariety.value = '';
    filterMarket.value = '';
    filterDistrict.value = '';
  }

//Get stateCropList
  Future<bool> getStateCropList() async {
    bool returnValue = false;
    Map<String, dynamic> data = {};

    await get(
            url: ApiEndPoints.getStateAndCommodity,
            params: data,
            isCompanyId: false)
        .then((value) {
      stateCommodity = stateCommodityFromJson(value.toString());
      if (stateCommodity.status == "success") {
        stateList.clear();
        cropList.clear();
        stateList.addAll(stateCommodity.state as Iterable);
        cropList.addAll(stateCommodity.commodity as Iterable);
        returnValue = true;
        isError = false;
      } else {
        Fluttertoast.showToast(msg: stateCommodity.status ?? 'Error');
        returnValue = false;
        isError = false;
      }
    }).catchError((error) {
      debugPrint('Error in getStateAndCommodity is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
      isError = true;
      //return null;
    });
    return returnValue;
  }

//Get districtList
  Future getDistrictList() async {
    Map<String, dynamic> data = {};
    print(stateId);
    await get(
            url: ApiEndPoints.getDistrictByState,
            params: data,
            isCompanyId: false,
            id: stateId.toString())
        .then((value) {
      districtModel = districtModelFromJson(value.toString());
      if (districtModel.status == "success") {
        districtList.clear();
        districtList.addAll(districtModel.district as Iterable);
        isDistrictLoading.value = false;
        isError = false;
        return true;
      } else {
        Fluttertoast.showToast(msg: districtModel.status ?? 'Error');
        isDistrictLoading.value = false;
        isError = false;
        return false;
      }
    }).catchError((error) {
      isError = true;
      debugPrint('Error in getStateAndCommodity is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
      isDistrictLoading.value = false;
      return false;
    });
  }

//Get mandiList
  Future getMandiList() async {
    Map<String, dynamic> data = {};

    await get(
            url: ApiEndPoints.getMandiByDistrict,
            params: data,
            isCompanyId: false,
            id: districtId.toString())
        .then((value) {
      mandiModel = mandiModelFromJson(value.toString());
      if (mandiModel.status == "success") {
        mandiList.clear();
        mandiList.addAll(mandiModel.mandi as Iterable);
        isMandiLoading.value = false;
        isError = false;
        return true;
      } else {
        Fluttertoast.showToast(msg: mandiModel.status ?? 'Error');
        isMandiLoading.value = false;
        isError = false;
        return false;
      }
    }).catchError((error) {
      isError = true;
      debugPrint('Error in getStateAndCommodity is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
      isMandiLoading.value = false;
      return false;
    });
  }

//Get variety
  Future getVariety() async {
    Map<String, dynamic> data = {};
    data[ApiParams.commodity] = commodity;

    await get(
      url: ApiEndPoints.getVarietyByCommodity,
      params: data,
      isCompanyId: false,
    ).then((value) {
      varietyModel = varietyModelFromJson(value.toString());
      if (varietyModel.status == "success") {
        varietyList.clear();
        varietyList.addAll(varietyModel.variety as Iterable);
        isVarietyLoading.value = false;
        return true;
      } else {
        Fluttertoast.showToast(msg: varietyModel.status ?? 'Error');
        isVarietyLoading.value = false;
        return false;
      }
    }).catchError((error) {
      debugPrint('Error in getStateAndCommodity is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
      isVarietyLoading.value = false;
      return false;
    });
  }

//Get Grade
  Future getGrade() async {
    Map<String, dynamic> data = {};
    data[ApiParams.variety] = variety.value;

    await get(
      url: ApiEndPoints.getGradeByVariety,
      params: data,
      isCompanyId: false,
    ).then((value) {
      gradeModel = gradeModelFromJson(value.toString());
      if (gradeModel.status == "success") {
        gradeList.clear();
        gradeList.addAll(gradeModel.grade as Iterable);
        isGradeLoading.value = false;
        return true;
      } else {
        Fluttertoast.showToast(msg: gradeModel.status ?? 'Error');
        isGradeLoading.value = false;
        return false;
      }
    }).catchError((error) {
      debugPrint('Error in getStateAndCommodity is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
      isGradeLoading.value = false;
      return false;
    });
  }

//Get Mandi Commodities

  Future getMandiCommodities() async {
    Map<String, dynamic> data = {};
    data[ApiParams.commodity] = commodity;
    data[ApiParams.stateId] = stateId;

    data[ApiParams.districtId] = districtId;
    data[ApiParams.market] = market.value;
    data[ApiParams.variety] = variety.value;
    data[ApiParams.grade] = grade.value;

    await get(
      url: ApiEndPoints.getMandiCommodities,
      params: data,
      isCompanyId: false,
    ).then((value) {
      mandiCommoditiesModel = mandiCommoditiesModelFromJson(value.toString());
      if (mandiCommoditiesModel.status == "success") {
        mandiCommoditiesList.clear();
        mandiCommoditiesList.addAll(mandiCommoditiesModel.data as Iterable);
        isMandiCommoditiesLoading.value = false;
      } else {
        Fluttertoast.showToast(msg: mandiCommoditiesModel.status ?? 'Error');
        isMandiCommoditiesLoading.value = false;
      }
    }).catchError((error) {
      debugPrint('Error in getMandiCommodities is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
      isMandiCommoditiesLoading.value = false;
    });
  }

  Future getWatchListMandiRate() async {
    Map<String, dynamic> data = {};

    await get(
      url: ApiEndPoints.getWatchListMandiRate,
      params: data,
      isCompanyId: false,
    ).then((value) {
      watchListMandiRateModel =
          watchListMandiRateModelFromJson(value.toString());
      if (watchListMandiRateModel.status == "success") {
        watchListMandiRate.clear();
        watchListMandiRate.addAll(watchListMandiRateModel.data as Iterable);
        isWatchListLoading.value = false;
        isError = false;
      } else {
        Fluttertoast.showToast(msg: watchListMandiRateModel.status ?? 'Error');
        isWatchListLoading.value = false;
        isError = false;
      }
    }).catchError((error) {
      debugPrint('Error in getWatchListMandiRate is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
      isWatchListLoading.value = false;
      isError = true;
    });
  }

  Future addItemToWatchListMandiRate() async {
    Map<String, dynamic> data = {};
    data[ApiParams.id] = watchListPostId;

    await post(
      url: ApiEndPoints.addWatchListMandiRate,
      params: data,
      isCompanyId: false,
    ).then((value) async {
      addItemToWatchListModel =
          addItemToWatchListModelFromJson(value.toString());
      if (addItemToWatchListModel.status == "success") {
        Fluttertoast.showToast(
            msg: addItemToWatchListModel.msg ?? '',
            // timeInSecForIosWeb: 3,
            backgroundColor: Colors.black,
            textColor: Colors.white);

        await getMandiCommodities();
        isWatchListLoading.value = true;
        await getWatchListMandiRate();
      } else {
        Fluttertoast.showToast(msg: addItemToWatchListModel.status ?? 'Error');
        isMandiCommoditiesLoading.value = false;
      }
    }).catchError((error) {
      isMandiCommoditiesLoading.value = false;
      debugPrint('Error in addItemtoWatchList is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
    });
  }

  Future removeItemFromWatchListMandiRate() async {
    Map<String, dynamic> data = {};

    await post(
            url: ApiEndPoints.removeWatchListMandiRate,
            params: data,
            isCompanyId: false,
            id: removeWatchListItemId.toString())
        .then((value) async {
      removeItemFromWatchListModel =
          removeItemToWatchListModelFromJson(value.toString());
      if (removeItemFromWatchListModel.status == "success") {
        Fluttertoast.showToast(
            msg: removeItemFromWatchListModel.msg ?? '', timeInSecForIosWeb: 3);
        isWatchListLoading.value = true;
        await getWatchListMandiRate();
      } else {
        Fluttertoast.showToast(
            msg: removeItemFromWatchListModel.status ?? 'Error');
      }
    }).catchError((error) {
      debugPrint('Error in removeWatchListMandiRate is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
    });
  }

  Future getMandiRateFilterData() async {
    Map<String, dynamic> data = {};
    data[ApiParams.id] = mandiRateDetailId;
    data[ApiParams.option] = option.value == 'yesterday'.tr
        ? 'Yesterday'
        : option.value == 'last7Days'.tr
            ? 'Last 7 Days'
            : option.value == 'last15Days'.tr
                ? 'Last 15 Days'
                : option.value == 'last1Month'.tr
                    ? 'Last 1 Month'
                    : 'Custom';
    data[ApiParams.fromDate] = fromDate;
    data[ApiParams.toDate] = toDate;
    await get(
      url: ApiEndPoints.getMandiRateDataForId,
      params: data,
      isCompanyId: false,
    ).then((value) {
      mandiRateFilterDataModel =
          mandiRateFilterDataModelFromJson(value.toString());
      if (mandiRateFilterDataModel.status == "success") {
        mandiRateFilterList.clear();
        mandiRateFilterList
            .addAll(mandiRateFilterDataModel.data as Iterable<mf.Data>);
        isFilterDataLoading.value = false;
      } else {
        Fluttertoast.showToast(msg: watchListMandiRateModel.status ?? 'Error');
        isFilterDataLoading.value = false;
      }
    }).catchError((error) {
      debugPrint('Error in getWatchListMandiRate is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(
          msg: error.toString(),
        );
      }
      isFilterDataLoading.value = false;
    });
  }

  Future getMandiRateDetails() async {
    Map<String, dynamic> data = {};

    await get(
            url: ApiEndPoints.getMandiRateDetailData,
            params: data,
            isCompanyId: false,
            id: mandiRateDetailId)
        .then((value) {
      mandiRateDetailsModel = mandiRateDetailsModelFromJson(value.toString());
      if (mandiRateDetailsModel!.status == "success") {
        isMandiRateDetailsLoading.value = false;
      } else {
        Fluttertoast.showToast(msg: mandiRateDetailsModel!.status ?? 'Error');
        isMandiRateDetailsLoading.value = false;
      }
    }).catchError((error) {
      debugPrint('Error in getWatchListMandiRate is ${error}');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
      isMandiRateDetailsLoading.value = false;
    });
  }
}
