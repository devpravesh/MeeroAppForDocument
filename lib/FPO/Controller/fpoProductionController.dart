import 'package:meerolink/FPO/Services/services.dart';
import 'package:meerolink/utils/Packages/storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FpoProductionControllerData extends GetxController {
  ScrollController? hideButtonController;
  String? year;
  String? season;
  String? crop;
  var inputValue;
  var fpoProductionItemdetails;
  var isCropDataLoading = true.obs;
  var isLoading = true.obs;
  var isDataLoading = true.obs;
  Dio dio = Dio();
  final SecureStorage secureStorage = SecureStorage();
  FPOServices fpoServices = FPOServices();

  //FPO PRODUCTION MODULE
  var fpoProductionList = List<dynamic>.empty(growable: true).obs;
  var filterYearsList = List<dynamic>.empty(growable: true).obs;
  var filterCropsList = List<dynamic>.empty(growable: true).obs;
  var filterSeasonList = List<dynamic>.empty(growable: true).obs;

  var filterYear = 0;
  var filterSeason = "";
  var filterCropId = 0;
  // String season = "";
  // String season = "";
  var productionDataResponse;
  var fpoStorageDataResponse;
  var fpoProductionFilterDataResponse;
  var showFilter = false.obs;

  getFpoProductionFilterData() async {
    fpoProductionFilterDataResponse =
        await fpoServices.apiFpoProductionFilterData();
    if (fpoProductionFilterDataResponse != null) {
      isLoading.value = false;
      filterCropsList.clear();
      filterSeasonList.clear();
      filterYearsList.clear();

      filterCropsList
          .addAll(fpoProductionFilterDataResponse.filterCropsName as Iterable);
      filterSeasonList
          .addAll(fpoProductionFilterDataResponse.filterSeasons as Iterable);
      filterYearsList
          .addAll(fpoProductionFilterDataResponse.filterYears as Iterable);
    } else {
      isLoading.value = false;
      fpoProductionFilterDataResponse = null;
    }
    return fpoProductionFilterDataResponse;
  }

  getFpoProductionData() async {
    productionDataResponse = await fpoServices.apiFpoProductionData(
        productionYear: filterYear, season: filterSeason, cropId: filterCropId);
    print('productionDataResponse is ${productionDataResponse}');
    if (productionDataResponse != null) {
      //  isLoading.value = false;
      isDataLoading.value = false;
      fpoProductionList.clear();
      fpoProductionList
          .addAll(productionDataResponse.fpoProduction as Iterable);
    } else {
      isDataLoading.value = false;
      productionDataResponse = null;
    }

    return productionDataResponse;
  }

  //FPO Storag List
  var cropsList = List<dynamic>.empty(growable: true).obs;
  var productionYearsList = List<dynamic>.empty(growable: true).obs;
  var seasonList = List<dynamic>.empty(growable: true).obs;

  var cropVarietyList = List<dynamic>.empty(growable: true).obs;

  var isCropSelected = false.obs;
  var isButtonLoading = false.obs;
  var isFPOProductionDataSuccessfullyAdded;

  getFpoStorageData() async {
    fpoStorageDataResponse = await fpoServices.apiFpoStorageData();
    if (fpoStorageDataResponse != null) {
      isLoading.value = false;

      cropsList.clear();
      productionYearsList.clear();
      seasonList.clear();

      cropsList.addAll(fpoStorageDataResponse.crops as Iterable);

      productionYearsList
          .addAll(fpoStorageDataResponse.productionYears as Iterable);
      seasonList.addAll(fpoStorageDataResponse.seasons as Iterable);
    } else {
      //   isLoading.value = false;
      isDataLoading.value = false;
      fpoStorageDataResponse = null;
    }

    return fpoStorageDataResponse;
  }

  int cropId = 0, companyId = 0, cropVarietyId = 0, productionYear = 0;

  int storageSeason = 0;
  TextEditingController rateController = TextEditingController();
  TextEditingController quantityController = TextEditingController();
  storeFpoProductionData() async {
    isFPOProductionDataSuccessfullyAdded =
        await fpoServices.apiStoreProductionData(
            cropId: cropId,
            cropVarietyId: cropVarietyId,
            season: storageSeason.toString(),
            productionYear: productionYear,
            quantity: double.parse(quantityController.text.toString()),
            rate: double.parse(rateController.text.toString()));
    if (isFPOProductionDataSuccessfullyAdded == true) {
      await getFpoProductionFilterData();
      await getFpoProductionData();
      isButtonLoading.value = false;
      Get.close(1);
    } else if (isFPOProductionDataSuccessfullyAdded == false) {
      isButtonLoading.value = false;
    } else {
      isButtonLoading.value = false;
    }
  }

  getFpoProductionItemDetail(int id) async {
    fpoProductionItemdetails =
        await fpoServices.apiFpoProductionItemDetails(id: id);

    if (fpoProductionItemdetails != null) {
      // debugPrint(fpoProductionItemdetails.cropName);
      isCropDataLoading.value = false;
      // var fpoProductionItemdetails;
      // var isCropDataLoading = true.obs;
      // getFpoProductionItemDetail(int id) async {
      //   fpoProductionItemdetails =
      //       await fpoServices.apiFpoProductionItemDetails(id: id);

      //   if (fpoProductionItemdetails != null) {
      //     debugPrint(fpoProductionItemdetails.cropName);
      //     isCropDataLoading.value = false;
      //   }
      // }
    }
  }
}
