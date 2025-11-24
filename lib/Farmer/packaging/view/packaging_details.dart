import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/packaging/controller.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FarmerPackagingDetails extends StatefulWidget {
  final pkgId;
  const FarmerPackagingDetails({required this.pkgId, super.key});

  @override
  State<FarmerPackagingDetails> createState() => _FarmerPackagingDetailsState();
}

class _FarmerPackagingDetailsState extends State<FarmerPackagingDetails> {
  final _controller = Get.find<FarmerPackagingController>();
  @override
  void initState() {
    _controller.getPackagingDetail(widget.pkgId);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: customAppBar('View Stickering'.tr),
        body: Obx(
          () => _controller.ispkgdetailLoading.value
              ? const LoadingBox()
              : Container(
                  padding: const EdgeInsets.all(20),
                  height: Get.height,
                  width: Get.width,
                  child: SingleChildScrollView(
                    child: Column(children: [
                      customeTextRow(
                          title: 'FPO'.tr,
                          text:
                              _controller.stickeringDetailResponse[0].fpoName ??
                                  ""),
                      const SizedBox(
                        height: 10,
                      ),
                      customeTextRow(
                          title: 'FarmBlock'.tr,
                          text: _controller
                              .stickeringDetailResponse[0].farmBlockExtension),
                      const SizedBox(
                        height: 10,
                      ),
                      customeTextRow(
                          title: 'Crop'.tr,
                          text:
                              _controller.stickeringDetailResponse[0].cropName),
                      const SizedBox(
                        height: 10,
                      ),
                      customeTextRow(
                          title: 'Crop Variety'.tr,
                          text: _controller
                              .stickeringDetailResponse[0].cropVarietyName),
                      const SizedBox(
                        height: 10,
                      ),
                      customeTextRow(
                          title: 'Packhouse'.tr,
                          text: _controller
                              .stickeringDetailResponse[0].packhouseName),
                      const SizedBox(
                        height: 10,
                      ),
                      customeTextRow(
                          title: 'Package Date'.tr,
                          text: _controller
                              .stickeringDetailResponse[0].packagingDateLang),
                      const SizedBox(
                        height: 10,
                      ),
                      customeTextRow(
                          title: 'ExpiryDate'.tr,
                          text: _controller
                              .stickeringDetailResponse[0].expiryDateLang),
                      const SizedBox(
                        height: 10,
                      ),
                      customeTextRow(
                          title: 'ExpectedRipeningDate'.tr,
                          text: _controller
                              .stickeringDetailResponse[0].ripeningDateLang),
                      const SizedBox(
                        height: 10,
                      ),
                      customeTextRow(
                          title: 'Batch/Slot No.'.tr,
                          text: _controller
                              .stickeringDetailResponse[0].batchLotNo),
                      const SizedBox(
                        height: 10,
                      ),
                      customeTextRow(
                          title: 'From SR No.'.tr,
                          text:
                              _controller.stickeringDetailResponse[0].fromSrNo),
                      const SizedBox(
                        height: 10,
                      ),
                      customeTextRow(
                          title: 'To SR No.'.tr,
                          text: _controller.stickeringDetailResponse[0].toSrNo),
                      const SizedBox(
                        height: 10,
                      ),
                    ]),
                  ),
                ),
        ));
  }
}
