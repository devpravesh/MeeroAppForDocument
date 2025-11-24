import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/constants.dart';
import '../controller/global_controller.dart';
import 'Widget/actual_weather.dart';
import 'Widget/current_forcast.dart';
import 'Widget/forcast_card.dart';
import 'Widget/hourly_card.dart';
import 'Widget/weather_summary.dart';

class WeatherScreen extends StatefulWidget {
  final dynamic farmblockId;
  final dynamic bmcId;
  const WeatherScreen({this.farmblockId, this.bmcId, super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  GlobalController globalController = Get.find<GlobalController>();

  @override
  void initState() {
    super.initState();
    globalController.getWeatherData(widget.farmblockId, widget.bmcId);
  }

  @override
  void dispose() {
    globalController.farmblockName.value = "";
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        // backgroundColor: Colors.grey[200],
        appBar: AppBar(
          title: const Text("Weather Details"),
          backgroundColor: Colors.white,
        ),
        body: Obx(() {
          return globalController.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : globalController.weatherData.isEmpty
                  ? const Center(child: Text("Weather data is unavailable"))
                  : Container(
                      decoration: const BoxDecoration(
                          // gradient: LinearGradient(
                          //   begin: Alignment.topCenter,
                          //   end: Alignment.bottomCenter,
                          //   colors: [Colors.blue[300]!, Colors.blue[900]!],
                          // ),
                          ),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // SizedBox(
                            // height: MediaQuery.of(context).size.height * 0.1),
                            CurrentForcast(
                              globalController: globalController,
                            ),
                            const SizedBox(height: 20),
                            ActualWeather(
                              globalController: globalController,
                            ),
                            const SizedBox(height: 20),
                            WeatherDataSummary(
                                globalController: globalController),
                            const SizedBox(height: 30),
                            SizedBox(
                              height: 200,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.all(10),
                                itemCount: globalController
                                        .weatherData["hourly"]?.length ??
                                    0,
                                itemBuilder: (context, index) {
                                  var hour = globalController
                                      .weatherData["hourly"][index];
                                  return HourlyCard(hour: hour);
                                },
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20.0),
                              child: Align(
                                alignment: Alignment.center,
                                child: Text(
                                  "15 Days Forecast",
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10.0),
                              child: ListView.builder(
                                  padding: const EdgeInsets.only(top: 20),
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  itemCount: globalController
                                          .weatherData["daily"]?.length ??
                                      [].length,
                                  itemBuilder: (context, index) {
                                    var day = globalController
                                        .weatherData["daily"][index];
                                    return DayForcast(
                                      day: day,
                                    );
                                  }),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    );
        }));
  }
}
