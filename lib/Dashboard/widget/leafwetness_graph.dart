import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../utils/colors.dart';

// ignore: must_be_immutable
class LeafWetnessGraph extends StatelessWidget {
  LeafWetnessGraph({
    super.key,
    required this.topdata,
    required this.resp,
    required this.datafrom,
  });
  final List topdata;
  var resp;
  var datafrom;

  @override
  Widget build(BuildContext context) {
    // log(topdata.toString());
    return Column(
      children: [
        Text("leafWetness".tr),
        Padding(
          padding: const EdgeInsets.only(right: 18),
          child: SfCartesianChart(
            // zoomPanBehavior: _zoomPanBehavior,
            series: <CartesianSeries>[
              LineSeries(
                markerSettings: const MarkerSettings(
                  isVisible: true,
                ),
                color: Colors.blue,
                dataSource: topdata,
                xValueMapper: (temperature, _) => temperature.year,
                yValueMapper: (temperature, _) => temperature.leafwetnesssensor,
                name: 'Leaf Wetness',
              ),
            ],
            enableAxisAnimation: true,
            primaryXAxis: DateTimeAxis(
                axisLabelFormatter: (axisLabelRenderArgs) {
                  final String text = datafrom == "day"
                      ? DateFormat('hh a').format(
                          DateTime.fromMillisecondsSinceEpoch(
                              axisLabelRenderArgs.value.toInt()))
                      : DateFormat('d/M').format(
                          DateTime.fromMillisecondsSinceEpoch(
                              axisLabelRenderArgs.value.toInt()));
                  const TextStyle style = TextStyle(
                      color: Colors.black, fontWeight: FontWeight.normal);
                  return ChartAxisLabel(text, style);
                },
                // minimum: topdata[0].year,
                // maximum: topdata.last.year,
                // intervalType: DateTimeIntervalType.hours,
                // desiredIntervals: 12,
                // interval: 2,
                // plotOffset: 10,
                interval: datafrom == "day"
                    ? 2
                    : datafrom == "week"
                        ? 1
                        : 3,
                labelRotation: 270,
                labelStyle: const TextStyle(color: Colors.black)),
            primaryYAxis: NumericAxis(
                isVisible: true,
                plotBands: <PlotBand>[
                  PlotBand(
                    color: MLColors.graphOrangeColor,
                    //const Color(0xffFF5A36),
                    start: 60,
                    end: 100,
                  ),
                  PlotBand(
                    isVisible: true,
                    color: MLColors.graphGreenColor,
                    start: 30,
                    end: 60,
                  ),
                  PlotBand(
                    isVisible: true,

                    color: MLColors.graphBlueColor,
                    //const Color(0xff6BCAE2),
                    start: 0,
                    end: 30,
                  ),
                ],
                isInversed: false,
                minimum: 100,
                maximum: 0,
                desiredIntervals: 10),
            legend: Legend(
              isVisible: false,
              position: LegendPosition.top,
            ),
            // onChartTouchInteractionDown: (tapArgs) {
            //   TooltipBehavior().hide();
            // },
            tooltipBehavior: TooltipBehavior(enable: true),
          ),
        ),
      ],
    );
  }
}
