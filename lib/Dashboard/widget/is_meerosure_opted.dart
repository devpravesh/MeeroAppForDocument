import 'package:meerolink/Farmer/feedback/view/index.dart';
import 'package:meerolink/Farmer/packaging/view/index.dart';
import 'package:meerolink/NFT/widget/certificate.dart';
import 'package:meerolink/utils/utils.dart';
import 'package:flutter/Material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Stickering/controller/controller.dart';
import '../../Stickering/feedbacklist.dart';
import '../../Stickering/heatmap.dart';
import '../../utils/Drawers/MLDrawer.dart';
import '../../utils/Widget/dashboardButton.dart';
import '../../utils/Widget/qrreaderview.dart';
import '../../utils/colors.dart';
import '../../utils/routes.dart';
import '../controller/dashboardcontroller.dart';

class MeeroSureOpted extends StatelessWidget {
  const MeeroSureOpted({
    super.key,
    required DashboardController controller,
  }) : _controller = controller;

  final DashboardController _controller;
  static bool _openAction = false;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Obx(() => _controller.nftisloading.value
                ? const LinearProgressIndicator(
                    color: knewTextColor,
                  )
                : const SizedBox()),
            Text(
              "${'Welcome'.tr} ${_controller.salutaion ?? ""} ${_controller.firstname ?? ""} ${_controller.lastname ?? ""}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(
              height: 20,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                if (_controller.role != "12")
                  DashboardButton(
                      icon: Icons.list,
                      image: "assets/images/manage-meetag.png",
                      title: "Stickering".tr,
                      onclick: () {
                        if (_controller.role == "7") {
                          Get.to(() => FarmerPackaging());
                        } else {
                          _controller.dataEntryAt == "CategoryLevel"
                              ? Get.toNamed(Routes.packagingIndex)
                              : Get.toNamed(Routes.stickeringPage);
                        }
                      }),
                DashboardButton(
                    image: "assets/images/decode-meetag.png",
                    icon: Icons.qr_code_2_outlined,
                    title: "Decode QR".tr,
                    onclick: () async {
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                            "Need Camera Permission for scanning the QR"
                                                .tr),
                                        OutlinedButton(
                                            onPressed: () async {
                                              var status = await Permission
                                                  .camera
                                                  .request();
                                              if (status ==
                                                  PermissionStatus
                                                      .permanentlyDenied) {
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
                                        backgroundColor:
                                            MLColors.newAppBarColor,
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
              ],
            ),
            const SizedBox(
              height: 20,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                DashboardButton(
                    image: 'assets/images/heatmap.png',
                    icon: Icons.scatter_plot_outlined,
                    title: "Heat Map".tr,
                    onclick: () {
                      Get.to(() => const HeatMap());
                    }),
                DashboardButton(
                    image: 'assets/images/rate.png',
                    icon: Icons.speaker_notes_outlined,
                    title: "Feedback".tr,
                    onclick: () {
                      _controller.role == "7"
                          ? Get.to(() => const FarmerFeedbacklistPage())
                          : Get.to(() => const FeedbacklistPage());
                    }),
              ],
            ),
            const SizedBox(
              height: 40,
            ),
            Obx(() => _controller.nftisloading.value
                ? const SizedBox()
                : (_controller.nftresp.isNotEmpty)
                    ? NFTCertificate(
                        imageUrl: _controller.nftresp[0].image,
                      )
                    : const SizedBox()),
          ],
        ),
      ),
    );
  }
}
