import 'package:meerolink/Stickering/controller/controller.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/colors.dart';

class PackagingDetailPage extends StatelessWidget {
  PackagingDetailPage({super.key});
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
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              customeTextRow(
                title: 'Create Date :'.tr,
                text: controller.stickeringCategoryDetailResponse.stickerings!
                        .createDateLang ??
                    "",
              ),
              customeTextRow(
                title: 'Stickering ID :'.tr,
                text:
                    "PKG${controller.stickeringCategoryDetailResponse.stickerings!.id}",
              ),
              customeTextRow(
                title: 'Packhouse'.tr,
                text:
                    '${controller.stickeringCategoryDetailResponse.stickerings!.packhouseName}',
              ),
              customeTextRow(
                title: 'Crop :'.tr,
                text: controller
                    .stickeringCategoryDetailResponse.stickerings!.cropName,
              ),
              customeTextRow(
                title: 'Crop Variety:'.tr,
                text: controller.stickeringCategoryDetailResponse.stickerings!
                    .cropVarietyName,
              ),
              customeTextRow(
                title: 'Batch/Slot No.'.tr,
                text: controller
                    .stickeringCategoryDetailResponse.stickerings!.batchLotNo,
              ),
              customeTextRow(
                title: 'BoxmeeTAG'.tr,
                text: controller.strTobase64fordetail(controller
                    .stickeringCategoryDetailResponse.stickerings!.encFromSrNo),
              ),
              // customeTextRow(
              //   title: 'To SR No.'.tr,
              //   text: controller
              //       .strTobase64fordetail(controller
              //           .stickeringCategoryDetailResponse
              //           .stickerings!
              //           .encToSrNo)
              //       .toString(),
              // ),
              customeTextRow(
                title: 'Packing Date:'.tr,
                text: controller.stickeringCategoryDetailResponse.stickerings!
                    .packagingDateLang,
              ),
              customeTextRow(
                title: 'SubOption'.tr,
                text:
                    "${controller.stickeringCategoryDetailResponse.stickerings!.subOption}"
                        .tr,
              ),
              if (controller.stickeringCategoryDetailResponse.stickerings!
                      .subOption ==
                  "Sequence")
                customeTextRow(
                  title: 'StartSubmeeTag'.tr,
                  text: controller.stickeringCategoryDetailResponse.stickerings!
                      .subFromSrNo,
                ),
              if (controller.stickeringCategoryDetailResponse.stickerings!
                      .subOption ==
                  "Sequence")
                customeTextRow(
                  title: 'EndSubmeeTAG'.tr,
                  text: controller
                      .stickeringCategoryDetailResponse.stickerings!.subToSrNo,
                ),
              ...controller.stickeringCategoryDetailResponse.stickeringDetails
                  .map((e) => customeTextRow(
                        title: 'submeeTAGs'.tr,
                        text: e.decSrNo.toString(),
                      ))
            ],
          ),
        ),
      ),
    );
  }
}
