import 'package:flutter/Material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:meerolink/Dashboard/Models/monthlydatamodel.dart';
import 'package:meerolink/Dashboard/widget/graphinfocolor.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import 'controller/dashboardcontroller.dart';
import 'irrigationtable.dart';
import 'tabview.dart';
import 'widget/humidity_graph.dart';
import 'widget/leafwetness_graph.dart';
import 'widget/temp_graph.dart';

class MonthlyChart extends StatefulWidget {
  final MonthlydataModel monthlydataModel;
  final tooltipBehavior;
  final zoompanbehavior;

  const MonthlyChart(this.monthlydataModel,
      {super.key, this.zoompanbehavior, required this.tooltipBehavior});

  @override
  State<MonthlyChart> createState() => _MonthlyChartState();
}

class _MonthlyChartState extends State<MonthlyChart> {
  final _controller = Get.find<DashboardController>();
  @override
  Widget build(BuildContext context) {
    // debugPrint(
    //     "${widget.monthlydataModel.irrigationObservation![12].irrigationObservationDate}");
    List<_MonthData> weekdata = [
      for (var i = 1; i < widget.monthlydataModel.data.length; i++)
        _MonthData(
          widget.monthlydataModel.data[i].recordDateTime,
          double.parse(widget.monthlydataModel.data[i].topsensor.toString()),
          double.parse(widget.monthlydataModel.data[i].middlesensor.toString()),
          double.parse(widget.monthlydataModel.data[i].bottomsensor.toString()),
          widget.monthlydataModel.isATRHSensorAvailable ?? false
              ? double.parse(
                  widget.monthlydataModel.data[i].humiditysensor.toString())
              : 0,
          widget.monthlydataModel.isLeafSensorAvailable ?? false
              ? double.parse(
                  widget.monthlydataModel.data[i].leafwetnesssensor.toString())
              : 0,
          widget.monthlydataModel.isATRHSensorAvailable ?? false
              ? double.parse(
                  widget.monthlydataModel.data[i].tempraturesensor.toString())
              : 0,
          widget.monthlydataModel.isBottomSensorAvailable,
          widget.monthlydataModel.isMiddleSensorAvailable,
        ),
    ];
    return Get.find<DashboardController>().isChartSelected
        ? Column(children: [
            SizedBox(
              // height: Get.height * 0.41,
              child: Obx(() => Get.find<DashboardController>().isLoading.value
                  ? const LoadingBox()
                  : widget.monthlydataModel.data.isEmpty
                      ? Center(
                          child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Expanded(
                                flex: 8,
                                child: Image.asset('assets/images/Charts.png',
                                    scale: 6)),
                            Expanded(child: Text("Graph data not found.".tr)),
                          ],
                        ))
                      : Padding(
                          padding: const EdgeInsets.only(right: 18),
                          child: Column(
                            children: [
                              Obx(
                                () => Padding(
                                  padding:
                                      const EdgeInsets.only(top: 10, bottom: 9),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text("moistureSensors".tr),
                                      const Text('-'),
                                      Text(_controller.nodeName.value)
                                    ],
                                  ),
                                ),
                              ),
                              SfCartesianChart(
                                zoomPanBehavior: widget.zoompanbehavior,
                                series: <CartesianSeries<_MonthData, DateTime>>[
                                  LineSeries(
                                    markerSettings:
                                        const MarkerSettings(isVisible: true),
                                    dataSource: weekdata,
                                    color: MLColors.topSensorColor,
                                    xValueMapper: (_MonthData sales, _) =>
                                        sales.year,
                                    yValueMapper: (_MonthData sales, _) =>
                                        sales.top,
                                    name: 'Top Sensor'.tr,
                                  ),
                                  if (widget.monthlydataModel
                                          .isMiddleSensorAvailable !=
                                      0)
                                    LineSeries(
                                      markerSettings:
                                          const MarkerSettings(isVisible: true),
                                      dataSource: weekdata,
                                      color: widget.monthlydataModel
                                                  .isBottomSensorAvailable !=
                                              0
                                          ? MLColors.middleSensorColor
                                          : MLColors.bottomSensorColor,
                                      xValueMapper: (_MonthData sales, _) =>
                                          sales.year,
                                      yValueMapper: (_MonthData sales, _) =>
                                          sales.middle,
                                      name: widget.monthlydataModel
                                                  .isBottomSensorAvailable !=
                                              0
                                          ? 'Middle Sensor'.tr
                                          : "Bottom Sensor".tr,
                                    ),
                                  if (widget.monthlydataModel
                                          .isBottomSensorAvailable !=
                                      0)
                                    LineSeries(
                                      markerSettings:
                                          const MarkerSettings(isVisible: true),
                                      dataSource: weekdata,
                                      color: MLColors.bottomSensorColor,
                                      xValueMapper: (_MonthData sales, _) =>
                                          sales.year,
                                      yValueMapper: (_MonthData sales, _) =>
                                          sales.bottom,
                                      name: 'Bottom Sensor'.tr,
                                    ),
                                ],
                                enableSideBySideSeriesPlacement: false,
                                enableAxisAnimation: true,
                                primaryXAxis: DateTimeAxis(
                                    edgeLabelPlacement: EdgeLabelPlacement.none,
                                    axisLabelFormatter: (axisLabelRenderArgs) {
                                      final String text = DateFormat('d/M')
                                          .format(DateTime
                                              .fromMillisecondsSinceEpoch(
                                                  axisLabelRenderArgs.value
                                                      .toInt()));
                                      const TextStyle style = TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.normal);
                                      return ChartAxisLabel(text, style);
                                    },
                                    interval: 3,
                                    plotOffset: 1,
                                    plotBands: <PlotBand>[
                                      for (var i = 0;
                                          i <
                                              widget.monthlydataModel.irrigation
                                                  .length;
                                          i++)
                                        PlotBand(
                                          shouldRenderAboveSeries: true,
                                          opacity: 0.6,
                                          isVisible: true,
                                          textAngle: 0,
                                          verticalTextAlignment:
                                              TextAnchor.start,
                                          color: MLColors.blue,
                                          start: widget.monthlydataModel
                                              .irrigation[i].fromTime,
                                          end: widget.monthlydataModel
                                              .irrigation[i].toTime,
                                        ),
                                    ],
                                    labelRotation: 270,
                                    labelStyle:
                                        const TextStyle(color: Colors.black)),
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
                                    position: LegendPosition.top),
                                tooltipBehavior: TooltipBehavior(enable: true),
                              ),
                            ],
                          ),
                        )),
            ),
            const SizedBox(
              height: 10,
            ),
            widget.monthlydataModel.data.isNotEmpty
                ? GraphInfoColor(
                    isBottomSensor: widget.monthlydataModel.data.isNotEmpty
                        ? widget.monthlydataModel.isBottomSensorAvailable != 0
                            ? true
                            : false
                        : false,
                    ismiddleSensor: widget.monthlydataModel.data.isNotEmpty
                        ? widget.monthlydataModel.isMiddleSensorAvailable != 0
                            ? true
                            : false
                        : false,
                    topSensorDepth: _controller.selectedFarmer['sensor1Depth'],
                    middleSensorDepth:
                        _controller.selectedFarmer['sensor2Depth'],
                    bottomSensorDepth:
                        _controller.selectedFarmer['sensor3Depth'],
                  )
                : const SizedBox(),
            if (widget.monthlydataModel.irrigation.length > 1 &&
                widget.monthlydataModel.data.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: IrrigationCard(
                    irridationdata:
                        widget.monthlydataModel.irrigationObservation),
              ),
            if (widget.monthlydataModel.isATRHSensorAvailable ?? false)
              TemperatureGraph(
                topdata: weekdata,
                datafrom: "month",
                resp: widget.monthlydataModel,
              ),
            if (widget.monthlydataModel.isATRHSensorAvailable ?? false)
              HumidityGraph(
                topdata: weekdata,
                resp: widget.monthlydataModel,
                datafrom: "month",
              ),
            if (widget.monthlydataModel.isLeafSensorAvailable ?? false)
              LeafWetnessGraph(
                topdata: weekdata,
                resp: widget.monthlydataModel,
                datafrom: "month",
              )
          ])
        : Obx(() => Get.find<DashboardController>().isLoading.value
            ? const LoadingBox()
            : widget.monthlydataModel.data.isEmpty
                ? SizedBox(
                    height: Get.height * 0.4,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                            flex: 8,
                            child: Image.asset('assets/images/Charts.png',
                                scale: 6)),
                        Expanded(child: Text("Graph data not found.".tr)),
                      ],
                    ),
                  )
                : TabView(
                    tabledata: weekdata,
                  ));
  }
}

class _MonthData {
  _MonthData(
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
