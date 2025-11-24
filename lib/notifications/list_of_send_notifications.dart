import 'package:flutter/cupertino.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/notifications/notification_detail.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:meerolink/utils/routes.dart';

import 'controller/notification_controller.dart';

class ViewNotificationsScreen extends StatefulWidget {
  const ViewNotificationsScreen({super.key});

  @override
  State<ViewNotificationsScreen> createState() =>
      _ViewNotificationsScreenState();
}

class _ViewNotificationsScreenState extends State<ViewNotificationsScreen> {
  final _controller = Get.put(NotificationController());

  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.isNotificationLoading.value = true;
      _controller.getNotificationList();
      _scrollController.addListener(_scrollListener);
    });
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _controller.lastPage.value = false;
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
            _scrollController.position.maxScrollExtent &&
        !_controller.isMoreNotificationLoading.value) {
      _loadMoreNotifications();
    }
  }

  void _loadMoreNotifications() async {
    if (_controller.lastPage.value == true) {
      return;
    }
    await _controller.getMoreFPONotificationList(page: _currentPage + 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(
        "Notifications".tr,
        action: [
          Obx(() {
            return _controller.showFilter.value == false
                ? Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GestureDetector(
                        onTap: () {
                          _controller.showFilter.value = true;
                        },
                        child: const Icon(
                          Icons.filter_alt,
                          color: Colors.white,
                        )),
                  )
                : Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GestureDetector(
                        onTap: () {
                          _controller.showFilter.value = false;
                        },
                        child: const Icon(
                          Icons.filter_alt_off,
                          color: Colors.white,
                        )),
                  );
          })
        ],
      ),
      bottomNavigationBar: Obx(() => _controller.isMoreNotificationLoading.value
          ? Container(
              color: kbodyBGColor,
              height: 50,
              child: const Center(child: CustomCircularProgressIndicator()))
          : const SizedBox()),
      floatingActionButton: FloatingActionButton(
        backgroundColor: MLColors.blue,
        onPressed: () {
          Get.toNamed(Routes.sendNotification)!.then((value) {
            _controller.getNotificationList();
          });
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      body: Obx(() {
        return _controller.isNotificationLoading.value
            ? const Center(child: CustomCircularProgressIndicator())
            : Column(
                children: [
                  const SizedBox(
                    height: 10,
                  ),
                  _controller.showFilter.value == false
                      ? const SizedBox()
                      : Container(
                          color: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                        child: TextFormField(
                                      controller: _controller.fromDate,
                                      readOnly: true,
                                      onTap: () async {
                                        DateTime? pickedDate =
                                            await showDatePicker(
                                                context: context,
                                                initialDate: DateTime.now(),
                                                firstDate: DateTime(1970),
                                                lastDate: DateTime.now());

                                        if (pickedDate != null) {
                                          String formattedDate =
                                              DateFormat('dd-MMM-yyyy')
                                                  .format(pickedDate);

                                          _controller.fromDate.text =
                                              formattedDate;
                                        }
                                      },
                                      decoration: InputDecoration(
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          contentPadding:
                                              const EdgeInsets.all(10),
                                          border: blueOutlineinputborder(),
                                          focusedBorder:
                                              blueOutlineinputborder(),
                                          enabledBorder:
                                              blueOutlineinputborder(),
                                          errorBorder: blueOutlineinputborder(),
                                          disabledBorder:
                                              blueOutlineinputborder(),
                                          focusedErrorBorder:
                                              blueOutlineinputborder(),
                                          labelText: 'From Date'.tr,
                                          suffixIcon:
                                              const Icon(Icons.calendar_month)),
                                    )),
                                    const SizedBox(
                                      width: 10,
                                    ),
                                    Flexible(
                                        child: TextFormField(
                                      controller: _controller.toDate,
                                      readOnly: true,
                                      onTap: () async {
                                        DateTime? pickedDate =
                                            await showDatePicker(
                                                context: context,
                                                initialDate: DateTime.now(),
                                                firstDate: DateTime(1970),
                                                lastDate: DateTime.now());

                                        if (pickedDate != null) {
                                          String formattedDate =
                                              DateFormat('dd-MMM-yyyy')
                                                  .format(pickedDate);

                                          _controller.toDate.text =
                                              formattedDate;
                                        }
                                      },
                                      decoration: InputDecoration(
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          contentPadding:
                                              const EdgeInsets.all(10),
                                          border: blueOutlineinputborder(),
                                          focusedBorder:
                                              blueOutlineinputborder(),
                                          enabledBorder:
                                              blueOutlineinputborder(),
                                          labelText: 'To Date'.tr,
                                          suffixIcon:
                                              const Icon(Icons.calendar_month)),
                                    )),
                                  ],
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: SizedBox(
                                      width: Get.width * 0.8,
                                      child: Row(
                                        children: [
                                          Expanded(
                                              child: MLButton(
                                            onTap: () {
                                              _controller.fromDate.clear();
                                              _controller.toDate.clear();
                                              _controller.isNotificationLoading
                                                  .value = true;
                                              _controller.getNotificationList();
                                              //_todateController.clear();
                                              // setState(() {});
                                            },
                                            text: "Clear filter".tr,
                                          )),
                                          const SizedBox(
                                            width: 10,
                                          ),
                                          Expanded(
                                              child: MLButton(
                                            onTap: () {
                                              // setState(() {});
                                              //Get.back();
                                              _controller.isNotificationLoading
                                                  .value = true;
                                              _controller.getNotificationList();
                                            },
                                            text: "Submit".tr,
                                          ))
                                        ],
                                      )),
                                )
                              ],
                            ),
                          ),
                        ),
                  _controller.notificationList.isEmpty
                      ? SizedBox(
                          height: Get.width,
                          child: Center(
                            child: NoDataFound(
                              errormsg: "Data Not Found!!!".tr,
                            ),
                          ),
                        )
                      : Expanded(
                          child: ListView.builder(
                              controller: _scrollController,
                              shrinkWrap: true,
                              itemCount: _controller.notificationList.length,
                              itemBuilder: ((context, index) {
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: ListTile(
                                    onTap: () {
                                      Get.to(() => NotificationDetailPage(
                                              notificationId: _controller
                                                  .notificationList[index]
                                                  .notificationId))!
                                          .then((value) {
                                        _controller.getNotificationList();
                                      });
                                    },
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8)),
                                    tileColor: Colors.grey.shade100,
                                    title: Text(
                                      _controller.notificationList[index]
                                              .subject ??
                                          '',
                                    ),
                                    subtitle: Text(_controller
                                        .notificationList[index]
                                        .notificationDateLang),
                                    trailing: const Icon(
                                      CupertinoIcons.chevron_right,
                                      color: Colors.black,
                                    ),
                                  ),
                                );
                                // GestureDetector(
                                //   onTap: () {
                                //     Get.to(() => NotificationDetailPage(
                                // notificationId: _controller
                                //     .notificationList[index]
                                //     .notificationId
                                //         //snap.notification![index].notificationId!,
                                //         ));
                                //   },
                                //   child: Container(
                                //     margin: const EdgeInsets.all(10),
                                //     padding: const EdgeInsets.all(15),
                                //     decoration: BoxDecoration(
                                //         color: Colors.grey.shade100,
                                //         borderRadius: const BorderRadius.all(
                                //             Radius.circular(12))),
                                //     child: Column(
                                //       crossAxisAlignment:
                                //           CrossAxisAlignment.start,
                                //       children: [
                                //         Label(
                                // label: _controller
                                //     .notificationList[index]
                                //     .subject,
                                //           fontSize: 16,
                                //         ),
                                //         const SizedBox(
                                //           height: 10,
                                //         ),
                                //         Label(
                                //             fontSize: 14,
                                // label: _controller
                                //     .notificationList[index]
                                //     .notificationDateLang)
                                //       ],
                                //     ),
                                //   ),
                                // );
                              })),
                        ),
                ],
              );
      }),
    );
  }
}
