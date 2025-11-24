import 'package:meerolink/Stickering/packaging_detail.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../FPO/widgets/label.dart';
import '../utils/Widget/loading.dart';
import '../utils/colors.dart';
import '../utils/noDataFound.dart';
import 'addpackaging.dart';
import 'controller/controller.dart';

class PackagingIndex extends StatefulWidget {
  const PackagingIndex({super.key});

  @override
  State<PackagingIndex> createState() => _PackagingIndexState();
}

class _PackagingIndexState extends State<PackagingIndex> {
  TextEditingController fromdate = TextEditingController();

  TextEditingController todate = TextEditingController();

  final StickeringController _controller = Get.find<StickeringController>();
  ScrollController? hideButtonController;
  final RxBool _isVisible = true.obs;
  @override
  void initState() {
    // _controller.getstickeringsCategory(null, null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setInitialDate();
    });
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

  void setInitialDate() {
    DateTime initialDate = DateTime.now();
    String formattedDate = DateFormat('dd-MMM-yyyy').format(initialDate);
    String selectedformattedDate = DateFormat('yyyy-MM-dd').format(initialDate);
    selectedfromdate = selectedformattedDate;
    selectedtodate = selectedformattedDate;
    fromdate.text = formattedDate;
    todate.text = formattedDate;
    _controller.getstickeringsCategory(selectedfromdate, selectedtodate);
  }

  final formGlobalKey = GlobalKey<FormState>();
  var selectedfromdate;
  var selectedtodate;

  @override
  Widget build(BuildContext context) {
    // fromdate.text = "";
    // todate.text = "";
    return Scaffold(
        backgroundColor: Colors.white,
        // resizeToAvoidBottomInset: false,
        floatingActionButton: Obx(
          () => Visibility(
            visible: _isVisible.value,
            child: FloatingActionButton(
              onPressed: () async {
                await _controller.getfarmerCropAndPackhouseDetail();
                Get.to(() => const AddPackaging())!.then((value) {
                  _controller.getstickeringsCategory(null, null);
                });
              },
              backgroundColor: MLColors.newAppBarColor,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            ),
          ),
        ),
        appBar: AppBar(
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: MLColors.blue,
          title: Label(
            label: "Stickering".tr,
            color: Colors.white,
            fontSize: 20,
          ),
          actions: [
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

        //  AppBar(
        //     backgroundColor: MLColors.newAppBarColor,
        //     iconTheme: const IconThemeData(color: Colors.white),
        //     elevation: 0,
        //     title:
        //         Text("Stickering".tr, style: TextStyle(color: Colors.white))),
        drawer: Drawer(child: MLDrawer()),
        body: Obx(
          () => _controller.isstickeringLoading.value
              ? const LoadingBox()
              : Form(
                  key: formGlobalKey,
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: <Widget>[
                        _controller.showFilter.value == true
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
                                            cursorHeight: 70,
                                            validator: (value) {
                                              if (value!.isEmpty) {
                                                return "Please select date".tr;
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
                                                      firstDate: DateTime(2022),
                                                      //DateTime.now() - not to allow to choose before today.
                                                      lastDate: DateTime.now());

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
                                                          color: MSColors.msg)),
                                              border:
                                                  const OutlineInputBorder(),
                                              // alignLabelWithHint: true,
                                              floatingLabelBehavior:
                                                  FloatingLabelBehavior.always,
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
                                            validator: (value) {
                                              if (value!.isEmpty) {
                                                return "Please select date".tr;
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
                                                      firstDate: DateTime(2022),
                                                      //DateTime.now() - not to allow to choose before today.

                                                      lastDate: DateTime.now()
                                                      //  DateTime(
                                                      //     DateTime.now().year +
                                                      //         0)
                                                      );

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
                                                          color: MSColors.msg)),
                                              border:
                                                  const OutlineInputBorder(),
                                              floatingLabelBehavior:
                                                  FloatingLabelBehavior.always,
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
                                                                Radius.circular(
                                                                    10)))),
                                            onPressed: () {
                                              if (formGlobalKey.currentState!
                                                  .validate()) {
                                                selectedfromdate = '';
                                                selectedtodate = '';
                                                todate.clear();
                                                fromdate.clear();
                                                _controller
                                                    .getstickeringsCategory(
                                                        selectedfromdate,
                                                        selectedtodate);
                                              }
                                            },
                                            child: Label(
                                              label: 'reset'.tr,
                                              color: Colors.white,
                                            )
                                            //  Row(
                                            //   children: [
                                            //     Icon(
                                            //       Icons.search,
                                            //       color: Colors.white,
                                            //     ),
                                            //     SizedBox(
                                            //       width: 10,
                                            //     ),
                                            //     Text(
                                            //       "Search".tr,
                                            //       style: TextStyle(
                                            //           color: Colors.white,
                                            //           fontSize: 13.0),
                                            //     ),
                                            //   ],
                                            // ),
                                            ),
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
                                                  .getstickeringsCategory(
                                                      selectedfromdate,
                                                      selectedtodate);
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
                                              Label(
                                                label: "Search".tr,
                                                color: Colors.white,
                                              )
                                              // Text(
                                              //   "Search".tr,
                                              //   style: const TextStyle(
                                              //       color: Colors.white,
                                              //       fontSize: 13.0),
                                              // ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            : const SizedBox(),
                        _controller.stickeringCategoryListResponse.isEmpty ||
                                _controller.stickeringCategoryListResponse[0]
                                    .stickerings!.isEmpty
                            ? Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                        child: NoDataFound(
                                      errormsg: "No Records Found...".tr,
                                    )),
                                  ],
                                ),
                              )
                            : Expanded(
                                child: Container(
                                  height: Get.height * 0.4,
                                  margin: const EdgeInsets.all(10),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      left: BorderSide(color: Colors.grey),
                                      right: BorderSide(color: Colors.grey),
                                      bottom: BorderSide(color: Colors.grey),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        color: Colors.green,
                                        padding: const EdgeInsets.all(5),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Label(
                                                label: 'Create Date'.tr,
                                                // "Create Date".tr,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                            Expanded(
                                              child: Label(
                                                label: "Crop Variety".tr,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                            Expanded(
                                              child: Label(
                                                label: "Package Date".tr,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: ListView.separated(
                                          controller: hideButtonController,
                                          separatorBuilder: (context, index) =>
                                              const Divider(),
                                          shrinkWrap: true,
                                          itemCount: _controller
                                              .stickeringCategoryListResponse[0]
                                              .stickerings!
                                              .length,
                                          itemBuilder: (context, index) {
                                            return GestureDetector(
                                              onTap: () async {
                                                await _controller
                                                    .getCategoryStickeringDetail(
                                                        _controller
                                                            .stickeringCategoryListResponse[
                                                                0]
                                                            .stickerings![index]
                                                            .id);
                                                Get.to(() =>
                                                    PackagingDetailPage());
                                              },
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 5.0),
                                                child: Row(children: [
                                                  Expanded(
                                                    child: Text(
                                                      _controller
                                                          .stickeringCategoryListResponse[
                                                              0]
                                                          .stickerings![index]
                                                          .createDateLang
                                                          .toString(),
                                                      textAlign:
                                                          TextAlign.center,
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      _controller
                                                          .stickeringCategoryListResponse[
                                                              0]
                                                          .stickerings![index]
                                                          .cropVariety
                                                          .toString(),
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: const TextStyle(
                                                        color: knewTextColor,
                                                      ),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      _controller
                                                          .stickeringCategoryListResponse[
                                                              0]
                                                          .stickerings![index]
                                                          .packagingDateLang
                                                          .toString(),
                                                      textAlign:
                                                          TextAlign.center,
                                                    ),
                                                  )
                                                ]),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ]),
                ),
        ));
  }
}
