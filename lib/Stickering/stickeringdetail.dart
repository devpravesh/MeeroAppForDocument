import 'package:meerolink/Stickering/controller/controller.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/colors.dart';

class StickerdetailPage extends StatelessWidget {
  StickerdetailPage({super.key});
  final StickeringController controller = Get.find<StickeringController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
          backgroundColor: MLColors.newAppBarColor,
          iconTheme: const IconThemeData(color: Colors.white),
          elevation: 0,
          centerTitle: true,
          title: Text("View Stickering".tr,
              style: const TextStyle(color: Colors.white))),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            padding: const EdgeInsets.all(5),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                customeTextRow(
                  title: 'Create Date :'.tr,
                  text: controller.stickeringDetailResponse[0].createDateLang ??
                      'NA'.tr,
                ),
                customeTextRow(
                  title: 'Stickering ID :'.tr,
                  text: "PKG${controller.stickeringDetailResponse[0].id}",
                ),
                customeTextRow(
                  title: 'Farmer :'.tr,
                  text:
                      '${controller.stickeringDetailResponse[0].farmerFirstName} ${controller.stickeringDetailResponse[0].farmerLastName}',
                ),
                customeTextRow(
                  title: 'Field :'.tr,
                  text:
                      controller.stickeringDetailResponse[0].farmBlockExtension,
                ),
                customeTextRow(
                  title: 'Crop :'.tr,
                  text: controller.stickeringDetailResponse[0].cropName,
                ),
                customeTextRow(
                  title: 'Crop Variety:'.tr,
                  text: controller.stickeringDetailResponse[0].cropVarietyName,
                ),
                customeTextRow(
                  title: 'Packhouse:'.tr,
                  text: controller.stickeringDetailResponse[0].packhouseName,
                ),
                customeTextRow(
                  title: 'From SR No.'.tr,
                  text: controller.strTobase64fordetail(
                      controller.stickeringDetailResponse[0].encFromSrNo),
                ),
                customeTextRow(
                  title: 'To SR No.'.tr,
                  text: controller
                      .strTobase64fordetail(
                          controller.stickeringDetailResponse[0].encToSrNo)
                      .toString(),
                ),
                customeTextRow(
                  title: 'Packing Date:'.tr,
                  text: controller
                          .stickeringDetailResponse[0].packagingDateLang ??
                      'NA'.tr,
                ),
                customeTextRow(
                  title: 'Ripening Date'.tr,
                  text:
                      controller.stickeringDetailResponse[0].ripeningDateLang ??
                          'NA'.tr,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
