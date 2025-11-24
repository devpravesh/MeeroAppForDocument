import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../utils/Widget/loading.dart';
import '../utils/noDataFound.dart';
import 'controller/notification_controller.dart';
import 'notification_detail.dart';

class ListOfNotification extends StatefulWidget {
  const ListOfNotification({super.key});

  @override
  State<ListOfNotification> createState() => _ListOfNotificationState();
}

class _ListOfNotificationState extends State<ListOfNotification> {
  final NotificationController _controller = Get.find<NotificationController>();

  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  // bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _controller.getMyNotificationList();
    _scrollController.addListener(_scrollListener);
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
    await _controller.getMoreNotification(page: _currentPage + 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: customAppBar("Notifications".tr, action: [
          Obx(() => _controller.showFilter.value == false
              ? Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GestureDetector(
                      onTap: () {
                        _controller.showFilter.value = true;
                      },
                      child: const Icon(
                        Icons.filter_alt,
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
                      )),
                ))
        ]),
        drawer: Drawer(
          child: MLDrawer(),
        ),
        bottomNavigationBar: Obx(() => _controller
                .isMoreNotificationLoading.value
            ? Container(
                color: kbodyBGColor,
                height: 50,
                child: const Center(child: CustomCircularProgressIndicator()))
            : const SizedBox()),
        body: Obx(() {
          return _controller.isNotificationLoading.value
              ? const Center(child: CustomCircularProgressIndicator())
              : Column(
                  children: [
                    _controller.showFilter.value == false
                        ? const SizedBox()
                        : Container(
                            color: kbodyBGColor,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: DropdownButtonFormField<String>(
                                          value: _controller.selectedCategory
                                                  .value.isEmpty
                                              ? null
                                              : _controller
                                                  .selectedCategory.value,
                                          items: _controller
                                              .listOfNotificationCategories[0]
                                              .map<DropdownMenuItem<String>>(
                                                  (category) {
                                            return DropdownMenuItem<String>(
                                              value: category['id'].toString(),
                                              child: Text(category[
                                                  'notificationTitle']),
                                            );
                                          }).toList(),
                                          onChanged: (value) {
                                            _controller.selectedCategory.value =
                                                value ?? '';
                                            _controller.getMyNotificationList();
                                          },
                                          decoration: InputDecoration(
                                            contentPadding:
                                                const EdgeInsets.all(10),
                                            border: blueOutlineinputborder(),
                                            focusedBorder:
                                                blueOutlineinputborder(),
                                            enabledBorder:
                                                blueOutlineinputborder(),
                                            labelText: 'category'.tr,
                                            floatingLabelBehavior:
                                                FloatingLabelBehavior.always,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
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
                                            contentPadding:
                                                const EdgeInsets.all(10),
                                            border: blueOutlineinputborder(),
                                            focusedBorder:
                                                blueOutlineinputborder(),
                                            enabledBorder:
                                                blueOutlineinputborder(),
                                            labelText: 'From Date'.tr,
                                            floatingLabelBehavior:
                                                FloatingLabelBehavior.always,
                                            suffixIcon: const Icon(
                                                Icons.calendar_month)),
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
                                            contentPadding:
                                                const EdgeInsets.all(10),
                                            border: blueOutlineinputborder(),
                                            focusedBorder:
                                                blueOutlineinputborder(),
                                            enabledBorder:
                                                blueOutlineinputborder(),
                                            labelText: 'To Date'.tr,
                                            floatingLabelBehavior:
                                                FloatingLabelBehavior.always,
                                            suffixIcon: const Icon(
                                                Icons.calendar_month)),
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
                                                _controller
                                                    .isNotificationLoading
                                                    .value = true;
                                                _controller.selectedCategory
                                                    .value = '';
                                                _controller
                                                    .getMyNotificationList();
                                              },
                                              text: "Clear filter".tr,
                                            )),
                                            const SizedBox(
                                              width: 10,
                                            ),
                                            Expanded(
                                                child: MLButton(
                                              onTap: () {
                                                _controller
                                                    .isNotificationLoading
                                                    .value = true;

                                                _controller
                                                    .getMyNotificationList();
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
                    _controller.listOfNotification.isEmpty
                        ? Expanded(
                            child: NoDataFound(
                            errormsg: 'Data Not Found!!!'.tr,
                          ))
                        : Expanded(
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 3, horizontal: 16),
                                  child: Row(
                                    children: [
                                      ChoiceChip(
                                        selectedColor: kPrimaryAccent,
                                        label: Text('All'.tr),
                                        selected: _controller
                                                .selectedReadStatus.value ==
                                            '',
                                        onSelected: (selected) {
                                          _controller.selectedReadStatus.value =
                                              '';
                                          _controller.getMyNotificationList();
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      ChoiceChip(
                                        selectedColor: kPrimaryAccent,
                                        label: Text('read'.tr),
                                        selected: _controller
                                                .selectedReadStatus.value ==
                                            '1',
                                        onSelected: (selected) {
                                          _controller.selectedReadStatus.value =
                                              '1';
                                          _controller.getMyNotificationList();
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      ChoiceChip(
                                        selectedColor: kPrimaryAccent,
                                        label: Text('unread'.tr),
                                        selected: _controller
                                                .selectedReadStatus.value ==
                                            '0',
                                        onSelected: (selected) {
                                          _controller.selectedReadStatus.value =
                                              '0';
                                          _controller.getMyNotificationList();
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: ListView.builder(
                                    controller: _scrollController,
                                    shrinkWrap: true,
                                    itemCount:
                                        _controller.listOfNotification.length,
                                    itemBuilder: (context, index) {
                                      bool isRead =
                                          _controller.listOfNotification[index]
                                                  ['isRead'] ==
                                              1;

                                      return Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: ListTile(
                                          onTap: () {
                                            Get.to(() => NotificationDetailPage(
                                                    notificationId: _controller
                                                            .listOfNotification[
                                                        index]['notificationId']))!
                                                .then((value) {
                                              _controller
                                                  .getMyNotificationList();
                                            });
                                          },
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8)),
                                          tileColor: Colors.grey.shade100,
                                          title: Text(
                                              _controller.listOfNotification[
                                                      index]['subject'] ??
                                                  '',
                                              style: TextStyle(
                                                  fontWeight: isRead
                                                      ? FontWeight.normal
                                                      : FontWeight.bold)),
                                          subtitle: Padding(
                                            padding:
                                                const EdgeInsets.only(top: 8.0),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(_controller
                                                            .listOfNotification[
                                                        index]['CategoryTitle'] ??
                                                    ""),
                                                Text(_controller
                                                            .listOfNotification[
                                                        index]
                                                    ['notificationDateLang']),
                                              ],
                                            ),
                                          ),
                                          trailing: Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: _controller.listOfNotification[
                                                              index]
                                                          ['criticalityId'] ==
                                                      3
                                                  ? MLColors.redColor
                                                  : _controller.listOfNotification[
                                                                  index][
                                                              'criticalityId'] ==
                                                          2
                                                      ? kWarninngColor
                                                      : kPrimaryColor,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ],
                );
        }));
  }
}
