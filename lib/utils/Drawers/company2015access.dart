// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/FPO/SoilSampleCollection/soil_sample_data.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/Soil%20Sample/soil_sample_list.dart';
import 'package:meerolink/SoilTest/View/view_soil_test_report.dart';
import 'package:meerolink/Utils/Widget/button.dart';
import 'package:meerolink/horticulture_health_card/Views/health_card_farmer_list.dart';
import 'package:meerolink/mandiRate/controller/mandi_rate_controller.dart';
import 'package:meerolink/new_advisory/view/offline_advisory/local_advisory_list.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/routes.dart';

import '../../FPO/Collect Soil Sample/collect_soildata_fromdevice.dart';

class NewCompanyAccess extends StatelessWidget {
  DashboardController controller;
  NewCompanyAccess({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      SizedBox(
        height: Get.height * 0.65,
        child: ListView(
            padding: const EdgeInsets.all(0),
            shrinkWrap: true,
            children: ListTile.divideTiles(
              context: context,
              tiles: [
                ListTile(
                  leading: Image.asset(
                    "assets/icons/home.png",
                    scale: 9.5,
                    color: MLColors.newBlueColor,
                  ),
                  title: Label(label: "Home".tr),
                  onTap: () {
                    if (Get.currentRoute == Routes.dashboard) {
                      Get.back();
                    } else {
                      Get.back();
                      Get.toNamed(Routes.dashboard);
                    }
                  },
                ),
                // ### ==========================Moisture Sensor===============================

                if ((controller.refreshResp[0].isMoistureSensorOpted ??
                        false) &&
                    (controller.role == "12" ||
                        controller.role == "13" ||
                        controller.role == "14" ||
                        controller.role == "15" ||
                        controller.role == "16"))
                  ExpansionTile(
                      initiallyExpanded:
                          (Get.currentRoute == Routes.viewMoistureSensorData)
                              ? true
                              : false,
                      shape: Border.all(color: Colors.transparent),
                      leading: Image.asset(
                        "assets/images/metering.png",
                        scale: 9.5,
                        color: MLColors.newBlueColor,
                      ),
                      title: Label(
                        label: 'moistureSensors'.tr,
                      ),
                      children: ListTile.divideTiles(
                        context: context,
                        tiles: [
                          Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: ListTile(
                              leading: Image.asset(
                                "assets/newIcons/dashboard.png",
                                scale: 9.5,
                                color: MLColors.newBlueColor,
                              ),
                              title: Text("viewDataShowGraph".tr),
                              onTap: () {
                                if (Get.currentRoute ==
                                    Routes.viewMoistureSensorData) {
                                  Get.back();
                                } else {
                                  Get.toNamed(Routes.viewMoistureSensorData);
                                }
                              },
                            ),
                          ),
                        ],
                      ).toList()),

                // if (controller.isFPO == true ||
                //     controller.isFPOManagementUser.value)
                ExpansionTile(
                    shape: Border.all(color: Colors.transparent),
                    initiallyExpanded: (Get.currentRoute == Routes.listoffarmer)
                        ? true
                        : false,
                    leading: Image.asset(
                      "assets/images/farmers.png",
                      scale: 9.5,
                      color: MLColors.newBlueColor,
                    ),
                    title: Label(
                      label: 'manageFarmers'.tr,
                    ),
                    children: ListTile.divideTiles(
                      context: context,
                      tiles: [
                        if (controller.role == "12" ||
                            controller.role == "13" ||
                            controller.role == "14" ||
                            controller.role == "15" ||
                            controller.role == "16" ||
                            controller.role == "17")
                          Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: ListTile(
                              leading: Image.asset(
                                "assets/images/viewfarmer.png",
                                height: 25,
                                color: MLColors.newBlueColor,
                              ),
                              title: Text("Farmers".tr),
                              onTap: () {
                                Get.back();
                                Get.offNamedUntil(
                                  Routes.listoffarmer,
                                  (route) => route.isFirst,
                                );
                              },
                            ),
                          ),
                        if (controller.role == "12" || controller.role == "17")
                          Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: ListTile(
                              leading: Image.asset(
                                "assets/newIcons/requests.png",
                                scale: 9.5,
                                color: MLColors.newBlueColor,
                              ),
                              title: Text("Manage Requests".tr),
                              onTap: () {
                                debugPrint(Get.currentRoute);
                                Get.back();
                                Get.offNamedUntil(
                                  Routes.listoffarmersRequestforfpo,
                                  (route) => route.isFirst,
                                );
                              },
                            ),
                          ),
                        //? Role 14 means Company Agronomist Login
                        if (controller.role == "14")
                          Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: ListTile(
                              leading: const Icon(
                                Icons.add_outlined,
                                color: MLColors.newBlueColor,
                              ),
                              // Image.asset(
                              //   MLconst.addPerson,
                              //   scale: 9.5,
                              //   color: MLColors.newBlueColor,
                              // ),
                              title: Text("addFarmer".tr),
                              onTap: () {
                                debugPrint(Get.currentRoute);
                                Get.back();
                                // Get.to(AddFarmerPage());
                                Get.offNamedUntil(
                                  Routes.addFarmerPage,
                                  (route) => route.isFirst,
                                );
                              },
                            ),
                          ),
                      ],
                    ).toList()),

                // ==========================SoilTestKit===========================

                if (controller.isSoilTestKitOpted &&
                    (controller.role == "12" || controller.role == "17"))
                  ListTile(
                    leading: const Icon(
                      CupertinoIcons.lab_flask_solid,
                      color: MLColors.newBlueColor,
                      size: 25,
                    ),
                    // title: Text("SoilSample".tr),
                    title: Text("CollectSoilSample".tr),
                    onTap: () {
                      // print(Get.currentRoute);
                      if (Get.currentRoute == "/SoilSampleSummaryScreen") {
                        Get.back();
                      } else {
                        Get.back();
                        controller.role != '7'
                            ? Get.to(() => const SoilSampleSummaryScreen())
                            : Get.to(
                                () => const SoilSampleSummaryScreenForFarmer());
                      }
                    },
                  ),
                if (controller.isSoilTestKitOpted &&
                    (controller.role == "12" || controller.role == "17"))
                  ListTile(
                    leading: const Icon(
                      CupertinoIcons.doc_text_viewfinder,
                      color: MLColors.newBlueColor,
                      size: 25,
                    ),
                    title: Text("IntegrateSoilSample".tr),
                    onTap: () {
                      if (Get.currentRoute == "/CollectSoilTestFromDevice") {
                        Get.back();
                      } else {
                        Get.back();
                        Get.to(() => const CollectSoilTestFromDevice());
                      }
                    },
                  ),
                if (controller.role != "12" && controller.role != "17")
                  ListTile(
                    leading: const Icon(
                      CupertinoIcons.doc_text_viewfinder,
                      color: MLColors.newBlueColor,
                      size: 25,
                    ),
                    title: Label(label: 'View Soil Test Report'.tr),
                    onTap: () {
                      Get.to(() => const ViewSoilSampleList());
                    },
                  ),
                ListTile(
                  leading: Image.asset(
                    "assets/newIcons/mandirates.png",
                    scale: 9.5,
                    color: MLColors.newBlueColor,
                  ),
                  // minLeadingWidth: 10,

                  title: Label(
                    label: "mandiRate".tr,
                  ),
                  //  Text("mandiRate".tr),
                  onTap: () {
                    if (Get.currentRoute == Routes.watchList) {
                      Get.back();
                    } else {
                      var controller = Get.put(MandiRateController());
                      controller.isWatchListLoading.value = true;
                      Get.back();
                      Get.toNamed(Routes.watchList);
                    }
                  },
                ),
                ListTile(
                  leading: Image.asset(
                    "assets/images/logout.png",
                    color: MLColors.newBlueColor,
                    scale: 9.5,
                  ),
                  title: Label(label: "Log Out".tr),
                  onTap: () {
                    Get.dialog(
                      AlertDialog(
                        // backgroundColor: Colors.white,

                        title: Center(child: Text("Log Out".tr)),
                        content: SizedBox(
                          // color: Colors.white,
                          height: Get.height * 0.35,
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                Text(
                                  "Are you sure you want to Log-Out ?".tr,
                                  textAlign: TextAlign.center,
                                ),
                                Image.asset(
                                  "assets/images/logOutImage.png",
                                  height: Get.height * 0.2,
                                  fit: BoxFit.fitWidth,
                                  // color: MLColors.newBlueColor,
                                  // scale: 10,
                                ),
                                SizedBox(
                                  width: Get.width,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: MLButton(
                                          text: "Yes".tr,
                                          onTap: () async {
                                            Get.find<DashboardController>()
                                                .logout();
                                          },
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 10,
                                      ),
                                      Expanded(
                                        child: MLButton(
                                          text: "No".tr,
                                          onTap: () {
                                            Get.back();
                                          },
                                        ),
                                      )
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ).toList()),
      ),
    ]);
  }
}
