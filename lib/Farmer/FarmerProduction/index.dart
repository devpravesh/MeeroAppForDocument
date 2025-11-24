import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/Controller/farmer_production_controller.dart';
import 'package:meerolink/Farmer/FarmerProduction/add_farmer_production.dart';
import 'package:meerolink/Farmer/FarmerProduction/farmer_crop_details.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';

import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:dropdown_button2/dropdown_button2.dart';

class FarmerProduction extends StatefulWidget {
  const FarmerProduction({super.key});

  @override
  State<FarmerProduction> createState() => FarmerProductionState();
}

class FarmerProductionState extends State<FarmerProduction> {
  //final controller = Get.find<FarmerProductionController>();
  final controller = Get.put(FarmerProductionController());
  final dropdownState = GlobalKey<FormFieldState>();
  // String dropdownvalue = 'Item 1';
  bool isItemSelected = false;

  ScrollController? hideButtonController;
  final RxBool _isVisible = true.obs;

  @override
  void initState() {
    controller.getFarmerProductionFilterData();
    controller.getFarmerProductionData();
    hideButtonController = ScrollController();
    hideButtonController!.addListener(() {
      if (hideButtonController!.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (_isVisible.isTrue) {
          _isVisible(false);
        }
      } else {
        if (hideButtonController!.position.userScrollDirection ==
            ScrollDirection.forward) {
          if (_isVisible.isFalse) {
            _isVisible(true);
          }
        }
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        drawer: Drawer(
          child: MLDrawer(),
        ),
        appBar: customAppBar(
          'farmerProduction'.tr,
          action: [
            Obx(() {
              return controller.filterCropsList.isNotEmpty
                  ? controller.showFilter.value == false
                      ? Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: GestureDetector(
                              onTap: () {
                                controller.showFilter.value = true;
                              },
                              child: const Icon(
                                Icons.filter_alt,
                                color: Colors.white,
                              )),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: GestureDetector(
                              onTap: () {
                                controller.showFilter.value = false;
                              },
                              child: const Icon(
                                Icons.filter_alt_off,
                                color: Colors.white,
                              )),
                        )
                  : const SizedBox();
            })
          ],
        ),

        //customAppBar('farmerProduction'.tr),
        floatingActionButton: Obx(
          () => Visibility(
            visible: _isVisible.value,
            child: FloatingActionButton(
              onPressed: () {
                controller.isLoading.value = true;
                Get.to(const AddFarmerCropData());
              },
              backgroundColor: MLColors.newAppBarColor,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            ),
          ),
        ),
        body: Obx(() {
          return controller.isLoading.value
              ? const Center(child: LoadingBox())
              : Container(
                  padding: const EdgeInsets.all(8),
                  height: Get.height -
                      (MediaQuery.of(context).padding.top +
                          kBottomNavigationBarHeight),
                  width: Get.width,
                  child: controller.farmerProductionFilterDataResponse == null
                      ? const NoDataFound()
                      : controller.filterCropsList.isEmpty
                          ? emptyList()
                          : fpoData(hideButtonController));
        }));
  }
}

Widget fpoData(ScrollController? scrollController) {
  var controller = Get.find<FarmerProductionController>();
  var globalKeyVariable = GlobalKey<FormState>();
  bool isSelected = false;
  return Form(
    key: globalKeyVariable,
    child: StatefulBuilder(
      builder: (context, setState) {
        return Obx(() {
          return Column(children: [
            Visibility(
              visible: controller.showFilter.value ? true : false,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                            child: customDropDownItem(
                                type: 'FilterYear', isSelected: isSelected)),
                        const SizedBox(
                          width: 10,
                        ),
                        Expanded(
                            child: customDropDownItem(
                                type: 'FilterSeason', isSelected: isSelected)),
                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    customDropDownItem(
                        type: 'FilterCrop', isSelected: isSelected),
                    const SizedBox(
                      height: 10,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: SizedBox(
                        width: Get.width * 0.3,
                        child: Row(
                          children: [
                            Expanded(
                                child: MLButton(
                              onTap: () {
                                globalKeyVariable.currentState!.reset();
                                isSelected = false;
                                setState(() {});
                                controller.filterCropId = 0;
                                controller.filterSeason = '';
                                controller.filterYear = 0;
                                controller.crop = null;
                                controller.season = null;
                                controller.year = null;
                                controller.getFarmerProductionData();
                              },
                              text: 'Clear'.tr,
                            )),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    )
                  ],
                ),
              ),
            ),
            Expanded(
                child: Container(
              margin: const EdgeInsets.all(5),
              child: Column(
                children: [
                  Container(
                    color: Colors.green,
                    //  padding: const EdgeInsets.all(5.0),
                    // padding: const EdgeInsets.all(2),
                    height: 35,
                    child: Row(
                      children: [
                        Expanded(
                            child: Text(
                          'Name'.tr,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                          textAlign: TextAlign.center,
                        )),
                        // const Padding(
                        //     padding: EdgeInsets.all(2),
                        //     child: VerticalDivider(
                        //       color: Colors.white,
                        //     )),
                        Expanded(
                            child: Text(
                          'Variety'.tr,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                        )),
                        // const VerticalDivider(
                        //   color: Colors.white,
                        // ),
                        Expanded(
                            child: Text(
                          'Season'.tr,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                        )),
                        // const VerticalDivider(
                        //   color: Colors.white,
                        // ),
                        Expanded(
                            child: Text(
                          'Year'.tr,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                        )),
                      ],
                    ),
                  ),
                  // const Divider(
                  //   color: MLColors.newAppBarColor,
                  // ),
                  Expanded(child: Obx(() {
                    return controller.isDataLoading.value
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: MLColors.blue,
                            ),
                          )
                        : controller.farmerProductionList.isEmpty
                            ? Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  border: Border(
                                    left: BorderSide(color: Colors.grey),
                                    right: BorderSide(color: Colors.grey),
                                    bottom: BorderSide(color: Colors.grey),
                                  ),
                                ),
                                child: Center(
                                  child: Text('noDataFound'.tr),
                                ),
                              )
                            : Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  border: Border(
                                    left: BorderSide(color: Colors.grey),
                                    right: BorderSide(color: Colors.grey),
                                    bottom: BorderSide(color: Colors.grey),
                                  ),
                                ),
                                padding: const EdgeInsets.only(top: 5),
                                child: ListView.separated(
                                    controller: scrollController,
                                    shrinkWrap: true,
                                    itemBuilder: (context, index) {
                                      return GestureDetector(
                                        onTap: () {
                                          // print(controller.fpoProductionList[index].id);
                                          controller.isCropDataLoading.value =
                                              true;
                                          Get.to(() => FarmerCropDetails(
                                              id: controller
                                                  .farmerProductionList[index]
                                                  .id));
                                        },
                                        child: Row(
                                          children: [
                                            Expanded(
                                                child: Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 5),
                                              child: Text(
                                                controller
                                                        .farmerProductionList[
                                                            index]
                                                        .cropName ??
                                                    'NA',
                                                style: const TextStyle(
                                                    color: knewTextColor,
                                                    fontWeight:
                                                        FontWeight.w400),
                                                textAlign: TextAlign.center,
                                              ),
                                            )),
                                            const VerticalDivider(
                                              color: MLColors.newAppBarColor,
                                            ),
                                            Expanded(
                                                child: Text(
                                              controller
                                                      .farmerProductionList[
                                                          index]
                                                      .cropVarietyName ??
                                                  'NA',
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.w400),
                                            )),
                                            const VerticalDivider(
                                              color: MLColors.newAppBarColor,
                                            ),
                                            Expanded(
                                                child: Text(
                                              controller
                                                      .farmerProductionList[
                                                          index]
                                                      .seasons ??
                                                  'NA',
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.w400),
                                            )),
                                            const VerticalDivider(
                                              color: MLColors.newAppBarColor,
                                            ),
                                            Expanded(
                                                child: Text(
                                              controller
                                                          .farmerProductionList[
                                                              index]
                                                          .productionYear ==
                                                      null
                                                  ? 'NA'
                                                  : controller
                                                      .farmerProductionList[
                                                          index]
                                                      .productionYear
                                                      .toString(),
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.w400),
                                            )),
                                          ],
                                        ),
                                      );
                                    },
                                    separatorBuilder: (context, index) {
                                      return const Divider(
                                          //     color: MLColors.newAppBarColor,
                                          );
                                    },
                                    itemCount:
                                        controller.farmerProductionList.length),
                              );
                  }))
                ],
              ),
            ))
          ]);
        });
      },
    ),
  );
}

Widget customDropDownItem({required String type, required bool isSelected}) {
  var controller = Get.find<FarmerProductionController>();
//  bool isSelected = false;
  var widgetKey = GlobalKey<FormFieldState>();
  return StatefulBuilder(builder: ((context, setState) {
    return Obx(() => DropdownButtonFormField2(
          value: type == 'FilterCrop'
              ? controller.crop
              : type == 'FilterYear'
                  ? controller.year
                  : controller.season,
          isExpanded: true,
          dropdownStyleData: DropdownStyleData(
            // padding: EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10), color: Colors.white),
          ),
          decoration: InputDecoration(
              contentPadding: const EdgeInsets.all(10),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              label: type == 'FilterCrop'
                  ? Text('selectCrop'.tr)
                  : type == 'FilterYear'
                      ? Text('selectYear'.tr)
                      : Text('selectSeason'.tr),
              // contentPadding:
              //     EdgeInsets.only(left: 5, top: 10, bottom: 10, right: 5),
              enabledBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                  borderSide: BorderSide(color: MLColors.newAppBarColor)),
              focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                  borderSide: BorderSide(color: MLColors.newAppBarColor))),
          // hint: Text(
          //   type == 'FilterCrop'
          //       ? 'selectCrop'.tr
          //       : type == 'FilterYear'
          //           ? 'selectYear'.tr
          //           : 'selectSeason'.tr,
          //   style: TextStyle(
          //     fontSize: 14,
          //   ),
          // ),
          key: widgetKey,
          iconStyleData: const IconStyleData(
              icon: Icon(
            Icons.arrow_drop_down,
            color: MLColors.black,
          )),
          items: type == 'FilterCrop'
              ? controller.filterCropsList.map((items) {
                  var itemList = items.toString().split('|');
                  return DropdownMenuItem(
                    // alignment: Alignment.center,
                    value: items,
                    child: Text(
                      itemList[1],
                      style: const TextStyle(
                          color: Colors.black, fontWeight: FontWeight.w500),
                    ),
                  );
                }).toList()
              : type == 'FilterYear'
                  ? controller.filterYearsList.map((items) {
                      return DropdownMenuItem(
                        // alignment: Alignment.center,
                        value: items.toString(),
                        child: Text(
                          items.toString(),
                          style: const TextStyle(
                              color: Colors.black, fontWeight: FontWeight.w500),
                        ),
                      );
                    }).toList()
                  : controller.filterSeasonList.map((items) {
                      var seasonList = items.toString().split('|');
                      return DropdownMenuItem(
                        // alignment: Alignment.center,
                        value: items,
                        child: Text(
                          seasonList[1],
                          style: const TextStyle(
                              color: Colors.black, fontWeight: FontWeight.w500),
                        ),
                      );
                    }).toList(),
          onChanged: (value) {
            setState(
              () {
                isSelected = true;
                //print('value is ${value.runtimeType}');
                if (type == 'FilterCrop') {
                  var filterValue = value.toString().split("|");

                  controller.filterCropId = int.parse(filterValue[0]);
                  controller.getFarmerProductionData();
                  controller.crop = value.toString();
                  print('selected crop id is ${controller.filterCropId}');
                } else if (type == "FilterYear") {
                  controller.filterYear = int.parse(value.toString());
                  controller.getFarmerProductionData();
                  controller.year = value.toString();
                } else {
                  //  controller.filterSeason = value.toString();
                  var filterValue = value.toString().split("|");
                  controller.filterSeason = filterValue[0];
                  debugPrint('filter season is ${controller.filterSeason}');
                  controller.getFarmerProductionData();
                  controller.season = value.toString();
                }
              },
            );
          },
        ));
  }));
}

Widget emptyList() {
  return Container(
      height: Get.height * 0.6,
      width: Get.width,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(15)),
      ),
      child: NoDataFound(
        errormsg: 'nodatafoundaddfirst'.tr,
      ));
}
