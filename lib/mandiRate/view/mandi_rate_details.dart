import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/mandiRate/controller/mandi_rate_controller.dart';
import 'package:meerolink/mandiRate/model/mandiRateFilter.dart' as mf;
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../widget/poweredby.dart';

class MandiRateDetails extends StatefulWidget {
  const MandiRateDetails({super.key});

  @override
  State<MandiRateDetails> createState() => _MandiRateDetailsState();
}

class _MandiRateDetailsState extends State<MandiRateDetails> {
  final formatCurrency =
      NumberFormat.simpleCurrency(locale: 'hi', decimalDigits: 0);
  final _controller = Get.find<MandiRateController>();
  String startDate = 'From Date'.tr;
  String endDate = 'To Date'.tr;

  @override
  void initState() {
    _controller.filterList = [
      _controller.yesterday,
      _controller.lastWeek,
      _controller.lastFifteenDays,
      _controller.lastMonth,
      _controller.custom
    ];
    _controller.option.value = _controller.yesterday;
    _controller.fromDate = '';
    _controller.toDate = '';
    _controller.isGraphSelected.value = false;
    _controller.option.value = _controller.yesterday;
    _controller.getMandiRateDetails();
    _controller.getMandiRateFilterData();
    _controller.startDateController.clear();
    _controller.endDateController.clear();
    super.initState();
  }

  @override
  void dispose() {
    _controller.isMandiRateDetailsLoading.value = true;
    _controller.isFilterDataLoading.value = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: MLColors.blue,
          centerTitle: true,
          title: Label(
            label: 'mandiRate'.tr,
            color: Colors.white,
            fontSize: 20,
            // fontWeight: FontWeight.bold,
          ),
          bottom: PreferredSize(
              preferredSize: Size(Get.width, Get.height * 0.05),
              child: Container(
                  color: const Color.fromARGB(255, 245, 235, 202),
                  width: Get.width,
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 2, horizontal: 5),
                      child: Text(
                        "mandiDisclaimer".tr,
                        style: const TextStyle(
                            color: Colors.red, fontWeight: FontWeight.bold),
                      )))),
        ),
        bottomNavigationBar: Container(
            // decoration: BoxDecoration(
            //     border: Border.all(width: 0.5, color: Colors.grey)),
            child: const PoweredBy()),
        body: Obx(() {
          return _controller.isMandiRateDetailsLoading.value
              ? const Center(
                  child: CircularProgressIndicator(
                    color: MLColors.blue,
                  ),
                )
              : Container(
                  height: Get.height,
                  width: Get.width,
                  padding: const EdgeInsets.all(10),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _controller.mandiRateDetailsModel == null
                            ? SizedBox()
                            : Container(
                                padding: const EdgeInsets.all(5),
                                width: Get.width,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(15)),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      flex: 1,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Label(
                                            label: _controller
                                                    .mandiRateDetailsModel!
                                                    .commodity ??
                                                'NA',
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            textAlign: TextAlign.center,
                                          ),
                                          Label(
                                            label: _controller
                                                    .mandiRateDetailsModel!
                                                    .variety ??
                                                'NA',
                                            fontSize: 12,
                                            textAlign: TextAlign.center,
                                          ),
                                          Label(
                                            label: _controller
                                                    .mandiRateDetailsModel!
                                                    .grade ??
                                                'NA',
                                            fontSize: 12,
                                            textAlign: TextAlign.center,
                                          )
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Label(
                                            label: _controller
                                                    .mandiRateDetailsModel!
                                                    .stateName ??
                                                'NA',
                                            textAlign: TextAlign.center,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          Label(
                                            label: _controller
                                                    .mandiRateDetailsModel!
                                                    .districtName ??
                                                'NA',
                                            fontSize: 12,
                                            textAlign: TextAlign.center,
                                          ),
                                          Label(
                                            label: _controller
                                                    .mandiRateDetailsModel!
                                                    .market ??
                                                'NA',
                                            fontSize: 12,
                                            textAlign: TextAlign.center,
                                          )
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      flex: 1,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Label(
                                            color: Colors.green,
                                            label: _controller
                                                        .mandiRateDetailsModel!
                                                        .modalPrice !=
                                                    null
                                                ? formatCurrency.format(
                                                    double.parse(_controller
                                                            .mandiRateDetailsModel!
                                                            .modalPrice ??
                                                        '0.0'))
                                                : '0',
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            textAlign: TextAlign.center,
                                          ),
                                          Label(
                                            label: _controller
                                                    .mandiRateDetailsModel!
                                                    .arrivalDateLang ??
                                                'NA',
                                            fontSize: 12,
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                        const SizedBox(
                          height: 15,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                width: Get.width * 0.5,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 5),
                                decoration: BoxDecoration(
                                    border: Border.all(color: MLColors.blue),
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(15)),
                                    color: Colors.white),
                                child: Padding(
                                  padding: const EdgeInsets.all(0),
                                  child: DropdownButton2(
                                    isExpanded: true,
                                    // padding: EdgeInsets.zero,
                                    style: const TextStyle(
                                        color: MLColors.newAppBarColor), //
                                    // dropdownColor: Colors
                                    //     .white, //dropdown menu background color
                                    // icon: const Icon(Icons.arrow_downward,
                                    //     color: MLColors
                                    //         .blue

                                    //         ), //dropdown indicator icon
                                    underline:
                                        Container(), //make underline empty
                                    value: _controller.option.value,
                                    //selectValue,
                                    onChanged: (value) {
                                      _controller.option.value = value ?? '';
                                      if (value == _controller.yesterday) {
                                        _controller.option.value =
                                            _controller.yesterday;
                                        _controller.fromDate = '';
                                        _controller.toDate = '';
                                        _controller.isFilterDataLoading.value =
                                            true;
                                        _controller.getMandiRateFilterData();
                                      } else if (value ==
                                          _controller.lastWeek) {
                                        _controller.option.value =
                                            _controller.lastWeek;
                                        _controller.fromDate = '';
                                        _controller.toDate = '';
                                        _controller.isFilterDataLoading.value =
                                            true;
                                        _controller.getMandiRateFilterData();
                                      } else if (value ==
                                          _controller.lastFifteenDays) {
                                        _controller.option.value =
                                            _controller.lastFifteenDays;
                                        _controller.fromDate = '';
                                        _controller.toDate = '';
                                        _controller.isFilterDataLoading.value =
                                            true;
                                        _controller.getMandiRateFilterData();
                                      } else if (value ==
                                          _controller.lastMonth) {
                                        _controller.option.value =
                                            _controller.lastMonth;
                                        _controller.fromDate = '';
                                        _controller.toDate = '';
                                        _controller.isFilterDataLoading.value =
                                            true;
                                        _controller.getMandiRateFilterData();
                                      } else {
                                        //custom
                                        _controller.option.value =
                                            _controller.custom;
                                        showCustomDialogue();
                                        // _controller.getMandiRateFilterData();
                                      }
                                    },
                                    items: _controller.filterList.map((items) {
                                      return DropdownMenuItem(
                                          value: items,
                                          child: Label(
                                            label: items,
                                            color: Colors.black,
                                            fontSize: 14,
                                          ));
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  GestureDetector(
                                      onTap: () {
                                        _controller.isGraphSelected.value =
                                            false;
                                      },
                                      child: Label(
                                        label: 'graph'.tr,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      )),
                                  CupertinoSwitch(
                                    thumbColor: knewTextColor,
                                    trackColor:
                                        const Color.fromRGBO(214, 227, 255, 1),
                                    activeColor:
                                        const Color.fromRGBO(214, 227, 255, 1),
                                    value: _controller.isGraphSelected.value,
                                    onChanged: (value) {
                                      _controller.isGraphSelected.value =
                                          !_controller.isGraphSelected.value;
                                    },
                                  ),
                                  GestureDetector(
                                      onTap: () {
                                        _controller.isGraphSelected.value =
                                            true;
                                      },
                                      child: Label(
                                          fontSize: 14,
                                          label: 'table'.tr,
                                          fontWeight: FontWeight.bold))
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        _controller.option.value == _controller.custom &&
                                _controller.toDate.isNotEmpty &&
                                _controller.fromDate.isNotEmpty
                            ? Visibility(
                                visible: true,
                                child: Label(
                                  fontSize: 15,
                                  label: _controller.toDate ==
                                          _controller.fromDate
                                      ? 'Showing data for ${DateFormat("dd-MMM-yyyy").format(DateTime.parse(_controller.toDate))}'
                                      //  'Showing Date for ${_controller.toDate}'
                                      : 'From : ${DateFormat("dd-MMM-yyyy").format(DateTime.parse(_controller.fromDate))
                                      // _controller.fromDate

                                      }, To : ${DateFormat("dd-MMM-yyyy").format(DateTime.parse(_controller.toDate))
                                      //_controller.toDate
                                      }',
                                  fontWeight: FontWeight.bold,
                                ))
                            : const SizedBox(),
                        SizedBox(
                          height: Get.height * 0.6,
                          child: Center(
                            child: _controller.isFilterDataLoading.value
                                ? const CircularProgressIndicator(
                                    color: MLColors.blue,
                                  )
                                : Column(
                                    children: [
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      Expanded(
                                          child: _controller
                                                      .isGraphSelected.value ==
                                                  false
                                              ? _controller.mandiRateFilterList
                                                      .isEmpty
                                                  ? noData()
                                                  : Container(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              5),
                                                      color: Colors.white,
                                                      child: SfCartesianChart(
                                                        zoomPanBehavior:
                                                            ZoomPanBehavior(
                                                                // Enables pinch zooming
                                                                enablePinching:
                                                                    true),
                                                        legend: Legend(
                                                            isVisible: false),
                                                        primaryXAxis:
                                                            CategoryAxis(
                                                                labelRotation:
                                                                    270,
                                                                desiredIntervals:
                                                                    15),
                                                        primaryYAxis: NumericAxis(
                                                            numberFormat: NumberFormat
                                                                .simpleCurrency(
                                                                    decimalDigits:
                                                                        0,
                                                                    locale:
                                                                        'hi')),
                                                        tooltipBehavior:
                                                            TooltipBehavior(
                                                                color: MLColors
                                                                    .blue,
                                                                animationDuration:
                                                                    200,
                                                                enable: true,
                                                                builder: ((data,
                                                                    point,
                                                                    series,
                                                                    pointIndex,
                                                                    seriesIndex) {
                                                                  return Container(
                                                                      height:
                                                                          60,
                                                                      padding:
                                                                          const EdgeInsets
                                                                              .all(
                                                                              5),
                                                                      child:
                                                                          Column(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.center,
                                                                        children: [
                                                                          Label(
                                                                            label:
                                                                                '${'rate'.tr} : ₹ ${point.y?.toInt().toString()}',
                                                                            color:
                                                                                Colors.white,
                                                                            fontSize:
                                                                                12,
                                                                          ),
                                                                          Label(
                                                                            label:
                                                                                '${'date'.tr} : ${point.x.toString()}',
                                                                            color:
                                                                                Colors.white,
                                                                            fontSize:
                                                                                12,
                                                                          ),
                                                                        ],
                                                                      ));
                                                                })),
                                                        series: [
                                                          LineSeries<mf.Data,
                                                              String>(
                                                            markerSettings:
                                                                const MarkerSettings(
                                                                    isVisible:
                                                                        true),
                                                            dataSource: _controller
                                                                .mandiRateFilterList,
                                                            xValueMapper:
                                                                (mf.Data data,
                                                                    _) {
                                                              var value = data
                                                                  .arrivalDate
                                                                  .toString();
                                                              // var dateFormat = DateFormat(
                                                              //         "dd-MMM-yyyy")
                                                              //     .format(DateTime
                                                              //         .parse(
                                                              //             value));

                                                              return value;
                                                              //  dateFormat
                                                              //     .toString();
                                                            },
                                                            yValueMapper:
                                                                (mf.Data data,
                                                                    _) {
                                                              double value =
                                                                  double.parse(
                                                                      data.modalPrice ??
                                                                          '');
                                                              int result =
                                                                  value.toInt();
                                                              return result;
                                                            },
                                                            dataLabelSettings:
                                                                const DataLabelSettings(
                                                                    isVisible:
                                                                        true),
                                                          ),
                                                        ],
                                                      ),
                                                    )
                                              : _controller.mandiRateFilterList
                                                      .isEmpty
                                                  ? noData()
                                                  : tabview()),
                                    ],
                                  ),
                          ),
                        )
                      ],
                    ),
                  ),
                );
        }));
  }

//Date Picker
  void _pickDate(bool isStartDate) {
    DateTime selectedDate = DateTime.now();
    showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: DateTime(2000),
        lastDate: selectedDate,
        //DateTime(2100),
        builder: (BuildContext context, child) {
          return Theme(
              data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                      primary: MLColors.newAppBarColor, surface: Colors.white)),
              child: child!);
        }).then((value) {
      if (value != null) {
        //var   selectedDate = value;
        var date = DateFormat("yyyy-MM-dd").format(value).toString();
        if (isStartDate) {
          setState(() {
            // startDate = date;
            _controller.startDateController.text = date;
          });
        } else {
          setState(() {
            // endDate = date;
            _controller.endDateController.text = date;
          });
        }
        print(date);
        // _SelectTime(context);
      } else {
        return;
      }
    });
  }

//Custom Date Widget
  showCustomDialogue() {
    var key = GlobalKey<FormState>();
    return showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
              child: Form(
            key: key,
            child: Container(
                height: Get.height * 0.5,
                decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(15))),
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Label(
                      label: 'selectDates'.tr,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: MLColors.blue,
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    SingleChildScrollView(
                      child: SizedBox(
                        height: Get.height * 0.2,
                        width: Get.width,
                        child: Column(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  _pickDate(true);
                                },
                                child: TextFormField(
                                  style: const TextStyle(color: Colors.black),
                                  controller: _controller.startDateController,
                                  validator: ((value) {
                                    if (value!.isEmpty) {
                                      return 'pleaseSelectText'.tr;
                                    } else if (_controller.startDateController
                                            .text.isNotEmpty &&
                                        _controller.endDateController.text
                                            .isNotEmpty) {
                                      var dt = DateTime.parse(
                                          _controller.startDateController.text);
                                      var dt1 = DateTime.parse(
                                          _controller.endDateController.text);
                                      if (dt.isAfter(dt1)) {
                                        return 'startDateCannotBeAfterEndDate'
                                            .tr;
                                      } else if (dt1.difference(dt).inDays >
                                          31) {
                                        return 'selectRangeWithinOneMonth'.tr;
                                      } else {
                                        return null;
                                      }
                                    } else {
                                      return null;
                                    }
                                  }),
                                  enabled: false,
                                  decoration: InputDecoration(
                                      label: Label(
                                        label: startDate,
                                        fontSize: 16,
                                        color: startDate == 'From Date'.tr
                                            ? Colors.grey
                                            : Colors.black,
                                      ),
                                      suffixIconColor: MLColors.blue,
                                      suffixIcon:
                                          const Icon(Icons.calendar_month),
                                      errorBorder: blueOutlineinputborder(),
                                      disabledBorder: blueOutlineinputborder(),
                                      enabledBorder: blueOutlineinputborder(),
                                      focusedBorder: blueOutlineinputborder()),
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  _pickDate(false);
                                },
                                child: TextFormField(
                                  style: const TextStyle(color: Colors.black),
                                  controller: _controller.endDateController,
                                  validator: ((value) {
                                    if (value!.isEmpty) {
                                      return 'pleaseSelectText'.tr;
                                    } else if (_controller.startDateController
                                            .text.isNotEmpty &&
                                        _controller.endDateController.text
                                            .isNotEmpty) {
                                      var dt = DateTime.parse(
                                          _controller.startDateController.text);
                                      var dt1 = DateTime.parse(
                                          _controller.endDateController.text);
                                      if (dt.isAfter(dt1)) {
                                        return 'endDateCannotBeBeforeStartDate'
                                            .tr;
                                      } else if (dt1.difference(dt).inDays >
                                          31) {
                                        return 'selectRangeWithinOneMonth'.tr;
                                      } else {
                                        return null;
                                      }
                                    } else {
                                      return null;
                                    }
                                  }),
                                  enabled: false,
                                  decoration: InputDecoration(
                                      suffixIconColor: MLColors.blue,
                                      suffixIcon:
                                          const Icon(Icons.calendar_month),
                                      label: Label(
                                        label: endDate,
                                        fontSize: 16,
                                        color: endDate == 'To Date'.tr
                                            ? Colors.grey
                                            : Colors.black,
                                      ),
                                      errorBorder: blueOutlineinputborder(),
                                      disabledBorder: blueOutlineinputborder(),
                                      enabledBorder: blueOutlineinputborder(),
                                      focusedBorder: blueOutlineinputborder()),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    MLButton(
                      onTap: () {
                        if (key.currentState!.validate()) {
                          _controller.fromDate =
                              _controller.startDateController.text;
                          _controller.toDate =
                              _controller.endDateController.text;
                          _controller.isFilterDataLoading.value = true;
                          _controller.getMandiRateFilterData();
                          Get.close(1);
                        }
                      },
                      text: 'Continue'.tr,
                    )
                  ],
                )),
          ));
        });
  }

//Tabular Data Widget
  Widget tabview() {
    return Container(
        width: Get.width,
        //height: Get.height * 0.6,
        decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              left: BorderSide(
                color: Colors.grey,
              ),
              right: BorderSide(
                color: Colors.grey,
              ),
              bottom: BorderSide(
                color: Colors.grey,
              ),
            )),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // DataTable(
              //   columnSpacing: Get.width * .5,
              //   headingRowColor:
              //       MaterialStateColor.resolveWith((states) => Colors.green),
              //   headingRowHeight: 45,
              //   columns: [
              //     DataColumn(
              //       label: Label(
              //         textAlign: TextAlign.left,
              //         label: 'date'.tr,
              //         color: Colors.white,
              //         fontWeight: FontWeight.bold,
              //       ),
              //     ),
              //     DataColumn(
              //       label: Label(
              //           textAlign: TextAlign.right,
              //           label: 'rate'.tr,
              //           color: Colors.white,
              //           fontWeight: FontWeight.bold),
              //     ),
              //   ],
              //   rows: _controller.mandiRateFilterList.map((element) {
              //     var value = element;
              //     // var dateValue = element.arrivalDate;
              //     return DataRow(cells: [
              //       DataCell(Label(
              //           textAlign: TextAlign.end,
              //           label:
              //               // dateFormat
              //               value.arrivalDate ?? 'Empty')),
              //       DataCell(Label(
              //         textAlign: TextAlign.end,
              //         label: formatCurrency.format(
              //             double.parse(value.modalPrice ?? 'Empty').toInt()),
              //       ))
              //     ]);
              //   }).toList(),
              // ),
              Container(
                height: 40,
                decoration: const BoxDecoration(color: Colors.green),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    //  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Label(
                          textAlign: TextAlign.center,
                          label: 'date'.tr,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Expanded(
                        child: Label(
                            textAlign: TextAlign.center,
                            label: 'rate'.tr,
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                ),
              ),
              ..._controller.mandiRateFilterList.map((element) {
                var value = element;
                // var dateValue = element.arrivalDate;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Label(
                                textAlign: TextAlign.center,
                                label:
                                    // dateFormat
                                    value.arrivalDate ?? 'Empty'),
                          ),
                          Expanded(
                            child: Label(
                              textAlign: TextAlign.center,
                              label: formatCurrency.format(
                                  double.parse(value.modalPrice ?? 'Empty')
                                      .toInt()),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider()
                  ],
                );
              })
            ],
          ),
        ));
  }
}

Widget noData() {
  return Container(
    decoration: const BoxDecoration(
        color: Colors.white,
        //  border: Border.all(color: MLColors.blue),
        borderRadius: BorderRadius.all(Radius.circular(15))),
    child: Center(
      child: Label(
        label: 'noDataFound'.tr,
        fontSize: 18,
        textAlign: TextAlign.center,
      ),
    ),
  );
}
