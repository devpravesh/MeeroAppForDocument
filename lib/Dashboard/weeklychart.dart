import 'package:flutter/Material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/Dashboard/tabview.dart';
import 'package:meerolink/Dashboard/widget/graphinfocolor.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import 'Models/weeklydataModel.dart';
import 'irrigationtable.dart';
import 'widget/humidity_graph.dart';
import 'widget/leafwetness_graph.dart';
import 'widget/temp_graph.dart';

class WeeklyChart extends StatefulWidget {
  final WeeklydataModel weeklydataModel;
  final tooltipBehavior;
  const WeeklyChart(this.weeklydataModel,
      {super.key, this.ZoompanBehavior, required this.tooltipBehavior});
  final ZoompanBehavior;

  @override
  State<WeeklyChart> createState() => _WeeklyChartState();
}

class _WeeklyChartState extends State<WeeklyChart> {
  final _controller = Get.find<DashboardController>();

  @override
  Widget build(BuildContext context) {
    debugPrint('Data is${widget.weeklydataModel.data.length}');

    List<_WeekData> weekdata = [
      for (var i = 1; i < widget.weeklydataModel.data.length; i++)
        _WeekData(
          widget.weeklydataModel.data[i].recordDateTime,
          double.parse(widget.weeklydataModel.data[i].topsensor.toString()),
          double.parse(widget.weeklydataModel.data[i].middlesensor.toString()),
          double.parse(widget.weeklydataModel.data[i].bottomsensor.toString()),
          widget.weeklydataModel.isATRHSensorAvailable ?? false
              ? double.parse(
                  widget.weeklydataModel.data[i].humiditysensor.toString())
              : 0,
          widget.weeklydataModel.isLeafSensorAvailable ?? false
              ? double.parse(
                  widget.weeklydataModel.data[i].leafwetnesssensor.toString())
              : 0,
          widget.weeklydataModel.isATRHSensorAvailable ?? false
              ? double.parse(
                  widget.weeklydataModel.data[i].tempraturesensor.toString())
              : 0,
          widget.weeklydataModel.isBottomSensorAvailable,
          widget.weeklydataModel.isMiddleSensorAvailable,
        ),
    ];

    return Get.find<DashboardController>().isChartSelected
        ? widget.weeklydataModel.data.isEmpty
            ? SizedBox(
                height: Get.height * 0.4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                        flex: 8,
                        child:
                            Image.asset('assets/images/Charts.png', scale: 6)),
                    // Expanded(
                    //   child: Text(
                    //     "Ooops!!!".tr,
                    //     style: const TextStyle(fontWeight: FontWeight.bold),
                    //   ),
                    // ),
                    Expanded(child: Text("Graph data not found.".tr)),
                  ],
                ),
              )
            : Column(children: [
                SizedBox(
                    // height: Get.height * 0.41,
                    child: Obx(() => Get.find<DashboardController>()
                            .isLoading
                            .value
                        ? const LoadingBox()
                        : widget.weeklydataModel.data.isEmpty
                            ? SizedBox(
                                height: Get.height * 0.4,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Expanded(
                                        flex: 8,
                                        child: Image.asset(
                                            'assets/images/Charts.png',
                                            scale: 6)),
                                    // Expanded(
                                    //   child: Text(
                                    //     "Ooops!!!".tr,
                                    //     style: const TextStyle(
                                    //         fontWeight: FontWeight.bold),
                                    //   ),
                                    // ),
                                    Expanded(
                                        child:
                                            Text("Graph data not found.".tr)),
                                  ],
                                ),
                              )
                            : Padding(
                                padding: const EdgeInsets.only(right: 18),
                                child: Column(
                                  children: [
                                    Obx(
                                      () => Padding(
                                        padding: const EdgeInsets.only(
                                            top: 10, bottom: 9),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text("moistureSensors".tr),
                                            const Text('-'),
                                            Text(_controller.nodeName.value)
                                          ],
                                        ),
                                      ),
                                    ),
                                    SfCartesianChart(
                                      zoomPanBehavior: widget.ZoompanBehavior,
                                      series: <CartesianSeries<_WeekData,
                                          DateTime>>[
                                        LineSeries(
                                          markerSettings: const MarkerSettings(
                                              isVisible: true),
                                          dataSource: weekdata,
                                          color: MLColors.topSensorColor,
                                          xValueMapper: (_WeekData sales, _) =>
                                              sales.year,
                                          yValueMapper: (_WeekData sales, _) =>
                                              sales.top,
                                          name: 'Top Sensor'.tr,
                                        ),
                                        if (widget.weeklydataModel
                                                .isMiddleSensorAvailable !=
                                            0)
                                          LineSeries(
                                            markerSettings:
                                                const MarkerSettings(
                                                    isVisible: true),
                                            dataSource: weekdata,
                                            color: widget.weeklydataModel
                                                        .isBottomSensorAvailable !=
                                                    0
                                                ? MLColors.middleSensorColor
                                                : MLColors.bottomSensorColor,
                                            xValueMapper:
                                                (_WeekData sales, _) =>
                                                    sales.year,
                                            yValueMapper:
                                                (_WeekData sales, _) =>
                                                    sales.middle,
                                            name: widget.weeklydataModel
                                                        .isBottomSensorAvailable !=
                                                    0
                                                ? 'Middle Sensor'.tr
                                                : "Bottom Sensor".tr,
                                          ),
                                        if (widget.weeklydataModel
                                                .isBottomSensorAvailable !=
                                            0)
                                          LineSeries(
                                            markerSettings:
                                                const MarkerSettings(
                                                    isVisible: true),
                                            dataSource: weekdata,
                                            color: MLColors.bottomSensorColor,
                                            xValueMapper:
                                                (_WeekData sales, _) =>
                                                    sales.year,
                                            yValueMapper:
                                                (_WeekData sales, _) =>
                                                    sales.bottom,
                                            name: 'Bottom Sensor'.tr,
                                          ),
                                      ],
                                      enableSideBySideSeriesPlacement: false,
                                      enableAxisAnimation: true,
                                      primaryXAxis: DateTimeAxis(
                                          minimum: weekdata.isNotEmpty ||
                                                  weekdata.length >= 2
                                              ? weekdata.first.year
                                              : DateTime.now().subtract(
                                                  const Duration(days: 7)),
                                          maximum: weekdata.isNotEmpty ||
                                                  weekdata.length >= 2
                                              ? weekdata.last.year
                                              : DateTime.now(),
                                          edgeLabelPlacement:
                                              EdgeLabelPlacement.none,
                                          axisLabelFormatter:
                                              (axisLabelRenderArgs) {
                                            final String text = DateFormat(
                                                    'd/M')
                                                .format(DateTime
                                                    .fromMillisecondsSinceEpoch(
                                                        axisLabelRenderArgs
                                                            .value
                                                            .toInt()));
                                            const TextStyle style = TextStyle(
                                                color: Colors.black,
                                                fontWeight: FontWeight.normal);
                                            return ChartAxisLabel(text, style);
                                          },
                                          intervalType:
                                              DateTimeIntervalType.days,
                                          interval: 1,
                                          // desiredIntervals: 2,
                                          // dateFormat: DateFormat.Md(),
                                          plotOffset: 1,
                                          plotBands: [
                                            for (var i = 0;
                                                i <
                                                    widget.weeklydataModel
                                                        .irrigation.length;
                                                i++)
                                              PlotBand(
                                                shouldRenderAboveSeries: true,
                                                opacity: 0.6,
                                                isVisible: true,
                                                textAngle: 0,
                                                verticalTextAlignment:
                                                    TextAnchor.start,
                                                color: MLColors.blue,
                                                start: widget.weeklydataModel
                                                    .irrigation[i].fromTime,
                                                end: widget.weeklydataModel
                                                    .irrigation[i].toTime,
                                              ),
                                          ],
                                          labelRotation: 270,
                                          labelStyle: const TextStyle(
                                              color: Colors.black)),
                                      primaryYAxis: NumericAxis(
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
                                          minimum: 0,
                                          maximum: -60,
                                          desiredIntervals: 6),

                                      legend: Legend(
                                        isVisible: false,
                                        position: LegendPosition.top,
                                        // toggleSeriesVisibility: false,
                                      ),

                                      // Enable tooltip
                                      tooltipBehavior:
                                          TooltipBehavior(enable: true),
                                    ),
                                  ],
                                )))),
                const SizedBox(
                  height: 10,
                ),
                GraphInfoColor(
                  isBottomSensor:
                      widget.weeklydataModel.isBottomSensorAvailable != 0
                          ? true
                          : false,
                  ismiddleSensor:
                      widget.weeklydataModel.isMiddleSensorAvailable != 0
                          ? true
                          : false,
                  topSensorDepth: _controller.selectedFarmer['sensor1Depth'],
                  middleSensorDepth: _controller.selectedFarmer['sensor2Depth'],
                  bottomSensorDepth: _controller.selectedFarmer['sensor3Depth'],
                ),
                if (widget.weeklydataModel.irrigation.length > 1)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: IrrigationCard(
                        irridationdata:
                            widget.weeklydataModel.irrigationObservation),
                  ),
                if (widget.weeklydataModel.isATRHSensorAvailable ?? false)
                  TemperatureGraph(
                    topdata: weekdata,
                    datafrom: "week",
                    resp: widget.weeklydataModel,
                  ),
                if (widget.weeklydataModel.isATRHSensorAvailable ?? false)
                  HumidityGraph(
                    topdata: weekdata,
                    resp: widget.weeklydataModel,
                    datafrom: "week",
                  ),
                if (widget.weeklydataModel.isLeafSensorAvailable ?? false)
                  LeafWetnessGraph(
                    topdata: weekdata,
                    resp: widget.weeklydataModel,
                    datafrom: "week",
                  )
              ])
        : Obx(() => Get.find<DashboardController>().isLoading.value
            ? const LoadingBox()
            : widget.weeklydataModel.data.isEmpty
                ? SizedBox(
                    height: Get.height * 0.4,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                            flex: 8,
                            child: Image.asset('assets/images/Charts.png',
                                scale: 6)),
                        // Expanded(
                        //   child: Text(
                        //     "Ooops!!!".tr,
                        //     style: const TextStyle(fontWeight: FontWeight.bold),
                        //   ),
                        // ),
                        Expanded(child: Text("Graph data not found.".tr)),
                      ],
                    ),
                  )
                : TabView(
                    tabledata: weekdata,
                  ));
  }
}

class _WeekData {
  _WeekData(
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
  final DateTime year;
  final double top;
  final double middle;
  final double bottom;
  final dynamic tempraturesensor;
  final dynamic humiditysensor;
  final dynamic leafwetnesssensor;
}
