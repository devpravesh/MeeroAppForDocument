import 'package:meerolink/Farmer/services/farmer_services.dart';
import 'package:meerolink/utils/Packages/storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FarmerProductionController extends GetxController {
  String? year;
  String? season;
  String? crop;
  var farmerProductionItemdetails;
  var isCropDataLoading = true.obs;
  var isLoading = true.obs;
  var isDataLoading = true.obs;
  var showFilter = false.obs;
  Dio dio = Dio();
  final SecureStorage secureStorage = SecureStorage();
  FarmerServices farmerServices = FarmerServices();

  //Farmer PRODUCTION MODULE
  var farmerProductionList = List<dynamic>.empty(growable: true).obs;
  var filterYearsList = List<dynamic>.empty(growable: true).obs;
  var filterCropsList = List<dynamic>.empty(growable: true).obs;
  var filterSeasonList = List<dynamic>.empty(growable: true).obs;

  var filterYear = 0;
  var filterSeason = "";
  var filterCropId = 0;
  // String season = "";
  // String season = "";
  var productionDataResponse;
  var farmerStorageDataResponse;
  var farmerProductionFilterDataResponse;

  getFarmerProductionFilterData() async {
    farmerProductionFilterDataResponse =
        await farmerServices.apiFarmerProductionFilterData();
    if (farmerProductionFilterDataResponse != null) {
      filterCropsList.clear();
      filterSeasonList.clear();
      filterYearsList.clear();

      filterCropsList.addAll(
          farmerProductionFilterDataResponse.filterCropsName as Iterable);
      filterSeasonList
          .addAll(farmerProductionFilterDataResponse.filterSeasons as Iterable);
      filterYearsList
          .addAll(farmerProductionFilterDataResponse.filterYears as Iterable);
      isLoading.value = false;
    } else {
      isLoading.value = false;
      farmerProductionFilterDataResponse = null;
    }
    return farmerProductionFilterDataResponse;
  }

  getFarmerProductionData() async {
    productionDataResponse = await farmerServices.apiFarmerProductionData(
        productionYear: filterYear, season: filterSeason, cropId: filterCropId);
    print('productionDataResponse is ${productionDataResponse.toString()}');
    if (productionDataResponse != null) {
      farmerProductionList.clear();
      farmerProductionList
          .addAll(productionDataResponse.farmerProduction as Iterable);
      isDataLoading.value = false;
      isLoading.value = false;
    } else {
      isDataLoading.value = false;
      productionDataResponse = null;
      isLoading.value = false;
    }

    return productionDataResponse;
  }

  //Farmer Storag List
  var cropsList = List<dynamic>.empty(growable: true).obs;
  var productionYearsList = List<dynamic>.empty(growable: true).obs;
  var seasonList = List<dynamic>.empty(growable: true).obs;
  var cropVarietyList = List<dynamic>.empty(growable: true).obs;
  var isCropSelected = false.obs;
  var isButtonLoading = false.obs;
  var isFarmerProductionDataSuccessfullyAdded;

  getFarmerStorageData() async {
    farmerStorageDataResponse = await farmerServices.apiFarmerStorageData();
    if (farmerStorageDataResponse != null) {
      cropsList.clear();
      productionYearsList.clear();
      seasonList.clear();

      cropsList.addAll(farmerStorageDataResponse.crops as Iterable);
      productionYearsList
          .addAll(farmerStorageDataResponse.productionYears as Iterable);
      seasonList.addAll(farmerStorageDataResponse.seasons as Iterable);
      isLoading.value = false;
    } else {
      //   isLoading.value = false;
      isDataLoading.value = false;
      farmerStorageDataResponse = null;
    }

    return farmerStorageDataResponse;
  }

  int cropId = 0, companyId = 0, cropVarietyId = 0, productionYear = 0;

  int storageSeason = 0;
  TextEditingController rateController = TextEditingController();
  TextEditingController quantityController = TextEditingController();
  storeFarmerProductionData() async {
    isFarmerProductionDataSuccessfullyAdded =
        await farmerServices.apiStoreProductionData(
            cropId: cropId,
            cropVarietyId: cropVarietyId,
            season: storageSeason.toString(),
            productionYear: productionYear,
            quantity: double.parse(quantityController.text.toString()),
            rate: double.parse(rateController.text.toString()));
    if (isFarmerProductionDataSuccessfullyAdded == true) {
      await getFarmerProductionFilterData();
      await getFarmerProductionData();
      isButtonLoading.value = false;
      Get.close(1);
    } else if (isFarmerProductionDataSuccessfullyAdded == false) {
      isButtonLoading.value = false;
    } else {
      isButtonLoading.value = false;
    }
  }

  getFarmerProductionItemDetail(int id) async {
    farmerProductionItemdetails =
        await farmerServices.apiFarmerProductionItemDetails(id: id);

    if (farmerProductionItemdetails != null) {
      // debugPrint(farmerProductionItemdetails.cropName);
      isCropDataLoading.value = false;
      // var farmerProductionItemdetails;
      // var isCropDataLoading = true.obs;
    } else {
      isCropDataLoading.value = false;
    }
  }
}
