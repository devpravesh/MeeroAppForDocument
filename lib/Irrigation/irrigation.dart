import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Irrigation/Controller/Irrigation_Controller.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:meerolink/utils/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../utils/Drawers/MLDrawer.dart';

class Irrigation extends StatefulWidget {
  const Irrigation({super.key});

  @override
  State<Irrigation> createState() => _IrrigationState();
}

class _IrrigationState extends State<Irrigation> {
  ScrollController? hideButtonController;
  final RxBool _isVisible = true.obs;
  TextEditingController fromdate = TextEditingController();

  TextEditingController todate = TextEditingController();
  final DashboardController _controller = Get.find<DashboardController>();
  final IrrigationController _irrigationcontroller =
      Get.find<IrrigationController>();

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

  final formGlobalKey = GlobalKey<FormState>();
  var selectedfromdate;
  var selectedtodate;
  var selectedfarm;
  @override
  Widget build(BuildContext context) {
    // fromdate.text = "";
    // todate.text = "";
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: MLColors.blue,
          title: Label(
            label: "Irrigation".tr,
            color: Colors.white,
            fontSize: 20,
          ),
          actions: [
            Obx(() {
              return _irrigationcontroller.showFilter.value == false
                  ? Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: GestureDetector(
                          onTap: () {
                            _irrigationcontroller.showFilter.value = true;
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
                            _irrigationcontroller.showFilter.value = false;
                          },
                          child: const Icon(
                            Icons.filter_alt_off,
                            color: Colors.white,
                          )),
                    );
            })
          ],
        ),

        //customAppBar("Irrigation".tr),
        floatingActionButton: Obx(
          () => Visibility(
            visible: _isVisible.value,
            child: FloatingActionButton(
              onPressed: () async {
                Get.toNamed(Routes.addirrigation)!.whenComplete(
                  () {
                    _irrigationcontroller.onInit();
                  },
                );
              },
              backgroundColor: MLColors.blue,
              foregroundColor: Colors.white,
              child: const Icon(
                Icons.add,
              ),
            ),
          ),
        ),
        drawer: Drawer(
          child: MLDrawer(),
        ),
        body: Obx(
          () => _irrigationcontroller.isLoading.value
              ? const LoadingBox()
              : Form(
                  // autovalidateMode: AutovalidateMode.onUserInteraction,
                  key: formGlobalKey,
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: <Widget>[
                        Obx(() {
                          return _irrigationcontroller.showFilter.value == false
                              ? const SizedBox()
                              : Column(
                                  children: [
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: DropdownButtonFormField(
                                        value: selectedfarm,
                                        decoration: InputDecoration(
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          label: Text(
                                            'Select Your Farm'.tr,
                                            //style: TextStyle(fontSize: 14),
                                          ),
                                          errorBorder: blueOutlineinputborder(),
                                          disabledBorder:
                                              blueOutlineinputborder(),
                                          enabledBorder:
                                              blueOutlineinputborder(),
                                          isDense: true,
                                          contentPadding:
                                              const EdgeInsets.all(12),
                                          border: blueOutlineinputborder(),
                                        ),
                                        isExpanded: true,
                                        // hint: Text(
                                        //   'Select Your Farm'.tr,
                                        //   style: TextStyle(fontSize: 14),
                                        // ),
                                        items: _controller.moisturesensors!
                                            .map((item) => DropdownMenuItem(
                                                  value: item,
                                                  child: Text(
                                                    item['farmBlockName']
                                                        .toString(),
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ))
                                            .toList(),
                                        validator: (value) {
                                          if (value == null) {
                                            return 'Please select Farm.'.tr;
                                          }
                                          return null;
                                        },
                                        onChanged: (value) {
                                          selectedfarm = value;
                                        },
                                        // buttonStyleData: const ButtonStyleData(
                                        //   height: 60,
                                        //   padding: EdgeInsets.only(
                                        //       left: 20, right: 10),
                                        // ),
                                        // iconStyleData: const IconStyleData(
                                        //   icon: Icon(
                                        //     Icons.arrow_drop_down,
                                        //     color: MLColors.black,
                                        //   ),
                                        //   iconSize: 30,
                                        // ),
                                        // dropdownStyleData: DropdownStyleData(
                                        //   decoration: BoxDecoration(
                                        //     borderRadius:
                                        //         BorderRadius.circular(15),
                                        //   ),
                                        // ),
                                      ),
                                    ),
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
                                                  return "Please Select".tr;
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
                                                            DateTime(2023),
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
                                                border:
                                                    blueOutlineinputborder(),
                                                enabledBorder:
                                                    blueOutlineinputborder(),
                                                focusedBorder:
                                                    blueOutlineinputborder(),
                                                errorBorder:
                                                    blueOutlineinputborder(),
                                                disabledBorder:
                                                    blueOutlineinputborder(),
                                                // alignLabelWithHint: true,
                                                floatingLabelBehavior:
                                                    FloatingLabelBehavior
                                                        .always,
                                                // focusColor: MLColors.green,
                                                // labelStyle: const TextStyle(),
                                                labelText: "From Date".tr,
                                                suffixIcon: const Icon(
                                                  Icons.calendar_month,
                                                  color: MLColors.black,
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
                                                  return "Please Select".tr;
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
                                                            DateTime(2023),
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
                                                border:
                                                    blueOutlineinputborder(),
                                                enabledBorder:
                                                    blueOutlineinputborder(),
                                                focusedBorder:
                                                    blueOutlineinputborder(),
                                                errorBorder:
                                                    blueOutlineinputborder(),
                                                disabledBorder:
                                                    blueOutlineinputborder(),
                                                floatingLabelBehavior:
                                                    FloatingLabelBehavior
                                                        .always,
                                                labelText: "To Date".tr,
                                                suffixIcon: const Icon(
                                                  Icons.calendar_month,
                                                  color: MLColors.black,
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
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Container(
                                              padding: const EdgeInsets.only(
                                                  right: 10),
                                              width: Get.width * 0.3,
                                              child: MLButton(
                                                onTap: () {
                                                  formGlobalKey.currentState!
                                                      .reset();
                                                  fromdate.clear();
                                                  todate.clear();

                                                  setState(() {
                                                    selectedfarm = null;

                                                    _irrigationcontroller
                                                        .onInit();
                                                  });
                                                },
                                                text: 'Clear'.tr,
                                              )),
                                          Container(
                                            padding: const EdgeInsets.only(
                                                right: 10),
                                            width: Get.width * 0.4,
                                            child: MLButton(
                                                text: "Search".tr,
                                                onTap: () {
                                                  if (formGlobalKey
                                                      .currentState!
                                                      .validate()) {
                                                    formGlobalKey.currentState!
                                                        .save();
                                                    Get.find<
                                                            IrrigationController>()
                                                        .getIrrigationSummary(
                                                            selectedfarm[
                                                                'farmBlockId'],
                                                            selectedtodate,
                                                            selectedfromdate)
                                                        .whenComplete(() {
                                                      setState(() {});
                                                    });
                                                  }
                                                }),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                        }),
                        _irrigationcontroller.irrigationsummaryresp.isEmpty ||
                                _irrigationcontroller.irrigationsummaryresp[0]
                                    .irrigations.isEmpty
                            ? Center(
                                child: NoDataFound(
                                  errormsg: "No Records Found...".tr,
                                ),
                              )
                            : Expanded(
                                child: SafeArea(
                                  child: Container(
                                    margin: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                        border: Border.all(color: Colors.grey)),
                                    child: Column(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(5),
                                          color: Colors.green,
                                          child: Row(
                                            children: [
                                              Expanded(
                                                  flex: 2,
                                                  child: Label(
                                                    textAlign: TextAlign.center,
                                                    label: "Date".tr,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                    // fontSize: 14,
                                                  )),
                                              Expanded(
                                                  flex: 2,
                                                  child: Label(
                                                    label:
                                                        "Quantity (In LTR)".tr,
                                                    fontWeight: FontWeight.bold,
                                                    textAlign: TextAlign.center,
                                                    color: Colors.white,
                                                    //fontSize: 14,
                                                  )),
                                              Expanded(
                                                  child: Label(
                                                label: 'type'.tr,
                                                //"Quantity (In LTR)".tr,
                                                fontWeight: FontWeight.bold,
                                                textAlign: TextAlign.center,
                                                color: Colors.white,
                                                // fontSize: 14,
                                              )),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: ListView.separated(
                                            controller: hideButtonController,
                                            padding:
                                                const EdgeInsets.only(top: 10),
                                            separatorBuilder: (context, index) {
                                              return const Divider();
                                            },
                                            shrinkWrap: true,
                                            itemCount: _irrigationcontroller
                                                .irrigationsummaryresp[0]
                                                .irrigations
                                                .length,
                                            itemBuilder: (context, index) {
                                              var snap = _irrigationcontroller
                                                  .irrigationsummaryresp[0]
                                                  .irrigations[index];
                                              debugPrint(
                                                  'Added response type ${snap.irrigationSystemName}');
                                              return Row(
                                                children: [
                                                  Expanded(
                                                      flex: 2,
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        children: [
                                                          Label(
                                                            label:
                                                                snap.irrigationDateLang ??
                                                                    'NA'.tr,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            textAlign: TextAlign
                                                                .center,
                                                          ),
                                                          Label(
                                                            label:
                                                                '${snap.fromTime.toString()}-${snap.toTime.toString()}',
                                                            textAlign: TextAlign
                                                                .center,
                                                            fontSize: 14,
                                                          ),
                                                          Label(
                                                            label:
                                                                '(${snap.duration.toString()})',
                                                            textAlign: TextAlign
                                                                .center,
                                                            fontSize: 14,
                                                          )
                                                        ],
                                                      )),
                                                  Expanded(
                                                      flex: 2,
                                                      child: Label(
                                                        textAlign:
                                                            TextAlign.center,
                                                        label: snap.quantityInLitre !=
                                                                null
                                                            ? snap
                                                                .quantityInLitre
                                                                .toString()
                                                            : "",
                                                      )),
                                                  Expanded(
                                                      child: Text(
                                                    snap.irrigationSystemName,
                                                    textAlign: TextAlign.center,
                                                    style: const TextStyle(
                                                        fontSize: 16),
                                                  ))
                                                ],
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                      ]),
                ),
        ));
  }
}
