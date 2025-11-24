import 'package:flutter/Material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:meerolink/horticulture_health_card/Views/health_card_farmer_list.dart';
import 'package:meerolink/new_advisory/view/offline_advisory/local_advisory_list.dart';
import 'package:meerolink/utils/Drawers/company2015access.dart';

import '../../Dashboard/controller/dashboardcontroller.dart';
import '../../FPO/Collect Soil Sample/collect_soildata_fromdevice.dart';
import '../../FPO/SoilSampleCollection/soil_sample_data.dart';
import '../../FPO/widgets/label.dart';
import '../../Farmer/Soil Sample/soil_sample_list.dart';
import '../../SoilTest/View/view_soil_test_report.dart';
import '../../Views/langselection.dart';
import '../../mandiRate/controller/mandi_rate_controller.dart';
import '../Widget/button.dart';
import '../Widget/loading.dart';
import '../colors.dart';
import '../constants.dart';
import '../routes.dart';

class CompanyDrawer extends StatelessWidget {
  final DashboardController _controller = Get.find<DashboardController>();

  CompanyDrawer({super.key});
  List<String> companyIds = ["2015"];
  // He only need to visible Moisture sensor soil test kit farmer mandi contact and logout
  get isSpecialCompanyPermission {
    return companyIds.contains(_controller.companyId);
    // return false;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
                                  onTap: _controller.role == "12"
                                      ? () {
                                          if (Get.currentRoute ==
                                              Routes.profile) {
                                            Get.back();
                                          } else {
                                            Get.back();
                                            Get.toNamed(Routes.profile);
                                          }
                                        }
                                      : null,
                                  child: _controller.profileresp != null ||
                                          _controller.profileresp.isNotEmpty
                                      ? ClipOval(
                                          child: CircleAvatar(
                                            backgroundColor: Colors.white,
                                            maxRadius: 40,
                                            backgroundImage: NetworkImage(
                                                _controller.profileresp[0]
                                                            .profile !=
                                                        null
                                                    ? _controller.profileresp[0]
                                                        .profile!.avatar!
                                                    : ''),
                                          ),
                                        )
                                      : SizedBox(),
                                ),
                              )
                            : const SizedBox(),
                        const SizedBox(
                          height: 5,
                        ),
                        GestureDetector(
                          onTap: _controller.role == "12"
                              ? () {
                                  if (Get.currentRoute == Routes.profile) {
                                    Get.back();
                                  } else {
                                    Get.back();
                                    Get.toNamed(Routes.profile);
                                  }
                                }
                              : null,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "${_controller.salutaion} ${_controller.firstname} ${_controller.lastname}",
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 18),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              if (_controller.role == "12")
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
          isSpecialCompanyPermission
              ? NewCompanyAccess(
                  controller: _controller,
                )
              : Stack(children: [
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

                            if ((_controller
                                        .refreshResp[0].isMoistureSensorOpted ??
                                    false) &&
                                (_controller.role == "12" ||
                                    _controller.role == "13" ||
                                    _controller.role == "14" ||
                                    _controller.role == "15" ||
                                    _controller.role == "16"))
                              ExpansionTile(
                                  initiallyExpanded: (Get.currentRoute ==
                                          Routes.viewMoistureSensorData)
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
                                        padding:
                                            const EdgeInsets.only(left: 10),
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
                                              Get.toNamed(Routes
                                                  .viewMoistureSensorData);
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ).toList()),

                            // if (_controller.isFPO == true ||
                            //     _controller.isFPOManagementUser.value)
                            ExpansionTile(
                                shape: Border.all(color: Colors.transparent),
                                initiallyExpanded:
                                    (Get.currentRoute == Routes.listoffarmer)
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
                                    if (_controller.role == "12" ||
                                        _controller.role == "13" ||
                                        _controller.role == "14" ||
                                        _controller.role == "15" ||
                                        _controller.role == "16" ||
                                        _controller.role == "17")
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(left: 10),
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
                                    if (_controller.role == "12" ||
                                        _controller.role == "17")
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(left: 10),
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
                                    if (_controller.role == "14")
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(left: 10),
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
                            // if (_controller.isBMCOpted == true)
                            //   ListTile(
                            //     leading: Image.asset(
                            //       "assets/images/minibar.png",
                            //       color: MLColors.newBlueColor,
                            //       scale: 9,
                            //     ),
                            //     title: Text("VIEW_BMC_DASHBOARD".tr),
                            //     onTap: () {
                            //       if (Get.currentRoute == "/BMCDetails") {
                            //         Get.back();
                            //       } else {
                            //         Get.back();
                            //         Get.to(() => BMCDetails());
                            //       }
                            //     },
                            //   ),

                            // ==========================meeTAGs===============================

                            // if (_controller.refreshResp[0].isMeeroSureOpted!)
                            if ((_controller.refreshResp[0].isMeeroSureOpted ??
                                    false) &&
                                (_controller.role != "14" &&
                                    _controller.role != "15" &&
                                    _controller.role != "17"))
                              ExpansionTile(
                                  initiallyExpanded:
                                      (Get.currentRoute == Routes.heatmap ||
                                              Get.currentRoute ==
                                                  Routes.feedBackList)
                                          ? true
                                          : false,
                                  shape: Border.all(color: Colors.transparent),
                                  leading: Image.asset(
                                    MLconst.meeTAGIcon,
                                    scale: 7.5,
                                    color: MLColors.newBlueColor,
                                  ),
                                  title: Label(
                                    label: "MeeroSure".tr,
                                  ),
                                  children: ListTile.divideTiles(tiles: [
                                    Padding(
                                      padding: const EdgeInsets.only(left: 10),
                                      child: ListTile(
                                        leading: Image.asset(
                                          "assets/images/heatmap.png",
                                          scale: 9,
                                          color: MLColors.newBlueColor,
                                          filterQuality: FilterQuality.high,
                                        ),
                                        title: Text("HeatMap".tr),
                                        onTap: () {
                                          if (Get.currentRoute ==
                                              Routes.heatmap) {
                                            Get.back();
                                          } else {
                                            Get.toNamed(Routes.heatmap);
                                          }
                                        },
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 10),
                                      child: ListTile(
                                        leading: Image.asset(
                                          "assets/images/rate.png",
                                          height: 25,
                                          color: MLColors.newBlueColor,
                                          filterQuality: FilterQuality.high,
                                        ),
                                        title: Text("Feedback".tr),
                                        onTap: () {
                                          //Get.to(() => FeedbacklistPage());
                                          Get.toNamed(Routes.feedBackList);
                                        },
                                      ),
                                    ),
                                  ], context: context)
                                      .toList()),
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
                                  var controller =
                                      Get.put(MandiRateController());
                                  controller.isWatchListLoading.value = true;
                                  Get.back();
                                  Get.toNamed(Routes.watchList);
                                }
                              },
                            ),
                            // ==========================SoilTestKit===========================

                            if (_controller.isSoilTestKitOpted &&
                                (_controller.role == "12" ||
                                    _controller.role == "17"))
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
                                  if (Get.currentRoute ==
                                      "/SoilSampleSummaryScreen") {
                                    Get.back();
                                  } else {
                                    Get.back();
                                    _controller.role != '7'
                                        ? Get.to(() =>
                                            const SoilSampleSummaryScreen())
                                        : Get.to(() =>
                                            const SoilSampleSummaryScreenForFarmer());
                                  }
                                },
                              ),
                            if (_controller.isSoilTestKitOpted &&
                                (_controller.role == "12" ||
                                    _controller.role == "17"))
                              ListTile(
                                leading: const Icon(
                                  CupertinoIcons.doc_text_viewfinder,
                                  color: MLColors.newBlueColor,
                                  size: 25,
                                ),
                                title: Text("IntegrateSoilSample".tr),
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
                            if (_controller.role != "12" &&
                                _controller.role != "17")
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
                            // ListTile(
                            //   leading: const Icon(
                            //     CupertinoIcons.doc_text_viewfinder,
                            //     color: MLColors.newBlueColor,
                            //     size: 25,
                            //   ),
                            //   title: Label(label: 'FPO/Company Soil Test Mapping'.tr),
                            //   onTap: () {
                            //     Get.to(() => const CompanySoilTestMapping());
                            //   },
                            // ),
                            // ===================================Advisory========================================

                            if (_controller.role == "14" ||
                                _controller.role == "15")
                              ExpansionTile(
                                shape: Border.all(color: Colors.transparent),
                                initiallyExpanded:
                                    Get.currentRoute == Routes.allAdvisory ||
                                            Get.currentRoute ==
                                                Routes.pendingAdvisoryList
                                        ? true
                                        : false,
                                leading: Image.asset(
                                  "assets/images/advice.png",
                                  scale: 9.5,
                                  color: MLColors.newBlueColor,
                                ),

                                title: Label(label: "ViewAdvisory".tr),
                                // shape: ,
                                children: [
                                  //! As per 27th Nov 24 While showing demo to PI Show Advisory To All Company users Hence removing If condition on above role 12 and below to show all By Hiren sir

                                  //! As per 03 April 2025 As per discussion with Hiren sir over a call show all advisory only to role 14 and 15
                                  if (_controller.role == "14" ||
                                      _controller.role == "15")
                                    Padding(
                                      padding: const EdgeInsets.only(left: 20),
                                      child: ListTile(
                                        leading: Image.asset(
                                          "assets/images/communication.png",
                                          color: MLColors.newBlueColor,
                                          scale: 9,
                                        ),
                                        title: Text("AllAdvisory".tr),
                                        onTap: () {
                                          Get.back();
                                          Get.offNamedUntil(Routes.allAdvisory,
                                              (route) => route.isFirst);
                                          // Get.to(() => const AllAdvisory());
                                        },
                                      ),
                                    ),
                                  if (_controller.role == "14" ||
                                      _controller.role == "15")
                                    Padding(
                                      padding: const EdgeInsets.only(left: 20),
                                      child: ListTile(
                                        leading: Image.asset(
                                          "assets/images/counseling.png",
                                          color: MLColors.newBlueColor,
                                          scale: 9,
                                        ),
                                        title: Text("PendingAdvisory".tr),
                                        onTap: () {
                                          // Get.back();
                                          Get.offNamedUntil(
                                              Routes.pendingAdvisoryList,
                                              (route) => route.isFirst);
                                          // Get.to(() => const PendingAdvisoryList());
                                          // print(Get.currentRoute);
                                        },
                                      ),
                                    ),
                                  if (_controller.role == "14" ||
                                      _controller.role == "15")
                                    Padding(
                                      padding: const EdgeInsets.only(left: 20),
                                      child: ListTile(
                                        leading: Image.asset(
                                          "assets/icons/advice.png",
                                          color: MLColors.newBlueColor,
                                          scale: 9,
                                        ),
                                        title: Text("AddAdvisory".tr),
                                        onTap: () {
                                          // Get.back();
                                          Get.offNamedUntil(
                                              Routes.addAdvisoryByAggronomist,
                                              (route) => route.isFirst);
                                        },
                                      ),
                                    ),
                                  if (_controller.role == "14" ||
                                      _controller.role == "15")
                                    Padding(
                                      padding: const EdgeInsets.only(left: 20),
                                      child: ListTile(
                                        leading: Image.asset(
                                          "assets/icons/save.png",
                                          color: MLColors.newBlueColor,
                                          scale: 9,
                                        ),
                                        title: Text("savedAdvisory".tr),
                                        onTap: () {
                                          Get.to(
                                              () => const AdvisoryListPage());
                                          // Get.back();
                                          // Get.offNamedUntil(
                                          //     Routes.addAdvisoryByAggronomist,
                                          //     (route) => route.isFirst);
                                        },
                                      ),
                                    ),
                                ],
                              ),
                            if (['12'].contains(_controller.role))
                              ListTile(
                                leading: Image.asset(
                                  "assets/newIcons/compost.png",
                                  scale: 11,
                                  color: MLColors.newBlueColor,
                                ),
                                title: Label(
                                    label: "${'CPP'.tr} / ${'Compost'.tr}"),
                                onTap: () {
                                  Get.back();
                                  Get.offNamedUntil(
                                    Routes.cppFarmerList,
                                    (route) => route.isFirst,
                                  );
                                },
                              ),
                            if (_controller.companyId == "1811")
                              ListTile(
                                leading: Image.asset(
                                  "assets/icons/healthCard.png",
                                  color: MLColors.newBlueColor,
                                  scale: 9,
                                ),
                                title: Text("Horticulture Health Card".tr),
                                onTap: () {
                                  Get.back();
                                  Get.to(() => const HealthCardFarmerList());
                                },
                              ),
                            // ListTile(
                            //   leading: Image.asset(
                            //     "assets/newIcons/compost.png",
                            //     scale: 11,
                            //     color: MLColors.newBlueColor,
                            //   ),
                            //   title: Label(label: "${'CPP'.tr}/${'Compost'.tr}"),
                            //   onTap: () {
                            //     Get.back();
                            //     Get.offNamedUntil(
                            //       Routes.cppFarmerList,
                            //       (route) => route.isFirst,
                            //     );
                            //   },
                            // ),
                            // ================================ Manage Notififcation ==========================================

                            // ExpansionTile(
                            //   initiallyExpanded: (Get.currentRoute ==
                            //               Routes.sendNotification ||
                            //           Get.currentRoute == Routes.viewNotifications)
                            //       ? true
                            //       : false,
                            //   shape: Border.all(color: Colors.transparent),
                            //   leading: Image.asset(
                            //     "assets/images/manage-notifictions.png",
                            //     scale: 9.5,
                            //     color: MLColors.newBlueColor,
                            //   ),
                            //   title: Label(label: 'manageNotifications'.tr),
                            //   children:
                            //       ListTile.divideTiles(context: context, tiles: [

                            //! As per discussion with Hiren sir on 23 sep 2025  need to hide send notification from company user
                            // if (_controller.role == "12" || _controller.role == "16")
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

                            //   ]).toList(),
                            // ),
                            //? As Discussed with Hiren sir on 27th Feb 2025 It will visible role 2, 7, 12, 14, 15
                            if (_controller.role == "12" ||
                                _controller.role == "14" ||
                                _controller.role == "15")
                              ListTile(
                                leading: Image.asset(
                                  "assets/newIcons/viewnotifications.png",
                                  scale: 9.5,
                                  color: MLColors.newBlueColor,
                                ),
                                title: Label(label: "viewNotifications".tr),
                                onTap: () {
                                  Get.back();
                                  Get.offNamedUntil(
                                    Routes.listOfNotification,
                                    (route) => route.isFirst,
                                  );
                                },
                              ),

                            if (_controller.isCompanyWebsiteMapped.value ==
                                true)
                              ListTile(
                                leading: Image.asset(
                                  MLconst.websiteEnquiries,
                                  color: MLColors.newBlueColor,
                                  scale: 9.5,
                                ),
                                title: Label(label: "webSiteEnquiry".tr),
                                onTap: () {
                                  if (Get.currentRoute ==
                                      Routes.webSiteEnquiry) {
                                    Get.back();
                                  } else {
                                    Get.back();
                                    Get.toNamed(Routes.webSiteEnquiry);
                                  }
                                  // Get.to(() => WebSiteEnquiry());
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
                                              "Are you sure you want to Log-Out ?"
                                                  .tr,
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
                      //  Get.to(SavedAdvisory());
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
    );
  }
}
