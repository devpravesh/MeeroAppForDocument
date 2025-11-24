import 'package:meerolink/Farmer/feedback/controller/feedBackController.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FarmerFeedBackDetail extends StatefulWidget {
  FarmerFeedBackDetail({super.key});

  @override
  State<FarmerFeedBackDetail> createState() => _FarmerFeedBackDetailState();
}

class _FarmerFeedBackDetailState extends State<FarmerFeedBackDetail> {
  final FarmerFeedBackController _controller =
      Get.find<FarmerFeedBackController>();
  @override
  void dispose() {
    _controller.feedbackdetailModel = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: customAppBar(
          "Detail Feedback".tr,
        ),
        body: Obx(
          () => _controller.isloadingfeedbackDetail.value
              ? LoadingBox()
              : _controller.feedbackdetailModel == null
                  ? NoDataFound(
                      errormsg: "Data Not Found".tr,
                    )
                  : SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              customeTextRow(
                                title: 'FEEDBACKDATEANDTIME'.tr,
                                text: _controller.feedbackdetailModel!
                                        .feedbackDateTimeLang ??
                                    'NA',
                              ),
                              customeTextRow(
                                title: 'Stickering No :'.tr,
                                text: _controller
                                        .feedbackdetailModel!.decStickerNo ??
                                    "NA".tr,
                              ),
                              Row(
                                // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      'Rating :'.tr,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  // const Spacer(),
                                  Expanded(
                                    flex: 2,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        for (var item = 0;
                                            item <
                                                _controller.feedbackdetailModel!
                                                    .rating!;
                                            item++)
                                          const Icon(
                                            Icons.star,
                                            color: Colors.amber,
                                            size: 15,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(
                                thickness: 0.1,
                              ),
                              customeTextRow(
                                title: 'Rating Discription :'.tr,
                                text: _controller.feedbackdetailModel!
                                        .ratingDescription ??
                                    "NA".tr,
                              ),
                              customeTextRow(
                                title: 'Remark :'.tr,
                                text:
                                    _controller.feedbackdetailModel!.remarks ??
                                        "NA".tr,
                              ),
                              customeTextRow(
                                title: 'Crop :'.tr,
                                text: _controller.feedbackdetailModel!.crop ??
                                    "NA".tr,
                              ),
                              customeTextRow(
                                title: 'Crop Variety :'.tr,
                                text: _controller
                                        .feedbackdetailModel!.cropvariety ??
                                    "NA".tr,
                              ),
                              _controller.feedbackdetailModel!.farmer != ""
                                  ? customeTextRow(
                                      title: 'Farmer :'.tr,
                                      text: _controller
                                              .feedbackdetailModel!.farmer ??
                                          "NA".tr,
                                    )
                                  : const SizedBox()
                            ],
                          ),
                        ),
                      ),
                    ),
        ));
  }
}
