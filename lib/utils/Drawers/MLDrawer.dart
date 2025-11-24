import 'dart:developer';
import 'dart:io';

import 'package:flutter/Material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/FPO/uploadVideoForCrop/upload_video.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/ManagmentUser/list_of_farmer.dart';
import 'package:meerolink/Views/langselection.dart';
import 'package:meerolink/horticulture_health_card/Views/health_card_farmer_list.dart';
import 'package:meerolink/mandiRate/controller/mandi_rate_controller.dart';
import 'package:meerolink/new_advisory/view/index.dart';
import 'package:meerolink/new_advisory/view/offline_advisory/local_advisory_list.dart';
import 'package:meerolink/utils/Drawers/isMeerosureOptedDrawerItem.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/routes.dart';

import '../../FPO/Collect Soil Sample/collect_soildata_fromdevice.dart';
import '../../FPO/SoilSampleCollection/soil_sample_data.dart';
import '../../Farmer/Soil Sample/soil_sample_list.dart';
import '../../Plan_Payment/View/payment_history_page.dart';
import '../../bmc/view/details.dart';
import '../../new_advisory/view/pending_action_page.dart';
import '../../widgets/circular_face_avtar.dart';
import '../Widget/deleteaccount.dart';
import 'bmc_customer_drawer.dart';
import 'company_drawer.dart';

class MLDrawer extends StatelessWidget {
  MLDrawer({super.key});

  final DashboardController _controller = Get.find<DashboardController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() => _controller.dataisrefreshing.value
        ? const LoadingBox()
        : _controller.refreshResp.isEmpty
            ? SafeArea(
                child: SizedBox(
                  child: ListTile(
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
                ),
              )
            : _controller.role == "12" ||
                    _controller.role == "13" ||
                    _controller.role == "14" ||
                    _controller.role == "15" ||
                    _controller.role == "16" ||
                    _controller.role == "17"
                ? CompanyDrawer()
                : Container(
                    color: Colors.white,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(
                          height: Get.height * 0.25,
                          width: Get.width,
                          child: _controller.isprofileLoading.value
                              ? const LoadingBox()
                              : Container(
                                  height: Get.height * 0.25,
                                  width: Get.width,
                                  decoration: const BoxDecoration(
                                      color: MLColors.newBlueColor,
                                      image: DecorationImage(
                                          image: AssetImage(
                                            'assets/images/profileBackground.png',
                                          ),
                                          fit: BoxFit.fill)),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _controller.profileresp.isNotEmpty
                                          ? SafeArea(
                                              child: GestureDetector(
                                                onTap: () {
                                                  if (Get.currentRoute ==
                                                      Routes.profile) {
                                                    Get.back();
                                                  } else {
                                                    Get.back();
                                                    Get.toNamed(Routes.profile);
                                                  }
                                                },
                                                child: FaceCropAvatar(
                                                  imageUrl: _controller
                                                          .profileresp[0]
                                                          .profile
                                                          ?.avatar ??
                                                      "",
                                                  diameter:
                                                      80, // taller to fit more of the upper body
// ),

                                                  // SizedBox(
                                                  //   width: 80,
                                                  //   height: 80,
                                                  //   child: ClipOval(
                                                  //     child: OverflowBox(
                                                  //       maxHeight: double.infinity,
                                                  //       alignment:
                                                  //           Alignment.topCenter,
                                                  //       child: SafeNetworkImage(
                                                  //         imageUrl: _controller
                                                  //             .profileresp[0]
                                                  //             .profile
                                                  //             ?.avatar,
                                                  //         width: 80,
                                                  //         height:
                                                  //             160, // taller image to allow cropping
                                                  //         fit: BoxFit.cover,
                                                  //       ),
                                                  //     ),
                                                  //   ),

                                                  // ClipOval(
                                                  //   clipBehavior: Clip.antiAlias,
                                                  //   child: SafeNetworkImage(
                                                  //     imageUrl: _controller
                                                  //         .profileresp[0]
                                                  //         .profile
                                                  //         ?.avatar,
                                                  //     radius: 40,
                                                  //     // fit: BoxFit.cover,
                                                  //     // width: 80,
                                                  //     height: 80,
                                                  //   ),
                                                  // child: CircleAvatar(
                                                  //   backgroundColor: Colors.white,
                                                  //   maxRadius: 40,
                                                  //   backgroundImage: NetworkImage(
                                                  //       _controller.profileresp[0]
                                                  //                   .profile !=
                                                  //               null
                                                  //           ? _controller
                                                  //               .profileresp[0]
                                                  //               .profile!
                                                  //               .avatar!
                                                  //           : ''),
                                                  // ),
                                                ),
                                              ),
                                            )
                                          : const SizedBox(),
                                      const SizedBox(
                                        height: 5,
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          if (Get.currentRoute ==
                                              Routes.profile) {
                                            Get.back();
                                          } else {
                                            Get.back();
                                            Get.toNamed(Routes.profile);
                                          }
                                        },
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              "${_controller.salutaion} ${_controller.firstname} ${_controller.lastname}",
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 18),
                                            ),
                                            const SizedBox(
                                              width: 10,
                                            ),
                                            const Icon(
                                              Icons.edit,
                                              color: Colors.white,
                                              size: 20,
                                            )
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                        Stack(children: [
                          SizedBox(
                            height: Get.height * 0.65,
                            child: _controller.isBMCOpted == true &&
                                    _controller.isFPO != true
                                ? const BMCCustomerDrawer()
                                : ListView(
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
                                          // color: MLColors.newBlueColor,
                                          title: Label(label: "Home".tr),
                                          onTap: () {
                                            if (Get.currentRoute ==
                                                Routes.dashboard) {
                                              Get.back();
                                            } else {
                                              Get.back();
                                              Get.toNamed(Routes.dashboard);
                                            }
                                          },
                                        ),

                                        if (_controller.role != "7" &&
                                            _controller.role != "2")
                                          ExpansionTile(
                                              shape: Border.all(
                                                  color: Colors.transparent),
                                              initiallyExpanded: (Get
                                                              .currentRoute ==
                                                          Routes.nft ||
                                                      Get.currentRoute ==
                                                          Routes.fpoProduction)
                                                  ? true
                                                  : false,
                                              leading: Image.asset(
                                                "assets/newIcons/profile.png",
                                                scale: 9.5,
                                                color: MLColors.newBlueColor,
                                              ),
                                              title: Label(
                                                label: 'manageProfile'.tr,
                                              ),
                                              children: ListTile.divideTiles(
                                                context: context,
                                                tiles: [
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 0),
                                                    child: ListTile(
                                                      leading: Image.asset(
                                                        "assets/newIcons/nft.png",
                                                        scale: 9.5,
                                                        color: MLColors
                                                            .newBlueColor,
                                                      ),
                                                      title: Text("viewNFT".tr),
                                                      onTap: () {
                                                        if (Get.currentRoute ==
                                                            Routes.nft) {
                                                          Get.back();
                                                        } else {
                                                          Get.back();
                                                          Get.toNamed(
                                                              Routes.nft);
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 0),
                                                    child: ListTile(
                                                      leading: Image.asset(
                                                        "assets/newIcons/productions.png",
                                                        scale: 9.5,
                                                        color: MLColors
                                                            .newBlueColor,
                                                      ),
                                                      title: Text(
                                                          "addViewProduction"
                                                              .tr),
                                                      onTap: () {
                                                        if (Get.currentRoute ==
                                                            Routes
                                                                .fpoProduction) {
                                                          Get.back();
                                                        } else {
                                                          Get.back();
                                                          Get.toNamed(Routes
                                                              .fpoProduction);
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                  if (_controller.dataEntryAt ==
                                                      "CategoryLevel")
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 10),
                                                      child: ListTile(
                                                        leading: Image.asset(
                                                          "assets/images/videoIcon.png",
                                                          color: MLColors
                                                              .newBlueColor,
                                                          scale: 9.5,
                                                        ),
                                                        title: Text(
                                                            "uploadBrandingVideo"
                                                                .tr),
                                                        onTap: () {
                                                          Get.back();
                                                          Get.to(
                                                              const UploadBranding());
                                                          // if (Get.currentRoute ==
                                                          //     Routes.fpoProduction) {
                                                          //   Get.back();
                                                          // } else {
                                                          //   Get.toNamed(Routes.fpoProduction);
                                                          // }
                                                        },
                                                      ),
                                                    ),
                                                ],
                                              ).toList()),

                                        // Column(
                                        //   children: [

                                        if (_controller.role == "2")
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(left: 0),
                                            child: ListTile(
                                              leading: Image.asset(
                                                "assets/newIcons/productions.png",
                                                scale: 9.5,
                                                color: MLColors.newBlueColor,
                                              ),
                                              title: Label(
                                                  label:
                                                      "addViewProduction".tr),
                                              onTap: () {
                                                if (Get.currentRoute ==
                                                    Routes.fpoProduction) {
                                                  Get.back();
                                                } else {
                                                  Get.back();
                                                  Get.toNamed(
                                                      Routes.fpoProduction);
                                                }
                                              },
                                            ),
                                          ),

                                        //   ],
                                        // ),

                                        if (_controller.role == "7")
                                          ExpansionTile(
                                              shape: Border.all(
                                                  color: Colors.transparent),
                                              initiallyExpanded: (Get
                                                              .currentRoute ==
                                                          Routes.nft ||
                                                      Get.currentRoute ==
                                                          Routes.farm ||
                                                      Get.currentRoute ==
                                                          Routes
                                                              .farmerProduction ||
                                                      Get.currentRoute ==
                                                          Routes
                                                              .listofFPORequestforFarmer)
                                                  ? true
                                                  : false,
                                              leading: Image.asset(
                                                "assets/newIcons/profile.png",
                                                scale: 9.5,
                                                color: MLColors.newBlueColor,
                                              ),
                                              title: Label(
                                                label: 'manageProfile'.tr,
                                              ),
                                              children: ListTile.divideTiles(
                                                context: context,
                                                tiles: [
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 10),
                                                    child: ListTile(
                                                      leading: Image.asset(
                                                        "assets/newIcons/nft.png",
                                                        scale: 9.5,
                                                        color: MLColors
                                                            .newBlueColor,
                                                      ),
                                                      title: Text("viewNFT".tr),
                                                      onTap: () {
                                                        if (Get.currentRoute ==
                                                            Routes.nft) {
                                                          Get.back();
                                                        } else {
                                                          Get.back();
                                                          Get.toNamed(
                                                              Routes.nft);
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 10),
                                                    child: ListTile(
                                                      leading: Image.asset(
                                                        "assets/newIcons/farmblock.png",
                                                        scale: 9.5,
                                                        color: MLColors
                                                            .newBlueColor,
                                                      ),
                                                      // const Icon(
                                                      //   CupertinoIcons.skew,
                                                      //   color: Colors.green,
                                                      //   size: 30,
                                                      // ),
                                                      title: Text(
                                                          "addViewFarmblock"
                                                              .tr),
                                                      onTap: () {
                                                        Get.back();
                                                        Get.offNamedUntil(
                                                          Routes.farm,
                                                          (route) =>
                                                              route.isFirst,
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 10),
                                                    child: ListTile(
                                                      leading: Image.asset(
                                                        "assets/newIcons/productions.png",
                                                        scale: 9.5,
                                                        color: MLColors
                                                            .newBlueColor,
                                                      ),
                                                      title: Text(
                                                          "addViewProduction"
                                                              .tr),
                                                      onTap: () {
                                                        if (Get.currentRoute ==
                                                            Routes
                                                                .farmerProduction) {
                                                          Get.back();
                                                        } else {
                                                          Get.back();
                                                          Get.toNamed(Routes
                                                              .farmerProduction);
                                                        }
                                                        //   Get.to(const FarmerProduction());
                                                      },
                                                    ),
                                                  ),
                                                  if (_controller
                                                          .linkingRequestPending >
                                                      0)
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 10),
                                                      child: ListTile(
                                                        leading: Image.asset(
                                                          "assets/newIcons/requests.png",
                                                          scale: 9.5,
                                                          color: MLColors
                                                              .newBlueColor,
                                                        ),
                                                        title: Text(
                                                            "FPO Requests".tr),
                                                        onTap: () {
                                                          if (Get.currentRoute ==
                                                              Routes
                                                                  .listofFPORequestforFarmer) {
                                                            Get.back();
                                                          } else {
                                                            Get.back();
                                                            Get.toNamed(Routes
                                                                .listofFPORequestforFarmer);
                                                          }
                                                          //   Get.to(const FarmerProduction());
                                                        },
                                                      ),
                                                    ),
                                                ],
                                              ).toList()),
// _controller.isFPO == true
// ! As per conversation with Hiren sir Remove isFPO flag to show all farmers on role 2 Date :05 April 2025 01:50PM
                                        if (_controller.role == '2' ||
                                            _controller
                                                .isFPOManagementUser.value)
                                          ExpansionTile(
                                              shape: Border.all(
                                                  color: Colors.transparent),
                                              initiallyExpanded: (Get
                                                          .currentRoute ==
                                                      Routes.listoffarmer)
                                                  ? true
                                                  : (_controller.role != "7" &&
                                                          Get.currentRoute ==
                                                              Routes
                                                                  .listoffarmersRequestforfpo)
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
                                                  if (_controller
                                                      .isFPOManagementUser
                                                      .value)
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 10),
                                                      child: ListTile(
                                                        leading: Image.asset(
                                                          "assets/images/viewfarmer.png",
                                                          height: 25,
                                                          color: MLColors
                                                              .newBlueColor,
                                                        ),
                                                        title:
                                                            Text("Farmers".tr),
                                                        onTap: () {
                                                          Get.back();
                                                          Get.to(() =>
                                                              const ListOfFarmers());
                                                        },
                                                      ),
                                                    ),
                                                  if (_controller.role != "7")
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 10),
                                                      child: ListTile(
                                                        leading: Image.asset(
                                                          "assets/images/viewfarmer.png",
                                                          height: 25,
                                                          color: MLColors
                                                              .newBlueColor,
                                                        ),
                                                        // const Icon(
                                                        //   CupertinoIcons.person_3_fill,
                                                        //   color: Colors.green,
                                                        //   size: 30,
                                                        // ),
                                                        title:
                                                            Text("Farmers".tr),
                                                        onTap: () {
                                                          Get.back();
                                                          Get.offNamedUntil(
                                                            Routes.listoffarmer,
                                                            (route) =>
                                                                route.isFirst,
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  if (_controller.role != "7" &&
                                                      _controller
                                                              .linkingRequestPending >
                                                          0)
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 10),
                                                      child: ListTile(
                                                        leading: Image.asset(
                                                          "assets/newIcons/requests.png",
                                                          scale: 9.5,
                                                          color: MLColors
                                                              .newBlueColor,
                                                        ),
                                                        title: Text(
                                                            "Manage Requests"
                                                                .tr),
                                                        onTap: () {
                                                          debugPrint(
                                                              Get.currentRoute);
                                                          Get.back();
                                                          Get.offNamedUntil(
                                                            Routes
                                                                .listoffarmersRequestforfpo,
                                                            (route) =>
                                                                route.isFirst,
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                ],
                                              ).toList()),
                                        if (_controller.isBMCOpted == true)
                                          ListTile(
                                            leading: Image.asset(
                                              "assets/images/minibar.png",
                                              color: MLColors.newBlueColor,
                                              scale: 9,
                                            ),
                                            title:
                                                Text("VIEW_BMC_DASHBOARD".tr),
                                            onTap: () {
                                              if (Get.currentRoute ==
                                                  "/BMCDetails") {
                                                Get.back();
                                              } else {
                                                Get.back();
                                                Get.to(
                                                    () => const BMCDetails());
                                              }
                                            },
                                          ),

                                        if (_controller.refreshResp[0]
                                                .isMoistureSensorOpted ??
                                            false)
                                          ExpansionTile(
                                              initiallyExpanded: (Get
                                                              .currentRoute ==
                                                          Routes
                                                              .viewMoistureSensorData ||
                                                      Get.currentRoute ==
                                                          Routes
                                                              .irrigationlist ||
                                                      Get.currentRoute ==
                                                          Routes
                                                              .fertilizerandPesticide)
                                                  ? true
                                                  : false,
                                              shape: Border.all(
                                                  color: Colors.transparent),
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
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 10),
                                                    child: ListTile(
                                                      leading: Image.asset(
                                                        "assets/newIcons/dashboard.png",
                                                        scale: 9.5,
                                                        color: MLColors
                                                            .newBlueColor,
                                                      ),
                                                      title: Text(
                                                          "viewDataShowGraph"
                                                              .tr),
                                                      onTap: () {
                                                        if (Get.currentRoute ==
                                                            Routes
                                                                .viewMoistureSensorData) {
                                                          Get.back();
                                                        } else {
                                                          Get.toNamed(Routes
                                                              .viewMoistureSensorData);
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                  if (_controller.role == "7")
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 10),
                                                      child: ListTile(
                                                        leading: Image.asset(
                                                          "assets/images/irrigations.png",
                                                          height: 25,
                                                          // scale: 9.5,
                                                          color: MLColors
                                                              .newBlueColor,
                                                        ),
                                                        title: Text(
                                                            "Irrigation".tr),
                                                        onTap: () {
                                                          Get.back();
                                                          Get.offNamedUntil(
                                                            Routes
                                                                .irrigationlist,
                                                            (route) =>
                                                                route.isFirst,
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  if (_controller.role == "7")
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 10),
                                                      child: ListTile(
                                                        leading: const Icon(
                                                          CupertinoIcons
                                                              .lab_flask,
                                                          color: MLColors
                                                              .newBlueColor,
                                                          size: 25,
                                                        ),
                                                        title: Text(
                                                            "Fertilizer / Pesticide"
                                                                .tr),
                                                        onTap: () {
                                                          Get.back();
                                                          Get.offNamedUntil(
                                                            Routes
                                                                .fertilizerandPesticide,
                                                            (route) =>
                                                                route.isFirst,
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                ],
                                              ).toList()),

                                        if (_controller
                                            .refreshResp[0].isMeeroSureOpted!)
                                          IsMeerosureOptedDrawerItems(),

                                        // ==========================SoilTestKit===========================
                                        if (_controller.isSoilTestKitOpted ==
                                                true ||
                                            _controller.role == "7")
                                          ExpansionTile(
                                            initiallyExpanded: (Get
                                                            .currentRoute ==
                                                        Routes
                                                            .fPOSoilFarmerMapping ||
                                                    Get.currentRoute ==
                                                        Routes
                                                            .soilSampleSummaryScreenForFarmer)
                                                ? true
                                                : false,
                                            shape: Border.all(
                                                color: Colors.transparent),
                                            leading: Image.asset(
                                              "assets/icons/plant.png",
                                              color: MLColors.newBlueColor,
                                              scale: 9,
                                            ),
                                            title:
                                                Label(label: 'soilTesting'.tr),
                                            children: ListTile.divideTiles(
                                                context: context,
                                                tiles: [
                                                  if (_controller
                                                          .isSoilTestKitOpted ||
                                                      _controller.role == "7")
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 10),
                                                      child: ListTile(
                                                        leading: Image.asset(
                                                          "assets/icons/test-sample.png",
                                                          color: MLColors
                                                              .newBlueColor,
                                                          scale: 9,
                                                        ),
                                                        title: Label(
                                                            label:
                                                                "CollectSoilSample"
                                                                    .tr),
                                                        onTap: () {
                                                          // print(Get.currentRoute);
                                                          if (Get.currentRoute ==
                                                              "/SoilSampleSummaryScreen") {
                                                            Get.back();
                                                          } else {
                                                            Get.back();
                                                            _controller.role !=
                                                                    '7'
                                                                ? Get.to(() =>
                                                                    const SoilSampleSummaryScreen())
                                                                : Get.to(() =>
                                                                    const SoilSampleSummaryScreenForFarmer());
                                                          }
                                                        },
                                                      ),
                                                    ),
                                                  if (_controller.role == '7')
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 10),
                                                      child: ListTile(
                                                        leading: Image.asset(
                                                          "assets/icons/test.png",
                                                          color: MLColors
                                                              .newBlueColor,
                                                          scale: 9,
                                                        ),
                                                        title: Label(
                                                            label:
                                                                "fpoCompanySoilTestMapping"
                                                                    .tr),
                                                        onTap: () {
                                                          Get.offNamedUntil(
                                                              Routes
                                                                  .fPOSoilFarmerMapping,
                                                              (route) => route
                                                                  .isFirst);
                                                        },
                                                      ),
                                                    ),
                                                  if (_controller.role != "7" &&
                                                      _controller
                                                          .isSoilTestKitOpted)
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              left: 10),
                                                      child: ListTile(
                                                        leading: const Icon(
                                                          CupertinoIcons
                                                              .doc_text_viewfinder,
                                                          color: MLColors
                                                              .newBlueColor,
                                                          size: 25,
                                                        ),
                                                        title: Text(
                                                            "IntegrateSoilSample"
                                                                .tr),
                                                        onTap: () {
                                                          if (Get.currentRoute ==
                                                              "/CollectSoilTestFromDevice") {
                                                            Get.back();
                                                          } else {
                                                            Get.back();
                                                            Get.to(() =>
                                                                const CollectSoilTestFromDevice());
                                                          }
                                                        },
                                                      ),
                                                    ),
                                                ]).toList(),
                                          ),

                                        // Advisory=====================================================

                                        if (_controller.role == "7")
                                          ListTile(
                                            leading: Image.asset(
                                              "assets/images/advisoryIcon.png",
                                              scale: 16,
                                              color: MLColors.newBlueColor,
                                            ),
                                            // minLeadingWidth: 10,

                                            title: Label(label: 'advisory'.tr),
                                            //  Text("mandiRate".tr),
                                            onTap: () {
                                              Get.back();
                                              Get.to(
                                                  () => const AdvisoryIndex());
                                            },
                                          ),
                                        if (_controller.role == "7")
                                          ListTile(
                                            leading: Image.asset(
                                              "assets/images/documents.png",
                                              scale: 8,
                                              color: MLColors.newBlueColor,
                                            ),
                                            // minLeadingWidth: 10,

                                            title: Label(
                                                label: 'pendingActions'.tr),
                                            //  Text("mandiRate".tr),
                                            onTap: () {
                                              Get.back();
                                              Get.to(() =>
                                                  const PendingActionPage());
                                            },
                                          ),
                                        if (_controller.role == "7")
                                          ListTile(
                                            leading: Image.asset(
                                              "assets/icons/save.png",
                                              scale: 9,
                                              color: MLColors.newBlueColor,
                                            ),
                                            // minLeadingWidth: 10,

                                            title: Label(
                                                label: 'savedAdvisory'.tr),
                                            //  Text("mandiRate".tr),
                                            onTap: () {
                                              Get.back();
                                              Get.to(() =>
                                                  const AdvisoryListPage());
                                            },
                                          ),
                                        if (_controller.isPaymentApplicable ==
                                            true)
                                          ListTile(
                                            leading: Image.asset(
                                                "assets/newIcons/phistory.png",
                                                scale: 18,
                                                color: MLColors.newBlueColor),
                                            title: Label(
                                                label: "PaymentHistory".tr),
                                            onTap: () {
                                              Get.back();
                                              Get.to(() =>
                                                  const PaymentHistoryPage());
                                            },
                                          ),

                                        // Advisory=====================================================
                                        // if (_controller.role != "7")
                                        // ExpansionTile(
                                        //   initiallyExpanded: (Get.currentRoute ==
                                        //               Routes.sendNotification ||
                                        //           Get.currentRoute ==
                                        //               Routes.viewNotifications)
                                        //       ? true
                                        //       : false,
                                        //   shape: Border.all(
                                        //       color: Colors.transparent),
                                        //   leading: Image.asset(
                                        //     "assets/images/manage-notifictions.png",
                                        //     scale: 9.5,
                                        //     color: MLColors.newBlueColor,
                                        //   ),
                                        //   title: Label(
                                        //       label: 'manageNotifications'.tr),
                                        //   children: ListTile.divideTiles(
                                        //       context: context,
                                        //       tiles: [
                                        //         // Padding(
                                        //         //   padding: const EdgeInsets.only(
                                        //         //     left: 10,
                                        //         //   ),
                                        //         //   child: ListTile(
                                        //         //     leading: Image.asset(
                                        //         //       "assets/newIcons/send-notification.png",
                                        //         //       scale: 9.5,
                                        //         //       color:
                                        //         //           MLColors.newBlueColor,
                                        //         //     ),
                                        //         //     title: Text(
                                        //         //         "Send Notification".tr),
                                        //         //     onTap: () {
                                        //         //       Get.back();
                                        //         //       Get.offNamedUntil(
                                        //         //         Routes.sendNotification,
                                        //         //         (route) => route.isFirst,
                                        //         //       );
                                        //         //     },
                                        //         //   ),
                                        //         // ),
                                        //         Padding(
                                        //           padding: const EdgeInsets.only(
                                        //             left: 10,
                                        //           ),
                                        //           child: ListTile(
                                        //             leading: Image.asset(
                                        //               "assets/newIcons/send-notification.png",
                                        //               scale: 9.5,
                                        //               color:
                                        //                   MLColors.newBlueColor,
                                        //             ),
                                        //             title: Text(
                                        //                 "Send Notification".tr),
                                        //             onTap: () {
                                        //               Get.back();
                                        //               Get.offNamedUntil(
                                        //                 Routes.viewNotifications,
                                        //                 (route) => route.isFirst,
                                        //               );
                                        //             },
                                        //           ),
                                        //         ),
                                        //       ]).toList(),
                                        // ),

                                        // if (_controller.role == "2")
                                        // ListTile(
                                        //   leading: Image.asset(
                                        //     "assets/newIcons/compost.png",
                                        //     scale: 11,
                                        //     color: MLColors.newBlueColor,
                                        //   ),
                                        //   title: Label(
                                        //       label: "${'CPP'.tr}/${'Compost'.tr}"),
                                        //   onTap: () {
                                        //     Get.back();
                                        //     Get.offNamedUntil(
                                        //       Routes.cppFarmerList,
                                        //       (route) => route.isFirst,
                                        //     );
                                        //   },
                                        // ),
                                        if (_controller.companyId == "1811")
                                          ListTile(
                                            leading: Image.asset(
                                              "assets/icons/healthCard.png",
                                              color: MLColors.newBlueColor,
                                              scale: 9,
                                            ),
                                            title: Text(
                                                "Horticulture Health Card".tr),
                                            onTap: () {
                                              Get.back();
                                              Get.to(() =>
                                                  const HealthCardFarmerList());
                                            },
                                          ),
                                        //! As per discussion with Hiren sir on 23 sep 2025  need to hide send notification
                                        // if (_controller.role != "7")
                                        //   ListTile(
                                        //     leading: Image.asset(
                                        //       "assets/newIcons/send-notification.png",
                                        //       scale: 9.5,
                                        //       color: MLColors.newBlueColor,
                                        //     ),
                                        //     title: Text("Send Notification".tr),
                                        //     onTap: () {
                                        //       Get.back();
                                        //       Get.offNamedUntil(
                                        //         Routes.viewNotifications,
                                        //         (route) => route.isFirst,
                                        //       );
                                        //     },
                                        //   ),
                                        // if (_controller.role == "7")
                                        ListTile(
                                          leading: Image.asset(
                                            "assets/newIcons/viewnotifications.png",
                                            scale: 9.5,
                                            color: MLColors.newBlueColor,
                                          ),
                                          title: Label(
                                              label: "viewNotifications".tr),
                                          onTap: () {
                                            Get.back();
                                            Get.offNamedUntil(
                                              Routes.listOfNotification,
                                              (route) => route.isFirst,
                                            );
                                          },
                                        ),

                                        if (_controller
                                                .isCompanyWebsiteMapped.value ==
                                            true)
                                          ListTile(
                                            leading: Image.asset(
                                              MLconst.websiteEnquiries,
                                              color: MLColors.newBlueColor,
                                              scale: 9.5,
                                            ),
                                            title: Label(
                                                label: "webSiteEnquiry".tr),
                                            onTap: () {
                                              if (Get.currentRoute ==
                                                  Routes.webSiteEnquiry) {
                                                Get.back();
                                              } else {
                                                Get.back();
                                                Get.toNamed(
                                                    Routes.webSiteEnquiry);
                                              }
                                              // Get.to(() => WebSiteEnquiry());
                                            },
                                          ),
                                        if (_controller.role == "2")
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(left: 0),
                                            child: ListTile(
                                              leading: Image.asset(
                                                "assets/newIcons/nft.png",
                                                scale: 9.5,
                                                color: MLColors.newBlueColor,
                                              ),
                                              title: Label(label: "viewNFT".tr),
                                              onTap: () {
                                                if (Get.currentRoute ==
                                                    Routes.nft) {
                                                  Get.back();
                                                } else {
                                                  Get.back();
                                                  Get.toNamed(Routes.nft);
                                                }
                                              },
                                            ),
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
                                            if (Get.currentRoute ==
                                                Routes.watchList) {
                                              Get.back();
                                            } else {
                                              var controller = Get.put(
                                                  MandiRateController());
                                              controller.isWatchListLoading
                                                  .value = true;
                                              Get.back();
                                              Get.toNamed(Routes.watchList);
                                            }
                                          },
                                        ),

                                        ListTile(
                                          leading: Image.asset(
                                            "assets/newIcons/contact.png",
                                            color: MLColors.newBlueColor,
                                            scale: 10,
                                          ),
                                          title: Label(label: "Contact Us".tr),
                                          onTap: () {
                                            Get.back();
                                            Get.offNamedUntil(
                                              Routes.contactus,
                                              (route) => route.isFirst,
                                            );
                                          },
                                        ),
                                        if (Platform.isIOS &&
                                            _controller.role ==
                                                "7") // Check if the device is an iPhone
                                          ListTile(
                                            leading: const Icon(
                                              CupertinoIcons.delete,
                                              color: MLColors.newBlueColor,
                                            ),
                                            title: Text('DELETE_ACCOUNT_REQUEST'
                                                .tr), // Show delete account button
                                            onTap: () async {
                                              _controller
                                                  .checkingAccountRequest(true);
                                              await _controller
                                                  .checkAccountDeletionRequest();
                                              // log(_controller.accountStatus ?? "null");
                                              var message = _controller
                                                          .accountStatus ==
                                                      "Exists"
                                                  ? "ACCOUNT_DELET_REQUEST_TO_ADMIN"
                                                      .tr
                                                  : null;
                                              _controller
                                                  .checkingAccountRequest(
                                                      false);
                                              Get.dialog(DeleteAccountDialog(
                                                message: message,
                                              )).then((value) async {
                                                if (value) {
                                                  _controller
                                                      .checkingAccountRequest(
                                                          true);
                                                  await _controller
                                                      .saveAccountDeletionRequest();
                                                  _controller
                                                      .checkingAccountRequest(
                                                          false);
                                                }
                                                log(value.toString());
                                              });
                                              // Handle delete account action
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

                                                title: Center(
                                                    child: Text("Log Out".tr)),
                                                content: SizedBox(
                                                  // color: Colors.white,
                                                  height: Get.height * 0.35,
                                                  child: SingleChildScrollView(
                                                    child: Column(
                                                      children: [
                                                        Text(
                                                          "Are you sure you want to Log-Out ?"
                                                              .tr,
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                        Image.asset(
                                                          "assets/images/logOutImage.png",
                                                          height:
                                                              Get.height * 0.2,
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
                                                                  text:
                                                                      "Yes".tr,
                                                                  onTap:
                                                                      () async {
                                                                    Get.find<
                                                                            DashboardController>()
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
                          if (_controller.checkingAccountRequest.value)
                            const LoadingBackgroungBox()
                        ]),
                        Container(
                          height: Get.height * 0.1,
                          width: Get.width,
                          color: Colors.white,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Text(_controller.refreshResp[0].rolename ?? ""),
                                GestureDetector(
                                  onTap: () {
                                    Get.to(() => SelectLang(
                                          isFromMLDrawer: true,
                                        ));
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        "assets/newIcons/language.png",
                                        color: MLColors.newBlueColor,
                                        scale: 9.5,
                                      ),
                                      const SizedBox(
                                        width: 10,
                                      ),
                                      Text(
                                        "Change Language".tr,
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                                InkWell(
                                  onTap: () {
                                    // Get.to(() => AdvisoryListPage());
                                  },
                                  child: Text(
                                      "${'App Version.-'.tr} ${_controller.version.value}"),
                                ),
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  ));
  }
}
