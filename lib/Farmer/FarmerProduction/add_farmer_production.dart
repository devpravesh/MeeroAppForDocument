import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:meerolink/FPO/Models/fpoStorageData.dart';
import 'package:meerolink/Farmer/Controller/farmer_production_controller.dart';

///fpo_production.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/widgets/custom_widgets.dart';

import '../../utils/Widget/tooltipwidget.dart';

class AddFarmerCropData extends StatefulWidget {
  const AddFarmerCropData({super.key});

  @override
  State<AddFarmerCropData> createState() => _AddFarmerCropDataState();
}

class _AddFarmerCropDataState extends State<AddFarmerCropData> {
  var key = GlobalKey<FormState>();
  var widgetKey = GlobalKey<FormFieldState>();
  bool isCropSelected = false;
  var controller = Get.find<FarmerProductionController>();
  // TextEditingController rateController = TextEditingController();
  // TextEditingController quantityController = TextEditingController();
  // int cropId =0, companyId = 0, cropVarietyId = 0, productionYear = 0 ;
  // String season = '';
  @override
  void initState() {
    getFarmerStrgData();
    super.initState();
  }

  void getFarmerStrgData() async {
    await controller.getFarmerStorageData();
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
      return GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          appBar: customAppBar('AddCropData'.tr, isNote: true),
          bottomNavigationBar: Obx(() {
            return controller.isButtonLoading.value
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    height: 65,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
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
                              controller.storeFarmerProductionData();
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
                    // margin: EdgeInsets.only(top: 10),
                    height: Get.height,
                    width: Get.width,
                    child: SingleChildScrollView(
                      child: Column(
                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox(
                            height: 10,
                          ),
                          DropdownButtonFormField2(
                            isDense: true,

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
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.white),
                            ),
                            decoration: InputDecoration(
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              label: requiredField('Select Crop'),
                              border: blueOutlineinputborder(),
                              errorBorder: blueOutlineinputborder(),
                              enabledBorder: blueOutlineinputborder(),
                              focusedBorder: blueOutlineinputborder(),
                              focusedErrorBorder: blueOutlineinputborder(),
                            ),
                            // hint: Text('Select Crop'.tr),
                            items: controller.cropsList.map((items) {
                              var crop = items as Crops;
                              return DropdownMenuItem(
                                // alignment: Alignment.center,
                                value: items,
                                child: Text(
                                  crop.cropName ?? '',
                                  style: const TextStyle(
                                      color: Colors.black,
                                      //MLColors.newAppBarColor,
                                      fontWeight: FontWeight.w500),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              Crops variety = value as Crops;
                              if (controller.cropVarietyList.isNotEmpty) {}

                              setState(() {
                                widgetKey.currentState!.reset();
                                controller.cropVarietyList.clear();

                                controller.cropVarietyList
                                    .addAll(variety.cropVariety as Iterable);

                                controller.cropId = variety.cropId ?? 0;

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
                              } else if (value.endsWith('.')) {
                                return "valueCannotEndWithDecimal".tr;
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
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              label: requiredField('enterqtyinkg'),

                              // Text('enterqtyinkg'.tr,
                              //     style: const TextStyle()),
                              border: blueOutlineinputborder(),
                              errorBorder: blueOutlineinputborder(),
                              enabledBorder: blueOutlineinputborder(),
                              focusedBorder: blueOutlineinputborder(),
                              focusedErrorBorder: blueOutlineinputborder(),
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          TextFormField(
                            validator: (value) {
                              if (value!.isNotEmpty && value.endsWith('.')) {
                                return "valueCannotEndWithDecimal".tr;
                              }
                              return null;
                            },
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true, signed: true),
                            controller: controller.rateController,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d+\.?\d{0,3}')),
                            ],
                            decoration: InputDecoration(
                              suffixIcon: toolTipsForNumber,
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              label: requiredField(
                                'enterrateinRs'.tr,
                              ),
                              border: blueOutlineinputborder(),
                              errorBorder: blueOutlineinputborder(),
                              enabledBorder: blueOutlineinputborder(),
                              focusedBorder: blueOutlineinputborder(),
                              focusedErrorBorder: blueOutlineinputborder(),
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
        ),
      );
    });
  }
}

Widget storageDropDownItem({required String type, var key}) {
  var controller = Get.find<FarmerProductionController>();
  return StatefulBuilder(builder: ((context, setState) {
    return SizedBox(
      //height: 60,
      child: DropdownButtonFormField2(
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
        dropdownStyleData: DropdownStyleData(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10), color: Colors.white),
        ),
        // buttonStyleData: const ButtonStyleData(
        //   height: 60,
        //   padding: EdgeInsets.only(left: 20, right: 10),
        // ),
        iconStyleData: const IconStyleData(
          icon: Icon(
            Icons.arrow_drop_down,
            color: Colors.black,
          ),
          // iconSize: 30,
        ),
        decoration: InputDecoration(
          label: requiredField(type == 'CropVariety'
              ? 'Select Crop Variety'.tr
              : type == 'CropYear'
                  ? 'selectcropyear'.tr
                  : 'selectcropseason'.tr),

          // labelText: type == 'CropVariety'
          //     ? 'Select Crop Variety'.tr
          //     : type == 'CropYear'
          //         ? 'selectcropyear'.tr
          //         : 'selectcropseason'.tr,

          // contentPadding: EdgeInsets.zero,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          border: blueOutlineinputborder(),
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
                  //alignment: Alignment.center,
                  value: items,
                  child: Text(
                    items.cropVarietyName.toString(),
                    style: const TextStyle(
                        color: Colors.black,
                        // MLColors.newAppBarColor,
                        fontWeight: FontWeight.w500),
                  ),
                );
              }).toList()
            : type == 'CropYear'
                ? controller.productionYearsList.map((items) {
                    return DropdownMenuItem(
                      //  alignment: Alignment.center,
                      value: items,
                      child: Text(
                        items.toString(),
                        style: const TextStyle(
                            color: Colors.black,
                            //MLColors.newAppBarColor,
                            fontWeight: FontWeight.w500),
                      ),
                    );
                  }).toList()
                : controller.seasonList.map((items) {
                    return DropdownMenuItem(
                      //  alignment: Alignment.center,
                      value: items,
                      child: Text(
                        items.seasonName,
                        style: const TextStyle(
                            color: Colors.black,
                            // MLColors.newAppBarColor,
                            fontWeight: FontWeight.w500),
                      ),
                    );
                  }).toList(),
        onChanged: (value) {
          setState(
            () {
              if (type == "CropVariety") {
                var cropVarietyDetails = value as CropVariety;
                controller.cropVarietyId =
                    cropVarietyDetails.cropVarietyId ?? 0;
              } else if (type == "CropYear") {
                int prouctionYear = value as int;
                controller.productionYear = prouctionYear;
              } else {
                var season = value as Seasons;
                controller.storageSeason = season.id ?? 0;
              }
              //  if(type == 'Crop'){
              //   Crops variety = value as Crops;
              //   print(variety.cropName);
              //   controller.cropVarietyList.clear();
              //   controller.cropVarietyList.addAll(variety.cropVariety as Iterable);
              //   controller.isCropSelected.value = true;
              // }
              //  isSelected = true;
            },
          );
        },
      ),
    );
  }));
}
