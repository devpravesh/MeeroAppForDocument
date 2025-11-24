import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/feedback/controller/feedBackController.dart';
import 'package:meerolink/Farmer/feedback/view/feedBackDetails.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class FarmerFeedbacklistPage extends StatefulWidget {
  const FarmerFeedbacklistPage({super.key});

  @override
  State<FarmerFeedbacklistPage> createState() => _FarmerFeedbacklistPageState();
}

class _FarmerFeedbacklistPageState extends State<FarmerFeedbacklistPage> {
  // Rx<DateTime>? fromdate;
  TextEditingController fromdate = TextEditingController();

  TextEditingController todate = TextEditingController();

  final FarmerFeedBackController _controller =
      Get.put(FarmerFeedBackController());
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.isloadingfeedback.value = true;
      _controller.getFeedback();
    });
    //_controller.getFeedback();
    super.initState();
  }

  @override
  void dispose() {
    _controller.farmerFeedbackListResponse = null;
    super.dispose();
  }

  final formGlobalKey = GlobalKey<FormState>();
  var selectedfromdate;
  var selectedtodate;

  @override
  Widget build(BuildContext context) {
    // _controller.getFeedback();

    fromdate.text = "";
    todate.text = "";
    return Scaffold(
        backgroundColor: Colors.white,
        // resizeToAvoidBottomInset: false,
        appBar: customAppBar(
          "Feedback List".tr,
          action: [
            Obx(() {
              return _controller.showFilterForFeedBackList.value == false
                  ? Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: GestureDetector(
                          onTap: () {
                            _controller.showFilterForFeedBackList.value = true;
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
                            _controller.showFilterForFeedBackList.value = false;
                          },
                          child: const Icon(
                            Icons.filter_alt_off,
                            color: Colors.white,
                          )),
                    );
            })
          ],
        ),
        drawer: Drawer(
          child: MLDrawer(),
        ),
        body: Obx(
          () => _controller.isloadingfeedback.value
              ? const LoadingBox()
              : Form(
                  key: formGlobalKey,
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: <Widget>[
                        Obx(() {
                          return _controller.showFilterForFeedBackList.value
                              ? Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 20),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: Get.width * 0.47,
                                            // height: 50,
                                            child: TextFormField(
                                              validator: (value) {
                                                if (value!.isEmpty) {
                                                  return "Please select date"
                                                      .tr;
                                                }
                                                return null;
                                              },
                                              controller: fromdate,
                                              readOnly: true,
                                              onTap: () async {
                                                DateTime? pickedDate =
                                                    await showDatePicker(
                                                        context: context,
                                                        initialDate:
                                                            DateTime.now(),
                                                        firstDate:
                                                            DateTime(2022),
                                                        //DateTime.now() - not to allow to choose before today.
                                                        lastDate: DateTime(
                                                            DateTime.now()
                                                                    .year +
                                                                1));

                                                if (pickedDate != null) {
                                                  //pickedDate output format => 2021-03-10 00:00:00.000
                                                  String formattedDate =
                                                      DateFormat('dd-MMM-yyyy')
                                                          .format(pickedDate);
                                                  String selectedformattedDate =
                                                      DateFormat('yyyy-MM-dd')
                                                          .format(pickedDate);
                                                  selectedfromdate =
                                                      selectedformattedDate;

                                                  //formatted date output using intl package =>  2021-03-16
                                                  fromdate.text = formattedDate;
                                                }
                                              },
                                              decoration: InputDecoration(
                                                contentPadding:
                                                    const EdgeInsets.only(
                                                        left: 8.0,
                                                        bottom: 8.0,
                                                        top: 8.0),
                                                // hintText: "Please Select Date",
                                                focusedBorder:
                                                    const OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                            width: 0.8,
                                                            color:
                                                                MSColors.msg)),
                                                border:
                                                    const OutlineInputBorder(),
                                                // alignLabelWithHint: true,
                                                floatingLabelBehavior:
                                                    FloatingLabelBehavior
                                                        .always,
                                                focusColor: MSColors.msg,
                                                labelStyle: const TextStyle(),
                                                labelText: "From Date".tr,
                                                suffixIcon: const Icon(
                                                  Icons.calendar_month,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          SizedBox(
                                            // height: 50,
                                            width: Get.width * 0.47,
                                            child: TextFormField(
                                              // expands: true,

                                              validator: (value) {
                                                if (value!.isEmpty) {
                                                  return "Please select date"
                                                      .tr;
                                                }
                                                return null;
                                              },
                                              controller: todate,
                                              readOnly: true,
                                              onTap: () async {
                                                DateTime? pickedDate =
                                                    await showDatePicker(
                                                        context: context,
                                                        initialDate:
                                                            DateTime.now(),
                                                        firstDate:
                                                            DateTime(2022),
                                                        //DateTime.now() - not to allow to choose before today.
                                                        lastDate: DateTime(
                                                            DateTime.now()
                                                                    .year +
                                                                1));

                                                if (pickedDate != null) {
                                                  //pickedDate output format => 2021-03-10 00:00:00.000
                                                  String formattedDate =
                                                      DateFormat('dd-MMM-yyyy')
                                                          .format(pickedDate);
                                                  String selectedformattedDate =
                                                      DateFormat('yyyy-MM-dd')
                                                          .format(pickedDate);
                                                  selectedtodate =
                                                      selectedformattedDate;
                                                  // print(formattedDate);
                                                  //formatted date output using intl package =>  2021-03-16
                                                  todate.text = formattedDate;
                                                }
                                              },
                                              decoration: InputDecoration(
                                                contentPadding:
                                                    const EdgeInsets.only(
                                                        left: 8.0,
                                                        bottom: 8.0,
                                                        top: 8.0),
                                                focusedBorder:
                                                    const OutlineInputBorder(
                                                        borderSide: BorderSide(
                                                            width: 0.8,
                                                            color:
                                                                MSColors.msg)),
                                                border:
                                                    const OutlineInputBorder(),
                                                floatingLabelBehavior:
                                                    FloatingLabelBehavior
                                                        .always,
                                                labelText: "To Date".tr,
                                                suffixIcon: const Icon(
                                                  Icons.calendar_month,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(right: 10),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    MLColors.newAppBarColor,
                                                shape:
                                                    const RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.all(
                                                                Radius.circular(
                                                                    10)))),
                                            onPressed: () {
                                              if (fromdate.text.isEmpty &&
                                                  todate.text.isEmpty) {
                                                // If both are empty, no need to call the API
                                                debugPrint(
                                                    'Form is already empty. No need to call the API.');
                                              } else {
                                                // Form is not empty, proceed with resetting and API call
                                                formGlobalKey.currentState!
                                                    .reset();
                                                selectedfromdate = '';
                                                selectedtodate = '';
                                                todate.clear();
                                                fromdate.clear();
                                                _controller.getFeedback(
                                                    fromdate: selectedfromdate,
                                                    todate: selectedtodate);
                                              }
                                            },
                                            child: Row(
                                              children: [
                                                // Text("reset".tr)
                                                Label(
                                                    label: "reset".tr,
                                                    color: Colors.white,
                                                    fontSize: 13
                                                    // style: TextStyle(
                                                    //     color: Colors.white,
                                                    //     fontSize: 13.0),
                                                    ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 10,
                                          ),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    MLColors.newAppBarColor,
                                                shape:
                                                    const RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.all(
                                                                Radius.circular(
                                                                    10)))),
                                            onPressed: () {
                                              if (formGlobalKey.currentState!
                                                  .validate()) {
                                                formGlobalKey.currentState!
                                                    .save();
                                                _controller.getFeedback(
                                                    fromdate: selectedfromdate,
                                                    todate: selectedtodate);
                                              }
                                            },
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.search,
                                                  color: Colors.white,
                                                ),
                                                const SizedBox(
                                                  width: 10,
                                                ),
                                                Text(
                                                  "Search".tr,
                                                  style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 13.0),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                )
                              : const SizedBox();
                        }),
                        // Divider(),
                        _controller.farmerFeedbackListResponse == null ||
                                _controller.feedBackListResponse.isEmpty
                            ? Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // SizedBox(
                                    //   height: 100,
                                    // ),
                                    NoDataFound(
                                      errormsg: "No Records Found...".tr,
                                    )
                                    // SizedBox(
                                    //   child: Center(
                                    //     child: Text(
                                    //       "No Records Found...".tr,
                                    //       style: const TextStyle(
                                    //           color: Colors.black),
                                    //     ),
                                    //   ),
                                    // ),
                                  ],
                                ),
                              )
                            : Expanded(
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount:
                                      _controller.feedBackListResponse.length,
                                  itemBuilder: (context, index) {
                                    return GestureDetector(
                                      child: Padding(
                                        padding: const EdgeInsets.all(5),
                                        child: ListTile(
                                            onTap: () async {
                                              _controller
                                                  .isloadingfeedbackDetail
                                                  .value = true;
                                              _controller.getFeedbackDetail(
                                                  id: _controller
                                                      .feedBackListResponse[
                                                          index]
                                                      .id);
                                              Get.to(FarmerFeedBackDetail());
                                              // await _controller
                                              //     .getFeedbackDetail(_controller
                                              //         .feedbackListResp[0]
                                              //         .feedbacks![index]
                                              //         .id);
                                              // Get.to(() => FeedBackDetail());
                                              // Get.toNamed(
                                              //     Routes.feedbackdetail);
                                            },
                                            title: Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 10),
                                              child: Text(
                                                _controller
                                                        .feedBackListResponse[
                                                            index]
                                                        .remarks ??
                                                    "",
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.normal),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            tileColor: Colors.grey[200],
                                            subtitle: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    for (var item = 0;
                                                        item <
                                                            _controller
                                                                .feedBackListResponse[
                                                                    index]
                                                                .rating!;
                                                        item++)
                                                      const Icon(
                                                        Icons.star,
                                                        color: Colors.amber,
                                                        size: 15,
                                                      ),
                                                  ],
                                                ),
                                                Text(_controller
                                                    .feedBackListResponse[index]
                                                    .crop!),
                                                Text(_controller
                                                        .feedBackListResponse[
                                                            index]
                                                        .feedbackDateLang ??
                                                    "NA"),
                                              ],
                                            )),
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ]),
                ),
        ));
  }
}
