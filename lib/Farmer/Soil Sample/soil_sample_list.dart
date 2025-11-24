import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/Soil%20Sample/detail_screen.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';

import 'farmerSoilSampleController.dart';

class SoilSampleSummaryScreenForFarmer extends StatefulWidget {
  const SoilSampleSummaryScreenForFarmer({super.key});

  @override
  State<SoilSampleSummaryScreenForFarmer> createState() =>
      _SoilSampleSummaryScreenForFarmerState();
}

class _SoilSampleSummaryScreenForFarmerState
    extends State<SoilSampleSummaryScreenForFarmer> {
  //bool isFromSelected = false;
  var controller = Get.put(FarmerSoilSampleController());
  String startDate = 'From Date'.tr;
  String endDate = 'To Date'.tr;

  final key = GlobalKey<FormState>();

  @override
  void initState() {
    controller.getSoilSampleSummary();
    super.initState();
  }

  void _pickDate(bool isStartDate) {
    DateTime selectedDate = DateTime.now();
    showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: DateTime(2000),
        lastDate: selectedDate,
        //DateTime(2100),
        builder: (BuildContext context, child) {
          return Theme(
              data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                      primary: MLColors.newAppBarColor, surface: Colors.white)),
              child: child!);
        }).then((value) {
      if (value != null) {
        //var   selectedDate = value;
        var date = DateFormat("yyyy-MM-dd").format(value).toString();
        if (isStartDate) {
          setState(() {
            // startDate = date;
            controller.startDateController.text = date;
          });
        } else {
          setState(() {
            // endDate = date;
            controller.endDateController.text = date;
          });
        }
        print(date);
        // _SelectTime(context);
      } else {
        return;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: key,
      child: Scaffold(
        appBar: customAppBar('SoilSampleData'.tr),
        drawer: Drawer(
          child: MLDrawer(),
        ),
        body: Stack(
          children: [
            Container(
              height: Get.height,
              width: Get.width,
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Label(
                    label: 'Please select date '.tr,
                    color: MLColors.newAppBarColor,
                    fontSize: 18,
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            _pickDate(true);
                          },
                          child: TextFormField(
                            style: const TextStyle(color: Colors.black),
                            controller: controller.startDateController,
                            validator: ((value) {
                              if (value!.isEmpty) {
                                return 'Please select date '.tr;
                              } else {
                                return null;
                              }
                            }),
                            enabled: false,
                            decoration: InputDecoration(
                                label: Label(
                                  label: startDate,
                                  fontSize: 16,
                                  color: startDate == 'From Date'.tr
                                      ? Colors.grey
                                      : Colors.black,
                                ),
                                suffixIconColor: MLColors.blue,
                                suffixIcon: const Icon(Icons.calendar_month),
                                errorBorder: blueOutlineinputborder(),
                                disabledBorder: blueOutlineinputborder(),
                                enabledBorder: blueOutlineinputborder(),
                                focusedBorder: const OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(15)),
                                    borderSide: BorderSide(
                                        color: MLColors.newAppBarColor))),
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            _pickDate(false);
                          },
                          child: TextFormField(
                            style: const TextStyle(color: Colors.black),
                            controller: controller.endDateController,
                            validator: ((value) {
                              if (value!.isEmpty) {
                                return 'Please select date '.tr;
                              } else {
                                return null;
                              }
                            }),
                            enabled: false,
                            decoration: InputDecoration(
                                suffixIconColor: MLColors.blue,
                                suffixIcon: const Icon(Icons.calendar_month),
                                label: Label(
                                  label: endDate,
                                  fontSize: 16,
                                  color: endDate == 'To Date'.tr
                                      ? Colors.grey
                                      : Colors.black,
                                ),
                                errorBorder: blueOutlineinputborder(),
                                disabledBorder: blueOutlineinputborder(),
                                enabledBorder: blueOutlineinputborder(),
                                focusedBorder: const OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(15)),
                                    borderSide: BorderSide(
                                        color: MLColors.newAppBarColor))),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: Get.width * 0.7,
                      child: Row(
                        children: [
                          Expanded(
                              child: MLButton(
                            onTap: () {
                              controller.startDateController.clear();
                              controller.endDateController.clear();
                              controller.isSummaryLoading.value = true;
                              controller.getSoilSampleSummary();
                              //  controller.getFpoProductionData();
                            },
                            text: 'Clear'.tr,
                          )),
                          const SizedBox(
                            width: 10,
                          ),
                          Expanded(
                              child: MLButton(
                            onTap: () {
                              if (key.currentState!.validate()) {
                                // debugPrint('success');
                                controller.isSummaryLoading.value = true;
                                controller.getSoilSampleSummary();
                              }
                            },
                            text: 'Select'.tr,
                          )),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Expanded(
                      child: Container(
                    decoration: BoxDecoration(
                        color: MLColors.lightBlueColor,
                        borderRadius:
                            const BorderRadius.all(Radius.circular(15)),
                        border: Border.all(
                            color: MLColors.newAppBarColor, width: 2)),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          height: 30,
                          child: Row(
                            children: [
                              // Expanded(
                              //     child: Text(
                              //   'Farmer'.tr,
                              //   style: const TextStyle(
                              //       color: MLColors.newAppBarColor,
                              //       fontWeight: FontWeight.bold,
                              //       fontSize: 16),
                              //   textAlign: TextAlign.center,
                              // )),
                              // const Padding(
                              //     padding: EdgeInsets.all(2),
                              //     child: VerticalDivider(
                              //       color: MLColors.newAppBarColor,
                              //     )),
                              Expanded(
                                  flex: 2,
                                  child: Text(
                                    'Crop'.tr,
                                    style: const TextStyle(
                                        color: MLColors.newAppBarColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                    textAlign: TextAlign.center,
                                  )),
                              const Padding(
                                  padding: EdgeInsets.all(2),
                                  child: VerticalDivider(
                                    color: MLColors.newAppBarColor,
                                  )),
                              Expanded(
                                  flex: 2,
                                  child: Text(
                                    'SoilSampleNo'.tr,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: MLColors.newAppBarColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  )),
                              const Padding(
                                padding: EdgeInsets.all(2),
                                child: VerticalDivider(
                                  color: MLColors.newAppBarColor,
                                ),
                              ),
                              Expanded(
                                  flex: 1,
                                  child: Text(
                                    'SoilKitNo'.tr,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: MLColors.newAppBarColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  )),
                            ],
                          ),
                        ),
                        const Divider(
                          color: MLColors.newAppBarColor,
                        ),
                        Expanded(child: Obx(() {
                          return controller.isSummaryLoading.value
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: MLColors.blue,
                                  ),
                                )
                              : controller.soilSummaryList.isEmpty
                                  ? Center(
                                      child: Text('Data Not Found'.tr),
                                    )
                                  : ListView.separated(
                                      shrinkWrap: true,
                                      itemBuilder: (context, index) {
                                        return GestureDetector(
                                          onTap: () async {
                                            controller
                                                .isDetailScreenLoading(true);
                                            var resp = await controller
                                                .getSoilSampleDetails(controller
                                                    .soilSummaryList[index].id);
                                            controller
                                                .isDetailScreenLoading(false);
                                            Get.to(() => SoilSampleDetailPage(
                                                  sampleData: resp,
                                                ));
                                          },
                                          child: Row(
                                            children: [
                                              Expanded(
                                                  flex: 2,
                                                  child: Text(
                                                    controller
                                                        .soilSummaryList[index]
                                                        .cropName,
                                                    textAlign: TextAlign.center,
                                                    style: const TextStyle(
                                                        color: MLColors
                                                            .newAppBarColor,
                                                        fontWeight:
                                                            FontWeight.w400),
                                                  )),
                                              const VerticalDivider(
                                                color: MLColors.newAppBarColor,
                                              ),
                                              Expanded(
                                                  flex: 2,
                                                  child: Text(
                                                    controller
                                                        .soilSummaryList[index]
                                                        .sampleNo
                                                        .toString(),
                                                    textAlign: TextAlign.center,
                                                    style: const TextStyle(
                                                        color: MLColors
                                                            .newAppBarColor,
                                                        fontWeight:
                                                            FontWeight.w400),
                                                  )),
                                              const VerticalDivider(
                                                color: MLColors.newAppBarColor,
                                              ),
                                              Expanded(
                                                  flex: 1,
                                                  child: Text(
                                                    controller
                                                        .soilSummaryList[index]
                                                        .kitSampleNo
                                                        .toString(),
                                                    textAlign: TextAlign.center,
                                                    style: const TextStyle(
                                                        color: MLColors
                                                            .newAppBarColor,
                                                        fontWeight:
                                                            FontWeight.w400),
                                                  )),
                                            ],
                                          ),
                                        );
                                      },
                                      separatorBuilder: (context, index) {
                                        return const Divider(
                                          color: MLColors.newAppBarColor,
                                        );
                                      },
                                      itemCount:
                                          controller.soilSummaryList.length);
                        }))
                      ],
                    ),
                  ))
                ],
              ),
            ),
            Obx(() {
              if (controller.isDetailScreenLoading.value) {
                return const LoadingBackgroungBox();
              }
              return const SizedBox.shrink();
            })
          ],
        ),
      ),
    );
  }
}
