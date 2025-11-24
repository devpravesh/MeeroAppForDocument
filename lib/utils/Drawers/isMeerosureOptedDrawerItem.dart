import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/feedback/view/index.dart';
import 'package:meerolink/Farmer/packaging/view/index.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Stickering/controller/controller.dart';
import '../../Stickering/preview.dart';
import 'MLDrawer.dart';
import '../colors.dart';
import '../routes.dart';
import '../Widget/qrreaderview.dart';

class IsMeerosureOptedDrawerItems extends StatelessWidget {
  IsMeerosureOptedDrawerItems({super.key});
  final _controller = Get.find<DashboardController>();
  static bool _openAction = false;

  @override
  Widget build(BuildContext context) {
    if (_controller.role != "7") {
      return ExpansionTile(
          initiallyExpanded: (Get.currentRoute == Routes.stickeringPage ||
                  Get.currentRoute == Routes.packagingIndex ||
                  Get.currentRoute == Routes.heatmap ||
                  Get.currentRoute == Routes.feedBackList)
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
              padding: const EdgeInsets.only(left: 5),
              child: ListTile(
                leading: Image.asset(
                  "assets/images/manage-meetag.png",
                  // height: 25,
                  scale: 8.5,
                  color: MLColors.newBlueColor,
                  filterQuality: FilterQuality.high,
                ),
                title: Text("manageMeeTags".tr),
                onTap: () {
                  if (_controller.refreshResp[0].isMeeroSureOpted! &&
                      _controller.refreshResp[0].isMoistureSensorOpted!) {
                    Get.put(StickeringController());

                    if (Get.currentRoute == Routes.stickeringPage ||
                        Get.currentRoute == Routes.packagingIndex) {
                      Get.back();
                    } else {
                      Get.back();
                      _controller.dataEntryAt == "CategoryLevel"
                          ? Get.toNamed(Routes.packagingIndex)
                          : Get.toNamed(Routes.stickeringPage);
                    }
                  } else {
                    if (Get.currentRoute == Routes.dashboard) {
                      Get.back();
                    } else {
                      Get.back();
                      Get.toNamed(Routes.dashboard);
                    }
                  }
                },
              ),
            ),
            decodeQR(context),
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
                  if (Get.currentRoute == Routes.heatmap) {
                    Get.back();
                  } else {
                    Get.back();
                    Get.toNamed(Routes.heatmap);
                  }
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: ListTile(
                leading: Image.asset(
                  "assets/images/preview.png",
                  scale: 9,
                  color: MLColors.newBlueColor,
                  filterQuality: FilterQuality.high,
                ),
                title: Text("Preview".tr),
                onTap: () {
                  if (Get.currentRoute == "/FPOmeeTagReview") {
                    Get.back();
                  } else {
                    Get.back();
                    Get.to(() => FPOmeeTagReview());
                    // Get.toNamed(Routes.farmermeeTagPreview);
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
              .toList());
    } else {
      return ExpansionTile(
          initiallyExpanded: (Get.currentRoute == Routes.heatmap ||
                  Get.currentRoute == Routes.feedBackList ||
                  Get.currentRoute == Routes.farmermeeTagPreview ||
                  Get.currentRoute == "/FarmerFeedbacklistPage" ||
                  Get.currentRoute == "/FarmerPackaging")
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
              padding: const EdgeInsets.only(left: 5),
              child: ListTile(
                leading: Image.asset(
                  "assets/images/manage-meetag.png",
                  // height: 25,
                  scale: 8.5,
                  color: MLColors.newBlueColor,
                  filterQuality: FilterQuality.high,
                ),
                title: Text("manageMeeTags".tr),
                onTap: () {
                  Get.back();
                  Get.to(() => FarmerPackaging());
                },
              ),
            ),
            decodeQR(context),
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
                  if (Get.currentRoute == Routes.heatmap) {
                    Get.back();
                  } else {
                    Get.back();
                    Get.toNamed(Routes.heatmap);
                  }
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: ListTile(
                leading: Image.asset(
                  "assets/images/preview.png",
                  scale: 9,
                  color: MLColors.newBlueColor,
                  filterQuality: FilterQuality.high,
                ),
                title: Text("Preview".tr),
                onTap: () {
                  if (Get.currentRoute == Routes.farmermeeTagPreview) {
                    Get.back();
                  } else {
                    Get.back();
                    Get.toNamed(Routes.farmermeeTagPreview);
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
                  if (Get.currentRoute == "/FarmerFeedbacklistPage") {
                    Get.back();
                  } else {
                    Get.back();
                    Get.to(() => const FarmerFeedbacklistPage());
                  }
                },
              ),
            ),
          ], context: context)
              .toList());
    }
  }

  Widget decodeQR(context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: ListTile(
          leading: Image.asset(
            "assets/images/decode-meetag.png",
            // height: 25,
            scale: 9,
            color: MLColors.newBlueColor,
            filterQuality: FilterQuality.high,
          ),
          title: Text("Decode QR".tr),
          onTap: () async {
            // Get.back();
            Future<bool> permission() async {
              if (_openAction) return false;

              _openAction = true;
              var status = await Permission.camera.status;
              // print(status);
              if (status.isDenied || status.isPermanentlyDenied) {
                status = await Permission.camera.request();
                // print(status);
              }

              if (status.isRestricted) {
                await Future.delayed(const Duration(seconds: 3));
                openAppSettings();
                _openAction = false;
                return false;
              }

              if (!status.isGranted) {
                _openAction = false;
                return false;
              }
              _openAction = false;
              return true;
            }

            final RxBool showScanView = false.obs;

            Future openScan(BuildContext context) async {
              if (false == await permission()) {
                return;
              }

              showScanView.value = true;
            }

            await openScan(context);
            Get.to(() {
              return Scaffold(
                  drawer: Drawer(
                    child: MLDrawer(),
                  ),
                  body: !showScanView.value
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Need Camera Permission for scanning the QR"
                                  .tr),
                              OutlinedButton(
                                  onPressed: () async {
                                    var status =
                                        await Permission.camera.request();
                                    if (status ==
                                        PermissionStatus.permanentlyDenied) {
                                      openAppSettings();
                                    }
                                  },
                                  child: Text("Grant Permission".tr))
                            ],
                          ),
                        )
                      : QrcodeReaderView(
                          onScan: (result) async {
                            var decvalue = Utils.strTobase64(result);
                            Navigator.of(context).pop();
                            Get.defaultDialog(
                              title: "QR Code".tr,
                              middleText: decvalue,
                              backgroundColor: MLColors.newAppBarColor,
                              //  MSColors.msg,
                              titleStyle: const TextStyle(
                                color: Colors.white,
                              ),
                              middleTextStyle: const TextStyle(
                                  color: Colors.white, fontSize: 28),
                            );
                          },
                        ));
            });
          }),
    );
  }
}
