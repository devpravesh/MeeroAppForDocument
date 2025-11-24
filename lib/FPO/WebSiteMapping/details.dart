import 'package:meerolink/FPO/Controller/webSiteEnquiry.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class EnquiryDetails extends StatefulWidget {
  const EnquiryDetails({super.key});

  @override
  State<EnquiryDetails> createState() => _EnquiryDetailsState();
}

class _EnquiryDetailsState extends State<EnquiryDetails> {
  final _controller = Get.find<WebSiteEnquiryController>();
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.isEnquiryDetailsLoading.value = true;

      _controller.getEnquiryDetails();
      _controller.isEnquiryListLoading.value = true;
      _controller.getEnquiryList();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: customAppBar('enquiryDetails'.tr),
        body: Obx(() {
          return _controller.isEnquiryDetailsLoading.value
              ? const LoadingBox()
              : _controller.isEnquiryDetailsLoadingError.value
                  ? const NoDataFound()
                  : Container(
                      height: Get.height,
                      width: Get.width,
                      padding: const EdgeInsets.all(15),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            customeTextRow(
                                title: 'Name'.tr,
                                text: _controller
                                        .enquiryDetailsResponse.details!.name ??
                                    'NA'),
                            customeTextRow(
                                title: 'email'.tr,
                                text: _controller.enquiryDetailsResponse
                                        .details!.emailId ??
                                    'NA'),
                            customeTextRow(
                                title: 'phoneNumber'.tr,
                                text: _controller.enquiryDetailsResponse
                                        .details!.mobile ??
                                    'NA'),
                            customeTextRow(
                                title: 'Date'.tr,
                                text: _controller.enquiryDetailsResponse
                                            .details!.createDate !=
                                        null
                                    ? DateFormat("dd-MMM-yyyy").format(
                                        DateTime.parse(_controller
                                                .enquiryDetailsResponse
                                                .details!
                                                .createDate ??
                                            '01-01-2024'))
                                    : 'NA'

                                //  _controller.enquiryDetailsResponse
                                //         .details!.createDate ??
                                //     'NA'

                                ),
                            customeTextRow(
                                title: 'Subject'.tr,
                                text: _controller.enquiryDetailsResponse
                                        .details!.subject ??
                                    'NA'),
                            Row(
                              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    'message'.tr,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                                Label(label: ': '),
                                // SizedBox(
                                //   width: 5,
                                // ),
                                Expanded(
                                  flex: 3,
                                  //   width: Get.width * .47,
                                  child: Text(
                                    _controller.enquiryDetailsResponse.details!
                                            .message ??
                                        'NA',
                                    //  maxLines: 5,
                                    textAlign: TextAlign.start,
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
        }));
  }
}
