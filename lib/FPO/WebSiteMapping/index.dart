import 'package:meerolink/FPO/Controller/webSiteEnquiry.dart';
import 'package:meerolink/FPO/WebSiteMapping/details.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WebSiteEnquiry extends StatefulWidget {
  const WebSiteEnquiry({super.key});

  @override
  State<WebSiteEnquiry> createState() => _WebSiteEnquiryState();
}

class _WebSiteEnquiryState extends State<WebSiteEnquiry> {
  final _controller = Get.put(WebSiteEnquiryController());

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.isEnquiryListLoading.value = true;
      _controller.getEnquiryList();
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: customAppBar('enquiries'.tr),
        drawer: Drawer(
          child: MLDrawer(),
        ),
        body: Obx(() {
          return _controller.isEnquiryListLoading.value
              ? const LoadingBox()
              : _controller.isEnquiryListLoadingError.value
                  ? const NoDataFound()
                  : SizedBox(
                      height: Get.height,
                      width: Get.width,
                      child: ListView.builder(
                        itemCount: _controller.enquiryList.length,
                        itemBuilder: ((context, index) {
                          return GestureDetector(
                            onTap: () {
                              _controller.id =
                                  _controller.enquiryList[index].id;
                              Get.to(const EnquiryDetails());
                            },
                            child: Container(
                                padding: const EdgeInsets.all(8),
                                margin: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(12)),
                                    color: Colors.grey.shade100),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 10,
                                      child: Container(
                                        child: Column(
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Label(
                                                    label: 'Name'.tr,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                Label(label: ' : '),
                                                Expanded(
                                                  flex: 4,
                                                  child: Label(
                                                    label: _controller
                                                            .enquiryList[index]
                                                            .name ??
                                                        'NA',
                                                    fontSize: 14,
                                                    // fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                Expanded(
                                                  flex: 1,
                                                  child: Label(
                                                    label: 'email'.tr,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                Label(label: ' : '),
                                                Expanded(
                                                  flex: 4,
                                                  child: Label(
                                                    label: _controller
                                                            .enquiryList[index]
                                                            .emailId ??
                                                        'NA',
                                                    fontSize: 14,
                                                    // fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            // Row(
                                            //   children: [
                                            //     Expanded(
                                            //       flex: 1,
                                            //       child: Label(
                                            //         label: 'email'.tr,
                                            //         fontSize: 14,
                                            //         fontWeight: FontWeight.bold,
                                            //       ),
                                            //     ),
                                            //     Label(label: ' : '),
                                            //     Expanded(
                                            //       flex: 5,
                                            //       child: Label(
                                            //         label: _controller
                                            //                 .enquiryList[index]
                                            //                 .emailId ??
                                            //             'NA',
                                            //         fontSize: 14,
                                            //         // fontWeight: FontWeight.bold,
                                            //       ),
                                            //     ),
                                            //   ],
                                            // ),

                                            Row(
                                              children: [
                                                Expanded(
                                                  flex: 1,
                                                  child: Label(
                                                    label: 'Subject'.tr,
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                Label(label: ' : '),
                                                Expanded(
                                                  flex: 4,
                                                  child: Label(
                                                    label: _controller
                                                            .enquiryList[index]
                                                            .subject ??
                                                        'NA',
                                                    fontSize: 14,
                                                    // fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    _controller.enquiryList[index].readStatus ==
                                            0
                                        ? Expanded(
                                            child: Container(
                                              height: 12,
                                              width: 12,
                                              decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.green),
                                            ),
                                          )
                                        : Image.asset(
                                            'assets/images/messageRead.png',
                                            scale: 20,
                                            color: Colors.blue,
                                          )
                                  ],
                                )),
                          );
                        }),
                      ),
                    );
        }));
  }
}
