import 'package:meerolink/bmc/view/details.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Dashboard/controller/dashboardcontroller.dart';
import '../../FPO/widgets/label.dart';
import '../colors.dart';
import '../routes.dart';
import '../Widget/button.dart';

class BMCCustomerDrawer extends StatelessWidget {
  const BMCCustomerDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(0),
      shrinkWrap: true,
      children: ListTile.divideTiles(context: context, tiles: [
        ListTile(
          leading: const Icon(
            Icons.home_outlined,
            color: MLColors.newBlueColor,
          ),
          title: Text("Home".tr),
          onTap: () {
            if (Get.currentRoute == Routes.dashboard) {
              Get.back();
            } else {
              Get.back();
              Get.toNamed(Routes.dashboard);
            }
          },
        ),
        ExpansionTile(
            shape: Border.all(color: Colors.transparent),
            initiallyExpanded: (Get.currentRoute == Routes.nft ||
                    Get.currentRoute == Routes.fpoProduction)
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
                  padding: const EdgeInsets.only(left: 10),
                  child: ListTile(
                    leading: Image.asset(
                      "assets/newIcons/nft.png",
                      scale: 9.5,
                      color: MLColors.newBlueColor,
                    ),
                    title: Text("viewNFT".tr),
                    onTap: () {
                      if (Get.currentRoute == Routes.nft) {
                        Get.back();
                      } else {
                        Get.back();
                        Get.toNamed(Routes.nft);
                      }
                    },
                  ),
                ),
              ],
            ).toList()),
        ListTile(
          leading: Image.asset(
            "assets/images/minibar.png",
            color: MLColors.newBlueColor,
            scale: 9,
          ),
          title: Text("VIEW_BMC_DASHBOARD".tr),
          onTap: () {
            if (Get.currentRoute == "/BMCDetails") {
              Get.back();
            } else {
              Get.back();
              Get.to(() => const BMCDetails());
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
                content: Container(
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
                                    Get.find<DashboardController>().logout();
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
      ]).toList(),
    );
  }
}
