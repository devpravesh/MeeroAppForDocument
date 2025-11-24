import 'package:meerolink/Farmer/FertilizerAndPesticide/Models/farmblock_and_cropvariety.dart';
import 'package:meerolink/Farmer/FertilizerAndPesticide/Services/services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FertilizerController extends GetxController {
  RxList<FarmBlock> listofFarmblock = <FarmBlock>[].obs;
  final TextEditingController dateditingController = TextEditingController();
  final TextEditingController showdateditingController =
      TextEditingController();
  final TextEditingController nameditingController = TextEditingController();
  final TextEditingController areaditingController = TextEditingController();
  final TextEditingController qtyditingController = TextEditingController();
  final TextEditingController costeditingController = TextEditingController();
  var recordType = "Fertilizer".tr.obs;
  RxBool loading = true.obs;
  var showFilter = false.obs;
  void cleardata() {
    dateditingController.clear();
    nameditingController.clear();
    areaditingController.clear();
    qtyditingController.clear();
    showdateditingController.clear();
    selectedFarmblock.value = FarmBlock();
    selectedCropVariety.value = CropVariety();
    recordType('');
  }

  Rx<FarmBlock> selectedFarmblock = FarmBlock().obs;
  Rx<CropVariety> selectedCropVariety = CropVariety().obs;
  Future getFarmblockandCrop() async {
    try {
      var response = await FertilizerServices().getFarmblockAndCropVariety();
      if (response.status == "success") {
        listofFarmblock.addAll(response.farmBlock!);
      }
    } finally {
      loading(false);
    }
  }
}
