import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../utils/constants.dart';
import '../controller/global_controller.dart';

class WeatherGraphScreen extends StatefulWidget {
  final String? lat;
  final String? long;
  const WeatherGraphScreen({required this.lat, required this.long, super.key});

  @override
  State<WeatherGraphScreen> createState() => _WeatherGraphScreenState();
}

class _WeatherGraphScreenState extends State<WeatherGraphScreen> {
  List<WeatherData> weatherList = [];
  GlobalController globalController = Get.find<GlobalController>();

  @override
  void initState() {
    super.initState();

    assignWeatherData();
  }

  // final Random random = Random();
  Future<void> assignWeatherData() async {
    await globalController.getPastActualWeatherData(widget.lat, widget.long);
    weatherList = globalController.actualPastWeatherData.map((data) {
      return WeatherData(
        dateTime: DateTime.parse(data["recordDateTime"]),
        temperature: data["temprature"] != null
            ? double.tryParse(data["temprature"].toString()) ?? 0.0
            : 0.0,
        humidity: double.tryParse(data["humidity"].toString()) ?? 0.0,
        rain: double.tryParse(data["rain"].toString()) ?? 0.0,
        // rain: random.nextDouble() * 10,
      );
    }).toList();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weather Station Data"),
        backgroundColor: Colors.white,
      ),
      // appBar: customAppBar(
      //   "Weather Station Data",
      // ),
      body: Obx(() => globalController.isPastWeatherLoading.value
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Chip(
                      side: BorderSide.none,
                      label: Text(
                        "Data From ${globalController.actualPastWeatherFromDate} to ${globalController.actualPastWeatherToDate}", // Showing the only date range
                        style: const TextStyle(color: Colors.black),
                      ),
                      backgroundColor: Colors.grey[200],
                    ),
                  ),
                  _buildChart(
                    title: "Temperature (°C)",
                    valueIn: "°C",
                    color: Colors.red,
                    data: weatherList,
                    yValueMapper: (WeatherData data) => data.temperature,
                  ),
                  _buildChart(
                    title: "Humidity (%)",
                    valueIn: "%",
                    color: Colors.blue,
                    data: weatherList,
                    yValueMapper: (WeatherData data) => data.humidity,
                  ),
                  _buildChart(
                    title: "Rainfall (mm)",
                    valueIn: "mm",
                    color: Colors.green,
                    data: weatherList,
                    yValueMapper: (WeatherData data) => data.rain,
                    isColumnChart: true, // Use column chart for rain
                  ),
                ],
              ),
            )),
    );
  }

  Widget _buildChart({
    required String title,
    required String valueIn,
    required Color color,
    required List<WeatherData> data,
    required double Function(WeatherData) yValueMapper,
    bool isColumnChart = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SfCartesianChart(
            plotAreaBorderWidth: 0,
            primaryXAxis: DateTimeAxis(
              interval: 0.5,
              dateFormat: DateFormat('dd EEE \nhh:mm a'), // Show day and time
              intervalType: DateTimeIntervalType.days,
              // title: AxisTitle(text: "Days"),
              majorGridLines: const MajorGridLines(width: 0),
            ),
            primaryYAxis: NumericAxis(
              title: AxisTitle(text: "Value ($valueIn)"),
              majorGridLines: const MajorGridLines(width: 0),
            ),
            tooltipBehavior: TooltipBehavior(
              enable: true,
              header: title,
              textAlignment: ChartAlignment.center,
              format: 'point.x point.y $valueIn',
            ),
            series: <CartesianSeries>[
              isColumnChart
                  ? ColumnSeries<WeatherData, DateTime>(
                      dataSource: data,
                      xValueMapper: (WeatherData data, _) => data.dateTime,
                      yValueMapper: (WeatherData data, _) => yValueMapper(data),
                      color: color,
                      dataLabelSettings:
                          const DataLabelSettings(isVisible: false),
                    )
                  : AreaSeries<WeatherData, DateTime>(
                      dataSource: data,
                      xValueMapper: (WeatherData data, _) => data.dateTime,
                      yValueMapper: (WeatherData data, _) => yValueMapper(data),
                      color: color,
                      markerSettings: const MarkerSettings(isVisible: false),
                      borderColor: color,
                      borderWidth: 1,
                      trendlines: <Trendline>[
                        Trendline(
                          type: TrendlineType.linear,
                          color: color,
                          dashArray: <double>[5, 5],
                          width: 1,
                        )
                      ],
                      gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: <Color>[
                            color
                                .withOpacity(0.0), // Light version of the color
                            color.withOpacity(0.2), // Medium transparency
                            color.withOpacity(0.4),
                          ],
                          stops: const <double>[
                            0.0,
                            0.5,
                            1.0,
                          ]),
                    ),
            ],
          ),
          const Divider(
            indent: 10,
            endIndent: 10,
            thickness: 0.5,
          )
        ],
      ),
    );
  }
}

class WeatherData {
  final dynamic dateTime;
  final dynamic temperature;
  final dynamic humidity;
  final dynamic rain;

  WeatherData(
      {required this.dateTime,
      required this.temperature,
      required this.humidity,
      required this.rain});
}
