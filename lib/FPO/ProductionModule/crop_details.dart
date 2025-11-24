import 'package:meerolink/FPO/Controller/fpoProductionController.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FpoCropDetails extends StatefulWidget {
  int id;
  FpoCropDetails({super.key, required this.id});

  @override
  State<FpoCropDetails> createState() => _FpoCropDetailsState();
}

class _FpoCropDetailsState extends State<FpoCropDetails> {
  static const textStyle1 =
      TextStyle(color: Colors.black, fontWeight: FontWeight.w600, fontSize: 14);

  static const textStyle2 = TextStyle(
    color: MLColors.black,
    fontSize: 14,
  );
  var controller = Get.find<FpoProductionControllerData>();

  @override
  void initState() {
    controller.getFpoProductionItemDetail(widget.id);
    super.initState();
  }

  @override
  void dispose() {
    controller.fpoProductionItemdetails = null;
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
                  margin: const EdgeInsets.all(10),
                  // decoration: BoxDecoration(
                  //     color: Colors.grey.shade100,
                  //     borderRadius:
                  //         const BorderRadius.all(Radius.circular(12))),
                  padding: const EdgeInsets.all(10),
                  child: controller.fpoProductionItemdetails == null
                      ? const NoDataFound()
                      : SingleChildScrollView(
                          child: Column(
                            children: [
                              customeTextRow(
                                  title: 'cropName'.tr,
                                  text: controller
                                      .fpoProductionItemdetails.cropName),
                              // Row(
                              //   children: [
                              //     Text(
                              //       '${'cropName'.tr}  ',
                              //       style: textStyle1,
                              //     ),
                              //     const Spacer(),
                              //     Text(
                              //       '${controller.fpoProductionItemdetails.cropName}',
                              //       style: textStyle2,
                              //     ),
                              //   ],
                              // ),
                              // const Divider(),
                              customeTextRow(
                                  title: 'cropVarietyName'.tr,
                                  text: controller.fpoProductionItemdetails
                                      .cropVarietyName),
                              // Row(
                              //   children: [
                              //     Text(
                              //       '${'cropVarietyName'.tr}  ',
                              //       style: textStyle1,
                              //     ),
                              //     const Spacer(),
                              //     Expanded(
                              //       child: Align(
                              //         alignment: Alignment.centerRight,
                              //         child: Text(
                              //             '${controller.fpoProductionItemdetails.cropVarietyName}',
                              //             style: textStyle2),
                              //       ),
                              //     ),
                              //   ],
                              // ),
                              // const Divider(),
                              customeTextRow(
                                  title: 'season'.tr,
                                  text: controller
                                      .fpoProductionItemdetails.seasons),
                              // Row(
                              //   children: [
                              //     Text('${'season'.tr}  ', style: textStyle1),
                              //     const Spacer(),
                              //     Text(
                              //         '${controller.fpoProductionItemdetails.seasons}',
                              //         style: textStyle2),
                              //   ],
                              // ),
                              //const Divider(),
                              customeTextRow(
                                  title: 'productionYear'.tr,
                                  text: controller
                                      .fpoProductionItemdetails.productionYear),
                              // Row(
                              //   children: [
                              //     Text(
                              //       '${'productionYear'.tr}  ',
                              //       style: textStyle1,
                              //     ),
                              //     const Spacer(),
                              //     Text(
                              //         '${controller.fpoProductionItemdetails.productionYear}',
                              //         style: textStyle2),
                              //   ],
                              // ),
                              // const Divider(),

                              customeTextRow(
                                  title: 'quantity'.tr,
                                  text: "@value kg".trParams({
                                    "value":
                                        "${controller.fpoProductionItemdetails.quantity}"
                                  })),
                              // Row(
                              //   children: [
                              //     Text(
                              //       '${'quantity'.tr}  ',
                              //       style: textStyle1,
                              //     ),
                              //     const Spacer(),
                              //     Text(
                              //         '${controller.fpoProductionItemdetails.quantity} kg',
                              //         style: textStyle2),
                              //   ],
                              // ),
                              // const Divider(),
                              controller.fpoProductionItemdetails.rate != '0.00'
                                  ? customeTextRow(
                                      title: "${'cropRate'.tr} (Rs)",
                                      text:
                                          '${controller.fpoProductionItemdetails.rate}')
                                  // Row(
                                  //     children: [
                                  //       Text('${'cropRate'.tr}  ', style: textStyle1),
                                  //       const Spacer(),
                                  //       Text(
                                  //         '${controller.fpoProductionItemdetails.rate} Rs',
                                  //         style: textStyle2,
                                  //       ),
                                  //     ],
                                  //   )
                                  : const SizedBox(),
                            ],
                          ),
                        ),
                );
        }));
  }
}
