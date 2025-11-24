import 'package:meerolink/Utils/Widget/loading.dart';
import 'package:meerolink/WeatherApp/screens/home_screen.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../FPO/widgets/label.dart';
import '../../../lib copy/Utils/noDataFound.dart';
import '../../WeatherApp/controller/global_controller.dart';
import '../../WeatherApp/screens/weather_home.dart';
import '../../utils/Widget/button.dart';
import '../../utils/constants.dart';
import '../controller/bmc_controller.dart';
import '../model/bmc_dataList.dart';

enum LineChartType {
  iceTemperature,
  panelVoltage,
  compressorSpeed,
  panelTemperature,
  batteryVoltage
}

enum PieChartType {
  grid,
  compressor,
}

class BMCDetails extends StatefulWidget {
  const BMCDetails({super.key});

  @override
  State<BMCDetails> createState() => _BMCDetailsState();
}

class _BMCDetailsState extends State<BMCDetails> {
  final _controller = Get.put(BMCController());
  // Get.put(BMCController());
  var _formKey = GlobalKey<FormState>();
  var arguments = Get.arguments;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.bmcDetailsInitValues();
      _controller.bmcDataInit();
      _controller.bmcListDataLoading.value = true;
      _controller.getBmcList();
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: customAppBar('BMC_DASHBOARD'.tr),
        drawer: Drawer(
          child: MLDrawer(),
        ),
        body: Obx(
          () => _controller.bmcListDataLoading.value
              ? const Center(
                  child: LoadingBox(),
                )
              : _controller.bmcListDataError.value
                  ? const Center(
                      child: NoDataFound(),
                    )
                  : Form(
                      key: _formKey,
                      child: SizedBox(
                        height: Get.height,
                        width: Get.width,
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                const SizedBox(
                                  height: 10,
                                ),
                                TextFormField(
                                  cursorHeight: 70,
                                  controller: _controller.dateController,
                                  readOnly: true,
                                  validator: ((value) {
                                    if (value == null || value.isEmpty) {
                                      return 'THIS_FIELD_CANNOT_BE_EMPTY'.tr;
                                    } else {
                                      return null;
                                    }
                                  }),
                                  onTap: () async {
                                    DateTime? pickedDate = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime(2020),
                                        lastDate: DateTime.now());
                                    _controller.dateTime = pickedDate;
                                    if (pickedDate != null) {
                                      String formattedDate =
                                          DateFormat('dd-MMM-yyyy')
                                              .format(pickedDate);
                                      _controller.dateController.text =
                                          formattedDate;
                                      _controller.date =
                                          DateFormat('yyyy-MM-dd')
                                              .format(pickedDate);
                                    }
                                  },
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.only(
                                        left: 8.0, bottom: 8.0, top: 8.0),
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    errorBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    border: blueOutlineinputborder(),
                                    disabledBorder: blueOutlineinputborder(),
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    focusColor: kPrimaryColor,
                                    // labelStyle: const TextStyle(),
                                    label: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text("Select Date".tr),
                                        redstar,
                                      ],
                                    ),
                                    suffixIcon: const Icon(
                                      Icons.calendar_month,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  height: 15,
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        cursorHeight: 70,
                                        controller:
                                            _controller.fromTimeController,
                                        readOnly: true,
                                        validator: ((value) {
                                          if (value == null || value.isEmpty) {
                                            return 'THIS_FIELD_CANNOT_BE_EMPTY'
                                                .tr;
                                          } else if (_controller
                                                  .fromTimeController
                                                  .text
                                                  .isNotEmpty &&
                                              _controller.toTimeController.text
                                                  .isNotEmpty &&
                                              _controller.dateController.text
                                                  .isNotEmpty) {
                                            DateTime dateTime1 = DateTime(
                                                _controller.dateTime!.year,
                                                _controller.dateTime!.month,
                                                _controller.dateTime!.day,
                                                _controller.fromTime!.hour,
                                                _controller.fromTime!.minute);
                                            DateTime dateTime2 = DateTime(
                                                _controller.dateTime!.year,
                                                _controller.dateTime!.month,
                                                _controller.dateTime!.day,
                                                _controller.toTime!.hour,
                                                _controller.toTime!.minute);

                                            if (dateTime1.isAfter(dateTime2)) {
                                              return 'From Time after To Time';
                                            } else {
                                              return null;
                                            }
                                          } else {
                                            return null;
                                          }
                                        }),
                                        onTap: () async {
                                          var fromTime = await showTimePicker(
                                              context: context,
                                              initialTime: TimeOfDay.now());
                                          _controller.fromTime = fromTime;
                                          if (fromTime != null) {
                                            // ignore: use_build_context_synchronously
                                            _controller.fromTimeController
                                                .text = TimeOfDay(
                                                    hour: fromTime.hour,
                                                    minute: fromTime.minute)
                                                .format(context);
                                            _controller.formattedStartTime =
                                                '${fromTime.hour}:${fromTime.minute}';
                                          }
                                        },
                                        decoration: InputDecoration(
                                          contentPadding: const EdgeInsets.only(
                                              left: 8.0, bottom: 8.0, top: 8.0),
                                          focusedErrorBorder:
                                              blueOutlineinputborder(),
                                          errorBorder: blueOutlineinputborder(),
                                          enabledBorder:
                                              blueOutlineinputborder(),
                                          focusedBorder:
                                              blueOutlineinputborder(),
                                          border: blueOutlineinputborder(),
                                          disabledBorder:
                                              blueOutlineinputborder(),
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          focusColor: kPrimaryColor,
                                          // labelStyle: const TextStyle(),
                                          label: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text("From Time".tr),
                                              redstar,
                                            ],
                                          ),
                                          suffixIcon: const Icon(
                                            Icons.access_time,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 10,
                                    ),
                                    Expanded(
                                      child: TextFormField(
                                        cursorHeight: 70,
                                        controller:
                                            _controller.toTimeController,
                                        readOnly: true,
                                        validator: ((value) {
                                          if (value == null || value.isEmpty) {
                                            return 'THIS_FIELD_CANNOT_BE_EMPTY'
                                                .tr;
                                          } else if (_controller
                                                  .fromTimeController
                                                  .text
                                                  .isNotEmpty &&
                                              _controller.toTimeController.text
                                                  .isNotEmpty &&
                                              _controller.dateController.text
                                                  .isNotEmpty) {
                                            DateTime dateTime1 = DateTime(
                                                _controller.dateTime!.year,
                                                _controller.dateTime!.month,
                                                _controller.dateTime!.day,
                                                _controller.fromTime!.hour,
                                                _controller.fromTime!.minute);
                                            DateTime dateTime2 = DateTime(
                                                _controller.dateTime!.year,
                                                _controller.dateTime!.month,
                                                _controller.dateTime!.day,
                                                _controller.toTime!.hour,
                                                _controller.toTime!.minute);

                                            if (dateTime2.isBefore(dateTime1)) {
                                              return 'To Time before From Time ';
                                            } else {
                                              return null;
                                            }
                                          } else {
                                            return null;
                                          }
                                        }),
                                        onTap: () async {
                                          var toTime = await showTimePicker(
                                              context: context,
                                              initialTime: TimeOfDay.now());
                                          _controller.toTime = toTime;
                                          if (toTime != null) {
                                            // ignore: use_build_context_synchronously
                                            _controller.toTimeController.text =
                                                TimeOfDay(
                                                        hour: toTime.hour,
                                                        minute: toTime.minute)
                                                    .format(context);
                                            _controller.formattedEndTime =
                                                '${toTime.hour}:${toTime.minute}';
                                          }
                                        },
                                        decoration: InputDecoration(
                                          contentPadding: const EdgeInsets.only(
                                              left: 8.0, bottom: 8.0, top: 8.0),
                                          focusedErrorBorder:
                                              blueOutlineinputborder(),
                                          errorBorder: blueOutlineinputborder(),
                                          enabledBorder:
                                              blueOutlineinputborder(),
                                          focusedBorder:
                                              blueOutlineinputborder(),
                                          border: blueOutlineinputborder(),
                                          disabledBorder:
                                              blueOutlineinputborder(),
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          focusColor: kPrimaryColor,
                                          // labelStyle: const TextStyle(),
                                          label: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text("To Time".tr),
                                              redstar,
                                            ],
                                          ),
                                          suffixIcon: const Icon(
                                            Icons.access_time,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: 15,
                                ),
                                DropdownButtonFormField2(
                                  validator: (value) {
                                    if (value == null) {
                                      return 'PLEASE_SELECT_BMC'.tr;
                                    } else {
                                      return null;
                                    }
                                  },
                                  dropdownStyleData: DropdownStyleData(
                                    maxHeight: 200,
                                    //width: 200,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  menuItemStyleData: const MenuItemStyleData(
                                    height: 40,
                                    padding:
                                        EdgeInsets.only(left: 14, right: 14),
                                  ),
                                  decoration: InputDecoration(
                                    label: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text("SELECT_BMC".tr),
                                        redstar,
                                      ],
                                    ),
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    isDense: true,
                                    hintStyle: const TextStyle(
                                        color: Colors.black, fontSize: 14),
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    errorBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    border: blueOutlineinputborder(),
                                    disabledBorder: blueOutlineinputborder(),
                                  ),
                                  onChanged: (newValue) {
                                    var value = newValue as Bmc;
                                    _controller.bmcId = value.bmcId ?? 0;
                                    _controller.bmcName = value.title ?? '';
                                  },
                                  items: _controller.bmcList.map((value) {
                                    return DropdownMenuItem(
                                      value: value,
                                      child: Text(value.title ?? 'NA'.tr),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(
                                  height: 15,
                                ),
                                SizedBox(
                                  width: Get.width,
                                  child: MLButton(
                                    onTap: () {
                                      if (_formKey.currentState!.validate()) {
                                        _controller.isBMCDataLoading.value =
                                            true;
                                        _controller.getBMCData();
                                      }
                                    },
                                    text: 'SHOW_DATA'.tr,
                                  ),
                                ),
                                const SizedBox(
                                  height: 15,
                                ),
                                _controller.isBMCDataLoading.value
                                    ? Column(
                                        children: [
                                          SizedBox(
                                            height: Get.height * 0.1,
                                          ),
                                          const LoadingBox(),
                                        ],
                                      )
                                    : _controller.bMCDataServerError.value
                                        ? const NoDataFound()
                                        : _controller.bmcData.isEmpty &&
                                                _controller.gridList.isEmpty
                                            ? Column(
                                                children: [
                                                  SizedBox(
                                                    height: Get.height * 0.2,
                                                  ),
                                                  Label(
                                                      label:
                                                          'Data Not Found'.tr)
                                                ],
                                              )
                                            : Column(
                                                children: [
                                                  if (_controller
                                                      .gridCompressorList
                                                      .isNotEmpty)
                                                    Column(
                                                      children: [
                                                        if (_controller
                                                                .gridCompressorList[
                                                                    0]
                                                                .gridAvailable !=
                                                            null)
                                                          _controller
                                                                      .gridCompressorList[
                                                                          0]
                                                                      .gridAvailable ==
                                                                  1
                                                              ? CustomPieChart(
                                                                  type:
                                                                      PieChartType
                                                                          .grid,
                                                                )
                                                              : const SizedBox(),
                                                        const SizedBox(
                                                          height: 10,
                                                        ),
                                                        CustomPieChart(
                                                          type: PieChartType
                                                              .compressor,
                                                        ),
                                                        const SizedBox(
                                                          height: 10,
                                                        )
                                                      ],
                                                    ),
                                                  if (_controller
                                                      .bmcData.isNotEmpty)
                                                    Column(
                                                      children: [
                                                        CustomLineChart(
                                                          type: LineChartType
                                                              .iceTemperature,
                                                        ),
                                                        const SizedBox(
                                                          height: 20,
                                                        ),
                                                        CustomLineChart(
                                                          type: LineChartType
                                                              .panelTemperature,
                                                        ),
                                                        const SizedBox(
                                                          height: 20,
                                                        ),
                                                        CustomLineChart(
                                                          type: LineChartType
                                                              .panelVoltage,
                                                        ),
                                                        const SizedBox(
                                                          height: 20,
                                                        ),
                                                        CustomLineChart(
                                                          type: LineChartType
                                                              .batteryVoltage,
                                                        ),
                                                        const SizedBox(
                                                          height: 20,
                                                        ),
                                                        CustomLineChart(
                                                          type: LineChartType
                                                              .compressorSpeed,
                                                        ),
                                                        const SizedBox(
                                                          height: 10,
                                                        ),
                                                        GestureDetector(
                                                          onTap: () {
                                                            Get.find<GlobalController>()
                                                                    .farmblockName
                                                                    .value =
                                                                _controller
                                                                    .bmcNameForWeatherLocation;

                                                            Get.to(() => WeatherScreen(
                                                                bmcId: _controller
                                                                    .bmcIdForWeatherLocation));
                                                            // Get.to(
                                                            //     () => Weather(
                                                            //           farmblockId:
                                                            //               '',
                                                            // bmcId: _controller
                                                            //     .bmcIdForWeatherLocation,
                                                            //         ),
                                                            //     arguments: [
                                                            // _controller
                                                            //     .bmcNameForWeatherLocation
                                                            //     ]);
                                                          },
                                                          child: Label(
                                                            label:
                                                                'View Weather Of BMC Location',
                                                            decoration:
                                                                TextDecoration
                                                                    .underline,
                                                            color: MLColors
                                                                .newBlueColor,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          height: 20,
                                                        )
                                                      ],
                                                    )
                                                ],
                                              )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
        ));
  }
}

//Line Chart Widget

class CustomLineChart extends StatelessWidget {
  final LineChartType type;
  CustomLineChart({super.key, required this.type});

  final _controller = Get.find<BMCController>();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: Label(
              label: type == LineChartType.iceTemperature
                  ? 'ICE_TEMP'.tr
                  : type == LineChartType.panelTemperature
                      ? 'PANEL_TEMP'.tr
                      : type == LineChartType.panelVoltage
                          ? 'PANEL_VOLT'.tr
                          : type == LineChartType.batteryVoltage
                              ? 'BATTERY_VOLT'.tr
                              : type == LineChartType.compressorSpeed
                                  ? 'COMPRESSOR_SPEED'.tr
                                  : 'NA'.tr),
        ),
        Container(
          padding: const EdgeInsets.all(5),
          color: Colors.white,
          child: SfCartesianChart(
            tooltipBehavior: TooltipBehavior(
                color: kSecondaryColor,
                animationDuration: 200,
                enable: true,
                builder: ((data, point, series, pointIndex, seriesIndex) {
                  return Container(
                      height: 60,
                      //   width: 80,
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Label(
                            label:
                                '${point.y.toString()}${type == LineChartType.iceTemperature ? '°C' : type == LineChartType.panelTemperature ? '°C' : type == LineChartType.panelVoltage ? 'V' : type == LineChartType.batteryVoltage ? 'V' : ''}',
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ],
                      ));
                })),
            zoomPanBehavior: ZoomPanBehavior(
                // Enables pinch zooming
                enablePinching: true),
            legend: Legend(isVisible: false),
            primaryXAxis: CategoryAxis(
                title: AxisTitle(text: 'TIME'.tr),
                labelRotation: 270,
                desiredIntervals: 10),
            primaryYAxis: NumericAxis(
                labelFormat: type == LineChartType.iceTemperature
                    ? '{value}°C'
                    : type == LineChartType.panelTemperature
                        ? '{value}°C'
                        : type == LineChartType.panelVoltage
                            ? '{value} V'
                            : type == LineChartType.batteryVoltage
                                ? '{value} V'
                                : type == LineChartType.compressorSpeed
                                    ? '{value} Hz'
                                    : '',
                title: AxisTitle(
                    text: type == LineChartType.iceTemperature
                        ? 'temperature'.tr
                        : type == LineChartType.panelTemperature
                            ? 'temperature'.tr
                            : type == LineChartType.panelVoltage
                                ? 'VOLT'.tr
                                : type == LineChartType.batteryVoltage
                                    ? 'VOLT'.tr
                                    : type == LineChartType.compressorSpeed
                                        ? 'SPEED'.tr
                                        : ''),
                minimum: type == LineChartType.iceTemperature ? -8 : 0,
                maximum: type == LineChartType.iceTemperature
                    ? 8
                    : type == LineChartType.panelTemperature
                        ? 100
                        : type == LineChartType.panelVoltage
                            ? 700
                            : type == LineChartType.batteryVoltage
                                ? 100
                                : type == LineChartType.compressorSpeed
                                    ? 100
                                    : null),
            series: [
              LineSeries(
                markerSettings: const MarkerSettings(isVisible: true),
                dataSource: _controller.bmcData,
                xValueMapper: (var data, _) {
                  DateTime time =
                      DateFormat('HH:mm').parse(data.recordTime.toString());
                  var value = DateFormat('h:mm a').format(time);
                  // var dateFormat = DateFormat(
                  //         "dd-MMM-yyyy")
                  //     .format(DateTime
                  //         .parse(
                  //             value));

                  return value;
                  //  dateFormat
                  //     .toString();
                },
                yValueMapper: (var data, _) {
                  double value;
                  type == LineChartType.iceTemperature
                      ? value = double.parse(data.iceTemperature ?? '0')
                      : type == LineChartType.panelTemperature
                          ? value = double.parse(data.panelTemperature ?? '0')
                          : type == LineChartType.panelVoltage
                              ? value = double.parse(data.panelVoltage ?? '0')
                              : type == LineChartType.batteryVoltage
                                  ? value =
                                      double.parse(data.batteryVoltage ?? '0')
                                  : type == LineChartType.compressorSpeed
                                      ? value = double.parse(
                                          data.compressorSpeed ?? '0')
                                      : value = 0;

                  // int result =
                  //     value.toInt();
                  return value;
                },
                dataLabelSettings: const DataLabelSettings(isVisible: false),
              ),
            ],
          ),
        )
      ],
    );
  }
}

//Pie Chart

class CustomPieChart extends StatelessWidget {
  final PieChartType type;
  CustomPieChart({super.key, required this.type});

  final _controller = Get.find<BMCController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: Label(
              label: type == PieChartType.compressor
                  ? 'COMPRESSOR_STATUS'.tr
                  : 'GRID_AVAILABILITY'.tr),
        ),
        Container(
            // padding: const EdgeInsets.all(5),
            color: Colors.white,
            child: SfCircularChart(series: [
              PieSeries(
                // innerRadius: "40",
                startAngle: 270,
                endAngle: 90,
                explode: true,
                explodeAll: true,
                explodeOffset: "1",
                // groupMode: CircularChartGroupMode.point,
                dataSource: type == PieChartType.compressor
                    ? _controller.compressorList
                    : _controller.gridList,
                xValueMapper: (var data, _) => data.category,
                yValueMapper: (var data, _) => data.total,
                pointColorMapper: (var data, _) => data.color,
                dataLabelMapper: (var data, _) =>
                    "${data.category}-${data.total}%",
                dataLabelSettings: const DataLabelSettings(
                  isVisible: true,
                ),
              )
            ]))
      ],
    );
  }
}
