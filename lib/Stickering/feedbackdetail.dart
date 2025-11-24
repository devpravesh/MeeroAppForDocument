import 'package:meerolink/Stickering/controller/controller.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/colors.dart';

class FeedBackDetail extends StatelessWidget {
  FeedBackDetail({super.key});
  final StickeringController _controller = Get.find<StickeringController>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
            centerTitle: true,
            backgroundColor: MLColors.newAppBarColor,
            iconTheme: const IconThemeData(color: Colors.white),
            elevation: 0,
            title: Text("Detail Feedback".tr,
                style: const TextStyle(color: Colors.white))),
        body: Obx(
          () => _controller.feedbackDetailResp.isEmpty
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
                            text: _controller.feedbackDetailResp[0]
                                    .feedbackDateTimeLang ??
                                '',
                          ),
                          customeTextRow(
                            title: 'Stickering No :'.tr,
                            text: _controller
                                    .feedbackDetailResp[0].decStickerNo ??
                                "".tr,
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
                                flex: 3,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    for (var item = 0;
                                        item <
                                            _controller
                                                .feedbackDetailResp[0].rating!;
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
                            text: _controller
                                    .feedbackDetailResp[0].ratingDescription ??
                                "".tr,
                          ),
                          customeTextRow(
                            title: 'Remark :'.tr,
                            text: _controller.feedbackDetailResp[0].remarks ??
                                "".tr,
                          ),
                          customeTextRow(
                            title: 'Crop :'.tr,
                            text:
                                _controller.feedbackDetailResp[0].crop ?? "".tr,
                          ),
                          customeTextRow(
                            title: 'Crop Variety :'.tr,
                            text:
                                _controller.feedbackDetailResp[0].cropvariety ??
                                    "".tr,
                          ),
                          _controller.feedbackDetailResp[0].farmer != ""
                              ? customeTextRow(
                                  title: 'Farmer :'.tr,
                                  text: _controller
                                          .feedbackDetailResp[0].farmer ??
                                      "".tr,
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
