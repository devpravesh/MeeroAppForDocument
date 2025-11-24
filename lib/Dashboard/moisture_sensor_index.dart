import 'dart:convert';

import 'package:meerolink/Dashboard/Models/dailydataModel.dart';
import 'package:meerolink/Dashboard/Models/monthlydatamodel.dart';
import 'package:meerolink/Dashboard/Models/weeklydataModel.dart';
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/Dashboard/irrigationtable.dart';
import 'package:meerolink/Dashboard/monthlychart.dart';
import 'package:meerolink/Dashboard/tabview.dart';
import 'package:meerolink/Dashboard/weeklychart.dart';
import 'package:meerolink/Dashboard/widget/graphinfocolor.dart';
import 'package:meerolink/Dashboard/widget/humidity_graph.dart';
import 'package:meerolink/Dashboard/widget/is_meerosure_opted.dart';
import 'package:meerolink/Dashboard/widget/leafwetness_graph.dart';
import 'package:meerolink/Dashboard/widget/temp_graph.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/WeatherApp/screens/home_screen.dart';
import 'package:meerolink/WeatherApp/screens/weather_home.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../WeatherApp/controller/global_controller.dart';
import 'search_delegate.dart';

class MoistureSensorIndex extends StatefulWidget {
  const MoistureSensorIndex({super.key});

  @override
  State<MoistureSensorIndex> createState() => _MoistureSensorIndexState();
}

class _MoistureSensorIndexState extends State<MoistureSensorIndex> {
  final DashboardController _controller = Get.find<DashboardController>();
  late ZoomPanBehavior _zoomPanBehavior;
  // final DashboardBloc _controller.dashboardBloc = DashboardBloc();
  late TooltipBehavior _tooltipBehavior;

  @override
  void initState() {
    _zoomPanBehavior = ZoomPanBehavior(
        enablePanning: true,
        enableSelectionZooming: true,
        enableMouseWheelZooming: true,
        zoomMode: ZoomMode.x,
        enablePinching: true);
    _tooltipBehavior = TooltipBehavior(
      animationDuration: 200,
      enable: true,
    );

    super.initState();
  }

  var dropdownvalue;
  String dropDownFilterValue = 'Day'.tr;
  List<String> filterValues = ['Day'.tr, 'Week'.tr, 'Month'.tr];
  Widget graphbody(DailydataModel resp, WeeklydataModel weeklydataModel,
      MonthlydataModel monthlydataModel) {
    dropdownvalue ??= _controller.moisturesensors![0];
    // debugPrint('monthly model is ${jsonEncode(monthlydataModel)}');
    // log(resp.data![resp.data!.length - 1].topsensor.toString());
    List<_MoistureSensorData> topdata = [
      for (var i = 0; i < resp.data!.length; i++)
        _MoistureSensorData(
          resp.data![i].recordDateTime!,
          resp.data![i].topsensor,
          double.parse(resp.data![i].middlesensor.toString()),
          double.parse(resp.data![i].bottomsensor.toString()),
          resp.isATRHSensorAvailable ?? false
              ? double.parse(resp.data![i].humiditysensor.toString())
              : 0,
          resp.isLeafSensorAvailable ?? false
              ? double.parse(resp.data![i].leafwetnesssensor.toString())
              : 0,
          resp.isATRHSensorAvailable ?? false
              ? double.parse(resp.data![i].tempraturesensor.toString())
              : 0,
          resp.isBottomSensorAvailable,
          resp.isMiddleSensorAvailable,
        )
    ];

    return ListView(
        shrinkWrap: true,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Container(
            decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [
              MLColors.newBlueColor,
              MLColors.faintBlueColor,
              MLColors.newBlueColor,
            ])),
            child: Column(children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "${'Welcome'.tr} ${_controller.salutaion ?? ""} ${_controller.firstname ?? ""} ${_controller.lastname ?? ""}",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.white
                        //Colors.white
                        // Color.fromRGBO(83, 116, 187, 1),
                        ),
                  ),
                ),
              ),
              if ((_controller.moisturesensors?.length ?? 0) > 1)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_controller.role == "7")
                      Flexible(
                        child: DropdownButton(
                          isExpanded: true,
                          // isDense: true,
                          value: dropdownvalue,
                          icon: const Icon(Icons.keyboard_arrow_down,
                              color: Colors.white),
                          underline: Container(
                            height: 3,
                            color: Colors.transparent,
                          ),
                          selectedItemBuilder: (_) {
                            return _controller.moisturesensors!
                                .map<Widget>((item) {
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  "${item['farmBlockNameView'] ?? ""}"
                                  " ${item['nodeName'] ?? ""}",
                                  style: const TextStyle(color: Colors.white),
                                ),
                              );
                            }).toList();
                          },
                          items: _controller.moisturesensors!.map((items) {
                            return DropdownMenuItem(
                                value: items,
                                child:
                                    Text("${items['farmBlockNameView'] ?? ""} -"
                                        " ${items['nodeName'] ?? ""}"));
                          }).toList(),
                          itemHeight: 60,
                          menuMaxHeight: Get.height * 0.6,
                          onChanged: (newValue) {
                            // log(newValue.toString());
                            setState(() {
                              dropdownvalue = newValue!;
                              debugPrint(jsonEncode(dropdownvalue).toString());
                              _controller.selectedFarmer = dropdownvalue;
                              _controller.nodeName.value =
                                  dropdownvalue['nodeName'];
                            });
                            _controller.callMoistureSensorData(
                                dropdownvalue!['gatewayId']);
                          },
                        ),
                      ),
                    if (_controller.role != "7")
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Column(
                          children: [
                            Text(
                              "${_controller.selectedFarmer['salutation'] ?? ""} "
                              "${_controller.selectedFarmer['firstName'] ?? ""} "
                              "${_controller.selectedFarmer['lastName'] ?? ""}"
                              " - ${_controller.selectedFarmer['location'] ?? ""}",
                              // "Amol Gaikwad - Solapur",
                              style: const TextStyle(
                                color: Colors.white,
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  color: kPrimaryColor,
                                ),
                                Text(
                                  // Farmblock Name -
                                  "${_controller.selectedFarmer['farmBlockNameView'] ?? ""} - ${_controller.selectedFarmer['nodeName'] ?? ""}",
                                  // "Farmblock Name",
                                  style: const TextStyle(
                                      fontSize: 12, color: kBackgroundColor),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(
                      width: 10,
                    ),
                    if (_controller.role != "7")
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              CupertinoIcons.search,
                              // size: 30,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              showSearch(
                                context: context,
                                delegate: CustomSearchDelegate(),
                              );
                            },
                          ),
                          IconButton(
                              onPressed: () {
                                _controller.selectedFarmer?['mobile'] != null
                                    ? launchUrl(Uri(
                                        scheme: "tel",
                                        path:
                                            "+91${_controller.selectedFarmer?['mobile']}"))
                                    : Fluttertoast.showToast(
                                        msg: "Mobile Number Not Exist");
                              },
                              icon: const Icon(
                                CupertinoIcons.phone,
                                size: 20,
                                color: Colors.white,
                              )),
                        ],
                      )
                  ],
                ),
              const SizedBox(
                height: 20,
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ListTile(
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(width: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    onTap: () {
                      Get.find<GlobalController>().farmblockName.value =
                          _controller.selectedFarmer!['farmBlockName'] ?? "";

                      Get.to(() => WeatherScreen(
                          farmblockId:
                              _controller.selectedFarmer!['farmBlockId']));
                      // Get.to(
                      //     () => Weather(
                      //         farmblockId: dropdownvalue!['farmBlockId']),
                      //     arguments: [
                      //       dropdownvalue!['farmBlockNameView'] ?? 'NA'
                      //     ]);
                      // dropdownvalue!['farmBlockId']
                    },
                    tileColor: Colors.blue[50],
                    title: SizedBox(
                      width: Get.width,
                      child: Stack(
                        children: [
                          Align(
                            alignment: Alignment.center,
                            child: Image.asset(
                                'assets/images/weather_background.png',
                                color: const Color(0xff406fb6)
                                // const Color.fromRGBO(70, 118, 186, 1),
                                ),
                          ),
                          Positioned(
                            top: 0,
                            bottom: 0,
                            left: Get.width * 0.05,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                _controller.selectedFarmer['farmBlockName'] ==
                                            null ||
                                        (_controller.selectedFarmer[
                                                    'farmBlockName'] !=
                                                null &&
                                            _controller
                                                .selectedFarmer['farmBlockName']
                                                .toString()
                                                .isEmpty)
                                    ? Text(
                                        (Get.locale!.languageCode != "en"
                                                ? "${"NA"} ${'View Weather of'.tr}"
                                                : "${'View Weather of'.tr} ${"NA"}")
                                            .toUpperCase(),
                                        style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white),
                                      )
                                    : Text(
                                        (Get.locale!.languageCode != "en"
                                                ? "${_controller.selectedFarmer['farmBlockName'] ?? "NA"} ${'View Weather of'.tr}"
                                                : "${'View Weather of'.tr} ${_controller.selectedFarmer['farmBlockName'] ?? "NA"}")
                                            .toUpperCase(),
                                        style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white),
                                      ),
                                Image.asset(
                                  'assets/weather/02d.png',
                                  height: 30,
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    )),
              )
            ]),
          ),
          Obx(() => _controller.nftisloading.value
              ? const LinearProgressIndicator(
                  color: knewTextColor,
                )
              : const SizedBox()),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  height: 40,
                  width: 100,
                  margin: const EdgeInsets.only(left: 10, top: 10),
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(30)),
                      color: Color.fromRGBO(214, 227, 255, 1)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton(
                      // Initial Value
                      value: dropDownFilterValue,
                      icon: const Icon(Icons.keyboard_arrow_down),

                      // Array list of items
                      items: filterValues.map((filterValue) {
                        return DropdownMenuItem(
                          value: filterValue,
                          child: Text(
                            filterValue,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        );
                      }).toList(),

                      onChanged: (newValue) {
                        setState(() {
                          dropDownFilterValue = newValue!;
                        });
                      },
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    InkWell(
                      onTap: () {
                        if (Get.find<DashboardController>().isChartSelected) {
                          setState(() {
                            Get.find<DashboardController>().isChartSelected =
                                false;
                          });
                        }
                      },
                      child: Text(
                        'table'.tr,
                        style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    CupertinoSwitch(
                      thumbColor: knewTextColor,
                      trackColor: const Color.fromRGBO(214, 227, 255, 1),
                      activeColor: const Color.fromRGBO(214, 227, 255, 1),
                      value: Get.find<DashboardController>().isChartSelected,
                      onChanged: (value) {
                        setState(() {
                          Get.find<DashboardController>().isChartSelected =
                              value;
                        });
                      },
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    InkWell(
                      onTap: () {
                        if (!Get.find<DashboardController>().isChartSelected) {
                          setState(() {
                            Get.find<DashboardController>().isChartSelected =
                                true;
                          });
                        }
                      },
                      child: Text(
                        'Chart'.tr,
                        style: const TextStyle(
                            color: Colors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // dailyChart(resp, topdata),
          SizedBox(
            // height: Get.height + Get.height,
            width: Get.width,
            child: dropDownFilterValue.trim() == 'Day'.tr
                ? resp.data!.isEmpty
                    ? Center(
                        child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Image.asset('assets/images/Charts.png',
                              height: Get.height * 0.32),
                          Column(
                            children: [
                              // Text(
                              //   "Ooops!!!".tr,
                              //   style: const TextStyle(
                              //       fontWeight: FontWeight.bold),
                              // ),
                              const SizedBox(
                                height: 17,
                              ),
                              Text("Graph data not found.".tr),
                            ],
                          ),
                        ],
                      ))
                    : dailyChart(resp, topdata)
                : dropDownFilterValue == 'Month'.tr
                    ? MonthlyChart(
                        monthlydataModel,
                        zoompanbehavior: _zoomPanBehavior,
                        tooltipBehavior: _tooltipBehavior,
                      )
                    : WeeklyChart(
                        weeklydataModel,
                        ZoompanBehavior: _zoomPanBehavior,
                        tooltipBehavior: _tooltipBehavior,
                      ),
          ),
        ]);
  }

  Widget dailyChart(var resp, var topdata) {
    return Get.find<DashboardController>().isChartSelected
        ? ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              SizedBox(
                // height: Get.height * 0.5,
                child: Obx(() => _controller.isLoading.value
                    ? const LoadingBox()
                    : resp.data!.isEmpty
                        ? Center(
                            child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Image.asset('assets/images/Charts.png', scale: 6),
                              Column(
                                children: [
                                  // Text(
                                  //   "Ooops!!!".tr,
                                  //   style: const TextStyle(
                                  //       fontWeight: FontWeight.bold),
                                  // ),
                                  Text("Graph data not found.".tr),
                                ],
                              ),
                            ],
                          ))
                        : SizedBox(
                            //  height: Get.height * 0.45,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 18),
                              child: GraphWidget(
                                  zoomPanBehavior: _zoomPanBehavior,
                                  topdata: topdata,
                                  resp: resp,
                                  tooltipBehavior: _tooltipBehavior),
                            ),
                          )),
              ),
              const SizedBox(
                height: 10,
              ),
              GraphInfoColor(
                isBottomSensor:
                    resp.isBottomSensorAvailable != 0 ? true : false,
                ismiddleSensor:
                    resp.isMiddleSensorAvailable != 0 ? true : false,
              ),
              const SizedBox(height: 10),
              if (resp.irrigation.length > 1)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: IrrigationCard(
                      irridationdata: resp.irrigationObservation),
                ),
              if (resp.isATRHSensorAvailable)
                TemperatureGraph(
                  topdata: topdata,
                  datafrom: "day",
                  resp: resp,
                ),
              if (resp.isATRHSensorAvailable)
                HumidityGraph(
                  topdata: topdata,
                  resp: resp,
                  datafrom: "day",
                ),
              if (resp.isLeafSensorAvailable)
                LeafWetnessGraph(
                  topdata: topdata,
                  resp: resp,
                  datafrom: "day",
                )
            ],
          )
        : resp.data!.isEmpty
            ? Center(
                child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Image.asset('assets/images/Charts.png', scale: 6),
                  Column(
                    children: [
                      // Text(
                      //   "Ooops!!!".tr,
                      //   style: const TextStyle(fontWeight: FontWeight.bold),
                      // ),
                      Text("Graph data not found.".tr),
                    ],
                  ),
                ],
              ))
            : TabView(
                tabledata: topdata,
              );
  }

  @override
  Widget build(BuildContext context) {
    // Get.put<RegisterController>(RegisterController());
    return Scaffold(
        backgroundColor: Colors.white,
        // extendBodyBehindAppBar: true,
        appBar: customAppBar('moistureSensors'.tr),
        drawer: Obx(
          () => _controller.error!.isNotEmpty
              ? Drawer(
                  child: SafeArea(
                    child: Center(
                        child: Column(
                      children: [
                        Text(_controller.error!.value),
                        ListTile(
                          leading: Image.asset(
                            "assets/images/logout.png",
                            color: MLColors.newBlueColor,
                            scale: 9.5,
                          ),
                          title: Label(label: "Log Out".tr),
                          onTap: () {
                            Get.dialog(
                              AlertDialog(
                                // backgroundColor: Colors.white,
                                title: const Text("Logout"),
                                content: SizedBox(
                                  // color: Colors.white,
                                  height: Get.height * 0.35,
                                  child: SingleChildScrollView(
                                    child: Column(
                                      children: [
                                        Text(
                                            "Are you sure you want to Log-Out ?"
                                                .tr),
                                        Image.asset(
                                          "assets/images/logOutImage.png",
                                          height: Get.height * 0.2,
                                          fit: BoxFit.fitWidth,
                                        ),
                                        SizedBox(
                                          width: Get.width,
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: MLButton(
                                                  text: "Yes".tr,
                                                  onTap: () async {
                                                    Get.find<
                                                            DashboardController>()
                                                        .logout();
                                                  },
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 10,
                                              ),
                                              Expanded(
                                                child: MLButton(
                                                  text: "No",
                                                  onTap: () {
                                                    Get.back();
                                                  },
                                                ),
                                              )
                                            ],
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    )),
                  ),
                )
              : Drawer(
                  child: MLDrawer(),
                ),
        ),
        body: Obx(() => _controller.dataisrefreshing.value
            ? const LoadingBox()
            : _controller.error!.isNotEmpty
                ? Center(
                    child: NoDataFound(
                    errormsg: _controller.error!.value,
                  ))
                : RefreshIndicator.adaptive(
                    onRefresh: () async {
                      _controller.getNFTdata();
                    },
                    child: Padding(
                        padding: const EdgeInsets.only(top: 0),
                        child:
                            _controller.refreshResp[0].isMoistureSensorOpted ??
                                    false
                                ? _controller.isLoading.value
                                    ? const LoadingBackgroungBox()
                                    : _controller.daydataResponse != null
                                        ? graphbody(
                                            _controller.daydataResponse,
                                            _controller.weekdataResponse,
                                            _controller.monthdataResponse)
                                        : SizedBox(
                                            child: Text(""),
                                          )
                                : _controller.refreshResp[0].isMeeroSureOpted ??
                                        false
                                    ? MeeroSureOpted(controller: _controller)
                                    : Obx(() => Column(
                                          mainAxisAlignment:
                                              _controller.nftresp.isNotEmpty
                                                  ? MainAxisAlignment.start
                                                  : MainAxisAlignment.center,
                                          children: [
                                            Center(
                                                child: Text(
                                              "You have not opted any services yet."
                                                  .tr,
                                            )),
                                            // const SizedBox()
                                          ],
                                        ))),
                  )));
  }
}

class GraphWidget extends StatelessWidget {
  GraphWidget({
    super.key,
    required ZoomPanBehavior zoomPanBehavior,
    required this.topdata,
    required this.resp,
    required TooltipBehavior tooltipBehavior,
  })  : _zoomPanBehavior = zoomPanBehavior,
        _tooltipBehavior = tooltipBehavior;

  final ZoomPanBehavior _zoomPanBehavior;
  final List<_MoistureSensorData> topdata;
  final TooltipBehavior _tooltipBehavior;
  final resp;
  final _controller = Get.find<DashboardController>();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("moistureSensors".tr),
              const Text('-'),
              Text(_controller.nodeName.value)
            ],
          ),
        ),
        SfCartesianChart(
          zoomPanBehavior: _zoomPanBehavior,
          series: <CartesianSeries<_MoistureSensorData, DateTime>>[
            LineSeries(
              markerSettings: const MarkerSettings(
                isVisible: true,
              ),
              color: Colors.blue,
              dataSource: topdata,
              xValueMapper: (_MoistureSensorData sales, _) => sales.year,
              yValueMapper: (_MoistureSensorData sales, _) => sales.top,
              name: 'Top Sensor'.tr,
            ),
            if (resp.data![0].middlesensor != 0)
              LineSeries(
                  markerSettings: const MarkerSettings(isVisible: true),
                  dataSource: topdata,
                  color: resp.data![0].bottomsensor != 0
                      ? Colors.black
                      : Colors.yellow,
                  xValueMapper: (_MoistureSensorData sales, _) => sales.year,
                  yValueMapper: (_MoistureSensorData sales, _) => sales.middle,
                  name: resp.data![0].bottomsensor != 0
                      ? "Middle Sensor".tr
                      : 'Bottom Sensor'.tr,
                  enableTooltip: true),
            if (resp.data![0].bottomsensor != 0)
              LineSeries(
                color: Colors.yellow,
                markerSettings: const MarkerSettings(isVisible: true),
                dataSource: topdata,
                xValueMapper: (_MoistureSensorData sales, _) => sales.year,
                yValueMapper: (_MoistureSensorData sales, _) => sales.bottom,
                name: 'Bottom Sensor'.tr,
              ),
          ],
          // enableSideBySideSeriesPlacement: false,
          enableAxisAnimation: true,
          primaryXAxis: DateTimeAxis(
              minimum: topdata[0].year,
              maximum: topdata.last.year,
              intervalType: DateTimeIntervalType.hours,

              // maximumLabels: 12,
              desiredIntervals: 12,
              interval: 2,
              plotOffset: 10,
              plotBands: <PlotBand>[
                for (var i = 0; i < resp.irrigation!.length; i++)
                  PlotBand(
                    shouldRenderAboveSeries: true,
                    opacity: 0.6,
                    isVisible: true,
                    // text: "Irrigation",
                    // textStyle: const TextStyle(color: Colors.white),
                    // size: ,
                    textAngle: 0,
                    verticalTextAlignment: TextAnchor.start,
                    color: MLColors.blue,
                    //const Color.fromARGB(255, 113, 183, 241),
                    start: resp.irrigation![i].fromTime,
                    end: resp.irrigation![i].toTime,
                  ),
              ],
              labelRotation: 270,
              labelStyle: const TextStyle(color: Colors.black)),
          primaryYAxis: NumericAxis(
              isVisible: true,
              plotBands: <PlotBand>[
                PlotBand(
                  color: MLColors.graphOrangeColor,
                  start: -40,
                  end: -60,
                ),
                PlotBand(
                  color: MLColors.graphyellowColor,
                  start: -35,
                  end: -40,
                ),
                PlotBand(
                  isVisible: true,
                  color: MLColors.graphGreenColor,
                  start: -15,
                  end: -35,
                ),
                PlotBand(
                  isVisible: true,
                  color: MLColors.graphBlueColor,
                  start: 0,
                  end: -15,
                ),
              ],
              isInversed: true,
              minimum: -60,
              maximum: 0,
              desiredIntervals: 6),
          // onLegendTapped: null,

          legend: Legend(
            isVisible: false,
            // toggleSeriesVisibility: false,
            position: LegendPosition.top,
          ),
          onChartTouchInteractionDown: (tapArgs) {
            _tooltipBehavior.hide();
          },
          // Enable tooltip
          tooltipBehavior: _tooltipBehavior,
        ),
      ],
    );
  }
}

class _MoistureSensorData {
  _MoistureSensorData(
      this.year,
      this.top,
      this.middle,
      this.bottom,
      this.humiditysensor,
      this.leafwetnesssensor,
      this.tempraturesensor,
      this.isBottomSensorAvailable,
      this.isMiddleSensorAvailable);
  final dynamic isMiddleSensorAvailable;
  final dynamic isBottomSensorAvailable;
  final dynamic year;
  final dynamic top;
  final dynamic middle;
  final dynamic bottom;
  final dynamic tempraturesensor;
  final dynamic humiditysensor;
  final dynamic leafwetnesssensor;
}
