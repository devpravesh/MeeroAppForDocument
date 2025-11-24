import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/packaging/view/add_packaging.dart';
import 'package:meerolink/Farmer/packaging/view/big_sticker_mapping.dart';
import 'package:meerolink/Farmer/packaging/view/packaging_details.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controller.dart';

class FarmerPackaging extends StatefulWidget {
  const FarmerPackaging({super.key});

  @override
  State<FarmerPackaging> createState() => FarmerPackagingState();
}

class FarmerPackagingState extends State<FarmerPackaging> {
  final RxBool _isVisible = true.obs;
  final _controller = Get.put(FarmerPackagingController());
  ScrollController? hideButtonController;
  final formGlobalKey = GlobalKey<FormState>();
  TextEditingController fromdate = TextEditingController();

  TextEditingController todate = TextEditingController();
  var selectedfromdate;
  var selectedtodate;
  @override
  void initState() {
    hideButtonController = ScrollController();
    hideButtonController!.addListener(() {
      if (hideButtonController!.position.userScrollDirection ==
          ScrollDirection.reverse) {
        if (_isVisible.isTrue) {
          _isVisible(false);
        }
      } else {
        if (hideButtonController!.position.userScrollDirection ==
            ScrollDirection.forward) {
          if (_isVisible.isFalse) {
            _isVisible(true);
          }
        }
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // controller.getFarmerPackagingList();
    return Scaffold(
      appBar: customAppBar('Stickering'.tr, action: [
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
      ]),
      drawer: Drawer(child: MLDrawer()),
      floatingActionButton: Obx(
        () => Visibility(
          visible: _isVisible.value,
          child: FloatingActionButton(
            onPressed: () {
              Get.to(() => const AddFarmerPackaging())?.whenComplete(() {
                _controller.onInit();
              });
            },
            backgroundColor: MLColors.newAppBarColor,
            foregroundColor: Colors.white,
            child: const Icon(Icons.add),
          ),
        ),
      ),
      body: SafeArea(
          child: Obx(
        () => _controller.isFarmerPackagingLoading.value
            ? const LoadingBox()
            : _controller.farmerPackagingList.isEmpty
                ? Center(
                    child: Text("Data Not Found!!!".tr),
                  )
                : Container(
                    padding: const EdgeInsets.all(10),
                    height: Get.height,
                    width: Get.width,
                    child: Column(
                      children: [
                        _controller.showFilter.value == true
                            ? Form(
                                key: formGlobalKey,
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 20),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: Get.width * 0.46,
                                            // height: 50,
                                            child: TextFormField(
                                              cursorHeight: 70,
                                              controller: fromdate,
                                              readOnly: true,
                                              validator: (value) {
                                                if (value!.isEmpty) {
                                                  return "Please select date"
                                                      .tr;
                                                }
                                                return null;
                                              },
                                              onTap: () async {
                                                DateTime? pickedDate =
                                                    await showDatePicker(
                                                        context: context,
                                                        initialDate:
                                                            DateTime.now(),
                                                        firstDate:
                                                            DateTime(2022),
                                                        //DateTime.now() - not to allow to choose before today.
                                                        lastDate:
                                                            DateTime.now());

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
                                              controller: todate,
                                              readOnly: true,
                                              validator: (value) {
                                                if (value!.isEmpty) {
                                                  return "Please select date"
                                                      .tr;
                                                }
                                                return null;
                                              },
                                              onTap: () async {
                                                DateTime? pickedDate =
                                                    await showDatePicker(
                                                        context: context,
                                                        initialDate:
                                                            DateTime.now(),
                                                        firstDate:
                                                            DateTime(2022),
                                                        //DateTime.now() - not to allow to choose before today.
                                                        lastDate:
                                                            DateTime.now());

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
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(right: 10),
                                          child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      MLColors.newAppBarColor,
                                                  shape:
                                                      const RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.all(
                                                                  Radius
                                                                      .circular(
                                                                          10)))),
                                              onPressed: () {
                                                // if (formGlobalKey.currentState!
                                                //     .validate()) {
                                                if (todate.text.isNotEmpty) {
                                                  selectedfromdate = '';
                                                  selectedtodate = '';
                                                  todate.clear();
                                                  fromdate.clear();
                                                  // if(selectedfromdate||selectedtodate){

                                                  _controller
                                                      .getFarmerPackagingList(
                                                          fromDate:
                                                              selectedfromdate,
                                                          toDate:
                                                              selectedtodate);
                                                }
                                                // }
                                                // }
                                              },
                                              child: Text(
                                                'reset'.tr,
                                                style: const TextStyle(
                                                    color: Colors.white),
                                                // color: Colors.white,
                                              )),
                                        ),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(right: 10),
                                          child: ElevatedButton(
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
                                                _controller
                                                    .getFarmerPackagingList(
                                                        fromDate:
                                                            selectedfromdate,
                                                        toDate: selectedtodate);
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
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              )
                            : const SizedBox(),
                        const SizedBox(
                          height: 10,
                        ),
                        Container(
                          color: Colors.green,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                Expanded(
                                    flex: 2,
                                    child: Label(
                                      textAlign: TextAlign.center,
                                      label: 'Date'.tr,
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    )),
                                Expanded(
                                    flex: 2,
                                    child: Label(
                                      textAlign: TextAlign.center,
                                      label: 'CompanyName'.tr,
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    )),
                                Expanded(
                                    flex: 2,
                                    child: Label(
                                      textAlign: TextAlign.center,
                                      label: 'Add'.tr,
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    )),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              border: Border(
                                left: BorderSide(color: Colors.grey),
                                right: BorderSide(color: Colors.grey),
                                bottom: BorderSide(color: Colors.grey),
                              ),
                            ),
                            child: ListView.separated(
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                        top: 8, bottom: 8),
                                    child: Row(
                                      children: [
                                        Expanded(
                                            flex: 2,
                                            child: GestureDetector(
                                              onTap: () {
                                                Get.to(() =>
                                                    FarmerPackagingDetails(
                                                      pkgId: _controller
                                                          .farmerPackagingList[
                                                              index]
                                                          .id,
                                                    ));
                                              },
                                              child: Label(
                                                label: _controller
                                                        .farmerPackagingList[
                                                            index]
                                                        .packagingDateLang ??
                                                    "",
                                                fontSize: 14,
                                                textAlign: TextAlign.center,
                                                color: MLColors.blue,
                                              ),
                                            )),
                                        Expanded(
                                            flex: 2,
                                            child: Label(
                                              label: _controller
                                                      .farmerPackagingList[
                                                          index]
                                                      .companyName ??
                                                  "",
                                              fontSize: 14,
                                              textAlign: TextAlign.center,
                                            )),
                                        Expanded(
                                            flex: 2,
                                            child: GestureDetector(
                                              onTap: () {
                                                Get.to(() => BigStickerMapping(
                                                      pkgId: _controller
                                                          .farmerPackagingList[
                                                              index]
                                                          .id,
                                                    ));
                                              },
                                              child: Label(
                                                label: 'BigSticker'.tr,
                                                color: MLColors.blue,
                                                fontSize: 14,
                                                textAlign: TextAlign.center,
                                              ),
                                            ))
                                      ],
                                    ),
                                  );
                                },
                                separatorBuilder: ((context, index) =>
                                    const Divider()),
                                itemCount:
                                    _controller.farmerPackagingList.length),
                          ),
                        )
                      ],
                    ),
                  ),
      )),
    );
  }
}

class Records {
  String id;
  String packagingName;
  String packagingDate;
  Records(this.id, this.packagingName, this.packagingDate);
}
