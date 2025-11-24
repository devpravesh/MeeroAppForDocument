import 'package:meerolink/Farmer/Controller/farmer_production_controller.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FarmerCropDetails extends StatefulWidget {
  int id;
  FarmerCropDetails({super.key, required this.id});

  @override
  State<FarmerCropDetails> createState() => _FarmerCropDetailsState();
}

class _FarmerCropDetailsState extends State<FarmerCropDetails> {
  static const textStyle1 =
      TextStyle(color: Colors.black, fontWeight: FontWeight.w600, fontSize: 14);

  static const textStyle2 = TextStyle(
    color: MLColors.black,
    fontSize: 14,
  );
  var controller = Get.find<FarmerProductionController>();

  @override
  void initState() {
    controller.getFarmerProductionItemDetail(widget.id);
    super.initState();
  }

  @override
  void dispose() {
    controller.farmerProductionItemdetails = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          backgroundColor: MLColors.newAppBarColor,
          title: Text(
            'cropDetails'.tr,
            style: const TextStyle(color: Colors.white),
          ),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Obx(() {
          return controller.isCropDataLoading.value
              ? const Center(
                  child: CircularProgressIndicator(
                    color: MLColors.newAppBarColor,
                  ),
                )
              : Container(
                  // margin: const EdgeInsets.all(10),
                  // decoration: BoxDecoration(
                  //     color: Colors.grey.shade100,
                  //     borderRadius:
                  //         const BorderRadius.all(Radius.circular(12))),
                  padding: const EdgeInsets.all(10),

                  // height: Get.height * 0.4,
                  // width: Get.width,
                  child: controller.farmerProductionItemdetails == null
                      ? const NoDataFound()
                      : SingleChildScrollView(
                          child: Column(
                            children: [
                              customeTextRow(
                                  title: 'cropName'.tr,
                                  text: controller.farmerProductionItemdetails
                                          .cropName ??
                                      'NA'),
                              customeTextRow(
                                  title: 'cropVarietyName'.tr,
                                  text: controller.farmerProductionItemdetails
                                          .cropVarietyName ??
                                      'NA'),
                              customeTextRow(
                                  title: 'season'.tr,
                                  text: controller.farmerProductionItemdetails
                                          .seasons ??
                                      'NA'),
                              customeTextRow(
                                  title: 'productionYear'.tr,
                                  text: controller.farmerProductionItemdetails
                                          .productionYear
                                          .toString()),
                              customeTextRow(
                                  title: 'quantity'.tr,
                                  text:
                                      '${controller.farmerProductionItemdetails.quantity} kg'),
                              controller.farmerProductionItemdetails.rate !=
                                      '0.00'
                                  ? customeTextRow(
                                      title: 'cropRate'.tr,
                                      text:
                                          '${controller.farmerProductionItemdetails.rate} Rs')
                                  : const SizedBox(),
                              // Row(
                              //   crossAxisAlignment: CrossAxisAlignment.start,
                              //   children: [
                              //     Text(
                              //       '${'cropName'.tr} : ',
                              //       style: textStyle1,
                              //     ),
                              //     const Spacer(),
                              //     Text(
                              //       '${controller.farmerProductionItemdetails.cropName}',
                              //       style: textStyle2,
                              //       textAlign: TextAlign.end,
                              //     ),
                              //   ],
                              // ),
                              // const Divider(),
                              // Row(
                              //   crossAxisAlignment: CrossAxisAlignment.start,
                              //   children: [
                              //     Text(
                              //       '${'cropVarietyName'.tr} : ',
                              //       style: textStyle1,
                              //     ),
                              //     // const Spacer(),
                              //     Flexible(
                              //       child: Text(
                              //           '${controller.farmerProductionItemdetails.cropVarietyName}',
                              //           textAlign: TextAlign.end,
                              //           style: textStyle2),
                              //     ),
                              //   ],
                              // ),
                              // const Divider(),
                              // Row(
                              //   children: [
                              //     Text('${'season'.tr} : ', style: textStyle1),
                              //     const Spacer(),
                              //     Text(
                              //         '${controller.farmerProductionItemdetails.seasons}',
                              //         textAlign: TextAlign.end,
                              //         style: textStyle2),
                              //   ],
                              // ),
                              // const Divider(),
                              // Row(
                              //   children: [
                              //     Text(
                              //       '${'productionYear'.tr} : ',
                              //       style: textStyle1,
                              //     ),
                              //     const Spacer(),
                              //     Text(
                              //         '${controller.farmerProductionItemdetails.productionYear}',
                              //         textAlign: TextAlign.end,
                              //         style: textStyle2),
                              //   ],
                              // ),
                              // const Divider(),
                              // Row(
                              //   children: [
                              //     Text(
                              //       '${'quantity'.tr} : ',
                              //       style: textStyle1,
                              //     ),
                              //     const Spacer(),
                              //     Text(
                              //         '${controller.farmerProductionItemdetails.quantity} kg',
                              //         textAlign: TextAlign.end,
                              //         style: textStyle2),
                              //   ],
                              // ),
                              // const Divider(),
                              // controller.farmerProductionItemdetails.rate != '0.00'
                              //     ? Row(
                              //         children: [
                              //           Text('${'cropRate'.tr} : ',
                              //               style: textStyle1),
                              //           const Spacer(),
                              //           Text(
                              //             '${controller.farmerProductionItemdetails.rate} Rs',
                              //             textAlign: TextAlign.end,
                              //             style: textStyle2,
                              //           ),
                              //         ],
                              //       )
                              //     : const SizedBox(),
                            ],
                          ),
                        ),
                );
        }));
  }
}
