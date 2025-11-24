import 'package:meerolink/FPO/Controller/fpoProductionController.dart';
import 'package:meerolink/FPO/ProductionModule/add_crop_data.dart';
import 'package:meerolink/FPO/ProductionModule/crop_details.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';

import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:dropdown_button2/dropdown_button2.dart';

class Fpo_Production extends StatefulWidget {
  const Fpo_Production({super.key});

  @override
  State<Fpo_Production> createState() => Fpo_ProductionState();
}

class Fpo_ProductionState extends State<Fpo_Production> {
  var controller = Get.put(FpoProductionControllerData());
  final dropdownState = GlobalKey<FormFieldState>();
  // String dropdownvalue = 'Item 1';
  bool isItemSelected = false;

  ScrollController? hideButtonController;
  final RxBool _isVisible = true.obs;

  @override
  void initState() {
    controller.getFpoProductionFilterData();
    controller.getFpoProductionData();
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
        floatingActionButton: Obx(
          () => Visibility(
            visible: _isVisible.value,
            child: FloatingActionButton(
              onPressed: () {
                controller.isLoading.value = true;
                //  Get.to(const CustomDropDown());
                Get.to(const AddFpoCropData());
              },
              child: const Icon(Icons.add),
              backgroundColor: MLColors.newAppBarColor,
              foregroundColor: Colors.white,
            ),
          ),
        ),
        appBar: AppBar(
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: MLColors.blue,
          title: Label(
            label: 'fpoProdcutionData'.tr,
            color: Colors.white,
            fontSize: 20,
          ),
          actions: [
            Obx(() {
              return controller.filterCropsList.isEmpty
                  ? const SizedBox()
                  : controller.showFilter.value == false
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
                        );
            })
          ],
        ),

        // customAppBar('fpoProdcutionData'.tr),
        body: Obx(() {
          return controller.isLoading.value
              ? const Center(child: LoadingBox())
              : Container(
                  padding: const EdgeInsets.all(8),
                  height: Get.height -
                      (MediaQuery.of(context).padding.top +
                          kBottomNavigationBarHeight),
                  width: Get.width,
                  child: controller.fpoProductionFilterDataResponse == null
                      ? const NoDataFound()
                      : controller.filterCropsList.isEmpty
                          ? emptyList()
                          : fpoData(scrollController: hideButtonController));
        }));
  }
}

Widget fpoData({ScrollController? scrollController}) {
  var controller = Get.find<FpoProductionControllerData>();
  var globalKeyVariable = GlobalKey<FormState>();
  bool isSelected = false;
  return Form(
    key: globalKeyVariable,
    child: StatefulBuilder(
      builder: (context, setState) {
        return Obx(() {
          return Column(children: [
            // Obx(() {
            //   return controller.showFilter.value
            //       ?
            //       Column(
            //           children: [
            //             const SizedBox(
            //               height: 10,
            //             ),
            //             Row(
            //               children: [
            //                 Expanded(
            //                     child: customDropDownItem(
            //                         type: 'FilterYear', isSelected: isSelected)),
            //                 const SizedBox(
            //                   width: 10,
            //                 ),
            //                 Expanded(
            //                     child: customDropDownItem(
            //                         type: 'FilterSeason',
            //                         isSelected: isSelected)),
            //               ],
            //             ),
            //             const SizedBox(
            //               height: 10,
            //             ),
            //             customDropDownItem(
            //                 type: 'FilterCrop', isSelected: isSelected),
            //             const SizedBox(
            //               height: 10,
            //             ),
            //             Align(
            //               alignment: Alignment.centerRight,
            //               child: SizedBox(
            //                 width: Get.width * 0.4,
            //                 child: Row(
            //                   children: [
            //                     // Expanded(
            //                     //     child: MLButton(
            //                     //   onTap: () {
            //                     //     Get.to(const AddFpoCropData());
            //                     //     //  controller.getFpoProductionData();
            //                     //   },
            //                     //   text: 'Add'.tr,
            //                     // )),
            //                     // const SizedBox(
            //                     //   width: 10,
            //                     // ),
            //                     Expanded(
            //                         child: MLButton(
            //                       onTap: () {
            //                         globalKeyVariable.currentState!.reset();
            //                         isSelected = false;
            //                         setState(() {});
            //                         controller.filterCropId = 0;
            //                         controller.filterSeason = '';
            //                         controller.filterYear = 0;
            //                         controller.getFpoProductionData();
            //                       },
            //                       text: 'Clear'.tr,
            //                     )),
            //                   ],
            //                 ),
            //               ),
            //             ),
            //             const SizedBox(
            //               height: 20,
            //             ),
            //           ],
            //         )

            //       : const SizedBox();
            // }),

            Visibility(
                visible: controller.showFilter.value ? true : false,
                child: Column(
                  children: [
                    const SizedBox(
                      height: 10,
                    ),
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
                        width: Get.width * 0.4,
                        child: Row(
                          children: [
                            // Expanded(
                            //     child: MLButton(
                            //   onTap: () {
                            //     Get.to(const AddFpoCropData());
                            //     //  controller.getFpoProductionData();
                            //   },
                            //   text: 'Add'.tr,
                            // )),
                            // const SizedBox(
                            //   width: 10,
                            // ),
                            Expanded(
                                child: MLButton(
                              onTap: () {
                                globalKeyVariable.currentState!.reset();
                                isSelected = false;

                                controller.filterCropId = 0;
                                controller.filterSeason = '';
                                controller.filterYear = 0;
                                controller.crop = null;
                                controller.season = null;
                                controller.year = null;
                                controller.getFpoProductionData();
                                setState(() {});
                              },
                              text: 'Clear'.tr,
                            )),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                  ],
                )),

            Expanded(
                child: Container(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    height: 30,
                    color: Colors.green,
                    child: Row(
                      children: [
                        Expanded(
                            child: Text(
                          'Name'.tr,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                          textAlign: TextAlign.center,
                        )),
                        Expanded(
                            child: Text(
                          'Variety'.tr,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        )),
                        Expanded(
                            child: Text(
                          'Season'.tr,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        )),
                        Expanded(
                            child: Text(
                          'Year'.tr,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        )),
                      ],
                    ),
                  ),
                  Expanded(child: Obx(() {
                    return controller.isDataLoading.value
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: MLColors.blue,
                            ),
                          )
                        : controller.fpoProductionList.isEmpty
                            ? Container(
                                decoration: const BoxDecoration(
                                    color: Colors.white,
                                    border: Border(
                                      left: BorderSide(
                                        color: Colors.grey,
                                      ),
                                      right: BorderSide(
                                        color: Colors.grey,
                                      ),
                                      bottom: BorderSide(
                                        color: Colors.grey,
                                      ),
                                    )),
                                child: Center(
                                  child: Text('noDataFound'.tr),
                                ),
                              )
                            : SafeArea(
                                child: Container(
                                  decoration: const BoxDecoration(
                                      color: Colors.white,
                                      border: Border(
                                        left: BorderSide(
                                          color: Colors.grey,
                                        ),
                                        right: BorderSide(
                                          color: Colors.grey,
                                        ),
                                        bottom: BorderSide(
                                          color: Colors.grey,
                                        ),
                                      )),
                                  child: ListView.separated(
                                      controller: scrollController,
                                      padding: const EdgeInsets.only(top: 5),
                                      shrinkWrap: true,
                                      itemBuilder: (context, index) {
                                        return GestureDetector(
                                          onTap: () {
                                            // print(controller.fpoProductionList[index].id);
                                            controller.isCropDataLoading.value =
                                                true;
                                            Get.to(() => FpoCropDetails(
                                                id: controller
                                                    .fpoProductionList[index]
                                                    .id));
                                          },
                                          child: Row(
                                            children: [
                                              Expanded(
                                                  child: Text(
                                                controller
                                                    .fpoProductionList[index]
                                                    .cropName,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w400,
                                                    color: knewTextColor),
                                                textAlign: TextAlign.center,
                                              )),
                                              Expanded(
                                                  child: Text(
                                                controller
                                                    .fpoProductionList[index]
                                                    .cropVarietyName,
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.w400),
                                              )),
                                              Expanded(
                                                  child: Text(
                                                controller
                                                    .fpoProductionList[index]
                                                    .seasons,
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.w400),
                                              )),
                                              Expanded(
                                                  child: Text(
                                                controller
                                                    .fpoProductionList[index]
                                                    .productionYear
                                                    .toString(),
                                                textAlign: TextAlign.center,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.w400),
                                              )),
                                            ],
                                          ),
                                        );
                                      },
                                      separatorBuilder: (context, index) {
                                        return const Divider();
                                      },
                                      itemCount:
                                          controller.fpoProductionList.length),
                                ),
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
  var controller = Get.find<FpoProductionControllerData>();

//  bool isSelected = false;
  var widgetKey = GlobalKey<FormFieldState>();
  return StatefulBuilder(builder: ((context, setState) {
    return SizedBox(
        height: 60,
        child: Obx(() {
          return DropdownButtonFormField2(
            value: type == 'FilterCrop'
                ? controller.crop
                : type == 'FilterYear'
                    ? controller.year
                    : controller.season,
            isExpanded: true,
            //isDense: true,
            dropdownStyleData: const DropdownStyleData(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                  color: Colors.white
                  // MLColors.lightBlueColor

                  ),
            ),
            decoration: InputDecoration(
                label: Text(
                  type == 'FilterCrop'
                      ? 'selectCrop'.tr
                      : type == 'FilterYear'
                          ? 'selectYear'.tr
                          : 'selectSeason'.tr,
                ),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                contentPadding: const EdgeInsets.all(10),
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
            //   style: TextStyle(fontSize: 12),
            // ),
            key: widgetKey,
            iconStyleData: const IconStyleData(
                icon:
                    //  isSelected == true
                    //     ? GestureDetector(
                    //         onTap: () {
                    //           setState(
                    //             () {
                    //               //  print('clicked');

                    //               if (type == "FilterCrop") {
                    //                 controller.filterCropId = 0;
                    //                 controller.getFpoProductionData();
                    //               } else if (type == "FilterYear") {
                    //                 controller.filterYear = 0;
                    //                 controller.getFpoProductionData();
                    //               } else {
                    //                 controller.filterSeason = "";
                    //                 controller.getFpoProductionData();
                    //               }
                    //               widgetKey.currentState!.reset();
                    //               isSelected = false;
                    //             },
                    //           );
                    //         },
                    //         child: const Icon(
                    //           Icons.cancel,
                    //           color: MLColors.blue,
                    //           size: 20,
                    //         ),
                    //       )
                    //     :
                    Icon(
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
                                color: Colors.black,
                                fontWeight: FontWeight.w500),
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
                                color: Colors.black,
                                fontWeight: FontWeight.w500),
                          ),
                        );
                      }).toList(),
            onChanged: (value) {
              // setState(
              //   () {
              isSelected = true;
              //print('value is ${value.runtimeType}');
              if (type == 'FilterCrop') {
                var filterValue = value.toString().split("|");

                controller.filterCropId = int.parse(filterValue[0]);
                controller.getFpoProductionData();
                print('selected crop id is ${controller.filterCropId}');
                controller.crop = value.toString();
              } else if (type == "FilterYear") {
                controller.filterYear = int.parse(value.toString());
                controller.getFpoProductionData();
                controller.year = value.toString();
              } else {
                var filterValue = value.toString().split("|");
                controller.filterSeason = filterValue[0];
                //controller.filterSeason = value.toString();
                controller.getFpoProductionData();
                controller.season = value.toString();
              }
              //   },
              // );
            },
          );
        }));
  }));
}

Widget emptyList() {
  return Container(
    height: Get.height * 0.6,
    width: Get.width,
    decoration: const BoxDecoration(
      color: Colors.white,
      //border: Border.all( width: 2),
      borderRadius: BorderRadius.all(Radius.circular(15)),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        NoDataFound(
          errormsg: 'nodatafoundaddfirst'.tr,
        ),
        // Text('nodatafoundaddfirst'.tr),
        const SizedBox(
          height: 20,
        ),
        // MLButton(
        //     text: 'Add'.tr,
        //     onTap: () {
        //       Get.to(const AddFpoCropData());
        //     })
      ],
    ),
  );
}
