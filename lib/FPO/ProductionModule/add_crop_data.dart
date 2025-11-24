import 'package:meerolink/FPO/Controller/fpoProductionController.dart';
import 'package:meerolink/FPO/Models/fpoStorageData.dart';

///fpo_production.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../utils/Widget/tooltipwidget.dart';

class AddFpoCropData extends StatefulWidget {
  const AddFpoCropData({super.key});

  @override
  State<AddFpoCropData> createState() => _AddFpoCropDataState();
}

class _AddFpoCropDataState extends State<AddFpoCropData> {
  var widgetKey = GlobalKey<FormFieldState>();
  var key = GlobalKey<FormState>();
  bool isCropSelected = false;
  var controller = Get.find<FpoProductionControllerData>();
  // TextEditingController rateController = TextEditingController();
  // TextEditingController quantityController = TextEditingController();
  // int cropId =0, companyId = 0, cropVarietyId = 0, productionYear = 0 ;
  // String season = '';
  @override
  void initState() {
    controller.getFpoStorageData();
    super.initState();
  }

  @override
  void dispose() {
    controller.rateController.clear();
    controller.quantityController.clear();
    controller.cropVarietyList.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Scaffold(
        appBar: customAppBar('AddCropData'.tr, isNote: true),
        // AppBar(
        //   centerTitle: true,
        //   iconTheme: const IconThemeData(color: Colors.white),
        //   backgroundColor: MLColors.blue,
        //   title: Text(
        //     'AddCropData'.tr,
        //     style: const TextStyle(color: Colors.white),
        //   ),
        // ),
        bottomNavigationBar: Obx(() {
          return controller.isButtonLoading.value
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : SafeArea(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    height: 65,
                    child: MLButton(
                        text: 'Submit'.tr,
                        onTap: () {
                          if (key.currentState!.validate()) {
                            controller.isButtonLoading.value = true;
                            //Data that is being sent
                            debugPrint(
                                'companyId : ${controller.companyId}\n cropID : ${controller.cropId}\n cropVarietyId : ${controller.cropVarietyId}\n season : ${controller.storageSeason}\n productionYear : ${controller.productionYear}\n rate : ${controller.rateController.text}\n quantity : ${controller.quantityController.text}\n ');
                            //Api call

                            // controller.fpoProductionList.clear();
                            controller.filterYearsList.clear();
                            controller.filterCropsList.clear();
                            controller.filterSeasonList.clear();
                            controller.filterSeason = "";
                            controller.filterYear = 0;
                            controller.filterCropId = 0;
                            controller.storeFpoProductionData();
                          } else {
                            debugPrint('Failure');
                          }
                        }),
                  ),
                );
        }),
        body: controller.isLoading.value
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : Form(
                key: key,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  height: Get.height,
                  width: Get.width,
                  child: SingleChildScrollView(
                    child: Column(
                      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(
                          height: 10,
                        ),
                        //  DropdownButtonFormField2(items: )
                        DropdownButtonFormField2(
                          validator: (value) {
                            if (value != null) {
                              return null;
                            } else {
                              return 'Please Select Crop'.tr;
                            }
                          },
                          // buttonStyleData: const ButtonStyleData(
                          //   height: 60,
                          //   padding: EdgeInsets.only(left: 20, right: 10),
                          // ),
                          iconStyleData: const IconStyleData(
                            icon: Icon(
                              Icons.arrow_drop_down,
                              color: Colors.black,
                            ),
                            //  iconSize: 30,
                          ),
                          dropdownStyleData: DropdownStyleData(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                color: Colors.white),
                          ),
                          decoration: InputDecoration(
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            labelText: 'Crop'.tr,
                            focusedErrorBorder: blueOutlineinputborder(),
                            errorBorder: blueOutlineinputborder(),
                            enabledBorder: blueOutlineinputborder(),
                            focusedBorder: blueOutlineinputborder(),
                          ),
                          //hint: Text('Select Crop'.tr),
                          items: controller.cropsList.map((items) {
                            var crop = items as Crops;
                            return DropdownMenuItem(
                              value: items,
                              child: Text(
                                crop.cropName ?? '',
                                style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w500),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            Crops variety = value as Crops;
                            setState(() {
                              widgetKey.currentState!.reset();
                              controller.cropVarietyList.clear();
                              controller.cropVarietyList
                                  .addAll(variety.cropVariety as Iterable);
                              // widgetKey.currentState!.reset();
                              controller.cropId = variety.cropId ?? 0;
                              controller.cropVarietyId = 0;
                              isCropSelected = true;
                            });
                          },
                        ),

                        const SizedBox(
                          height: 20,
                        ),

                        storageDropDownItem(
                            type: 'CropVariety', key: widgetKey),

                        const SizedBox(
                          height: 20,
                        ),
                        storageDropDownItem(type: 'CropYear'),
                        const SizedBox(
                          height: 20,
                        ),
                        storageDropDownItem(type: 'Season'),
                        const SizedBox(
                          height: 20,
                        ),
                        TextFormField(
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true, signed: true),
                          controller: controller.quantityController,
                          validator: (value) {
                            if (value!.isEmpty) {
                              return "${'Please'.tr} ${"enterquantity".tr}";
                            } else {
                              return null;
                            }
                          },
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^\d+\.?\d{0,3}')),
                          ],
                          decoration: InputDecoration(
                            suffixIcon: toolTipsForNumber,
                            labelText: 'enterqtyinkg'.tr,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            focusedErrorBorder: blueOutlineinputborder(),
                            border: blueOutlineinputborder(),
                            errorBorder: blueOutlineinputborder(),
                            enabledBorder: blueOutlineinputborder(),
                            focusedBorder: blueOutlineinputborder(),
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        TextFormField(
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true, signed: true),
                          controller: controller.rateController,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^\d+\.?\d{0,3}')),
                          ],
                          decoration: InputDecoration(
                            suffixIcon: toolTipsForNumber,
                            labelText: 'enterrateinRs'.tr,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            border: blueOutlineinputborder(),
                            errorBorder: blueOutlineinputborder(),
                            enabledBorder: blueOutlineinputborder(),
                            focusedBorder: blueOutlineinputborder(),
                          ),
                        ),
                        SizedBox(
                          height: Get.height * 0.1,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      );
    });
  }
}

Widget storageDropDownItem({required String type, var key}) {
  var controller = Get.find<FpoProductionControllerData>();
  return StatefulBuilder(builder: ((context, setState) {
    return DropdownButtonFormField2(
      key: type == 'CropVariety' ? key : null,
      isDense: true,
      validator: (value) {
        if (value != null) {
          return null;
        } else {
          if (type == 'CropVariety') {
            return 'Please select Crop Variety'.tr;
          } else if (type == 'CropYear') {
            return 'Please select crop year'.tr;
          } else {
            return 'Pleaseselectcropseason'.tr;
          }
        }
      },
      buttonStyleData: const ButtonStyleData(
          //  height: 60,
          // padding: EdgeInsets.only(left: 20, right: 10),
          ),
      iconStyleData: const IconStyleData(
        icon: Icon(
          Icons.arrow_drop_down,
          color: Colors.black,
        ),
        //iconSize: 30,
      ),
      dropdownStyleData: DropdownStyleData(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10), color: Colors.white),
      ),
      decoration: InputDecoration(
        labelText: type == 'CropVariety'
            ? 'Crop Variety'.tr
            : type == 'CropYear'
                ? "${'Crop'.tr} ${"Year".tr}"
                : "${'Crop'.tr} ${"Season".tr}",
        floatingLabelBehavior: FloatingLabelBehavior.always,
        focusedErrorBorder: blueOutlineinputborder(),
        errorBorder: blueOutlineinputborder(),
        enabledBorder: blueOutlineinputborder(),
        focusedBorder: blueOutlineinputborder(),
      ),
      // hint: Text(
      //   type == 'CropVariety'
      //       ? 'Select Crop Variety'.tr
      //       : type == 'CropYear'
      //           ? 'selectcropyear'.tr
      //           : 'selectcropseason'.tr,
      // ),
      items: type == 'CropVariety'
          ? controller.cropVarietyList.map((items) {
              return DropdownMenuItem(
                value: items,
                child: Text(
                  items.cropVarietyName.toString(),
                  style: const TextStyle(
                      color: Colors.black, fontWeight: FontWeight.w500),
                ),
              );
            }).toList()
          : type == 'CropYear'
              ? controller.productionYearsList.map((items) {
                  return DropdownMenuItem(
                    value: items,
                    child: Text(
                      items.toString(),
                      style: const TextStyle(
                          color: Colors.black, fontWeight: FontWeight.w500),
                    ),
                  );
                }).toList()
              : controller.seasonList.map((items) {
                  return DropdownMenuItem(
                    value: items,
                    child: Text(
                      items.seasonName,
                      style: const TextStyle(
                          color: Colors.black, fontWeight: FontWeight.w500),
                    ),
                  );
                }).toList(),
      onChanged: (value) {
        setState(
          () {
            if (type == "CropVariety") {
              //   controller.cropVarietyList.clear();
              var cropVarietyDetails = value as CropVariety;
              controller.cropVarietyId = cropVarietyDetails.cropVarietyId ?? 0;
            } else if (type == "CropYear") {
              int prouctionYear = value as int;
              controller.productionYear = prouctionYear;
            } else {
              // controller.storageSeason = value.toString();

              var season = value as Seasons;
              controller.storageSeason = season.id ?? 0;
            }
          },
        );
      },
    );
  }));
}
