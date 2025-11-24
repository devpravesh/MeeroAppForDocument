import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controller/global_controller.dart';
import '../past_weather_graph.dart';

class ActualWeather extends StatelessWidget {
  final GlobalController globalController;

  const ActualWeather({Key? key, required this.globalController})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return globalController.weatherData["actualTemperatture"] != null &&
            globalController.weatherData["actualHumidity"] != null &&
            globalController.weatherData["actualRain"] != null &&
            globalController.weatherData["actualTemperatture"]
                .toString()
                .isNotEmpty &&
            globalController.weatherData["actualHumidity"]
                .toString()
                .isNotEmpty &&
            globalController.weatherData["actualRain"].toString().isNotEmpty
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey, width: 0.5),
                // boxShadow: [
                //   BoxShadow(
                //     color: Colors.black.withOpacity(0.5),
                //     spreadRadius: 1,
                //     blurRadius: 5,
                //     offset: const Offset(0, 3),
                //   ),
                // ],
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: InkWell(
                onTap: () {
                  Get.to(() => WeatherGraphScreen(
                        lat: globalController.weatherData["actualWSLatitude"]
                            .toString(),
                        long: globalController.weatherData["actualWSLongitude"]
                            .toString(),
                      ));
                },
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                          left: 15, right: 15, bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Weather Station Data",
                              style:
                                  TextStyle(color: Colors.black, fontSize: 15)),
                          globalController.weatherData["actualWSLatitude"] !=
                                      null &&
                                  globalController
                                          .weatherData["actualWSLongitude"] !=
                                      null &&
                                  globalController
                                      .weatherData["actualWSLatitude"]
                                      .toString()
                                      .isNotEmpty &&
                                  globalController
                                      .weatherData["actualWSLongitude"]
                                      .toString()
                                      .isNotEmpty
                              ? GestureDetector(
                                  onTap: () async {
                                    final latitude = globalController
                                        .weatherData["actualWSLatitude"];
                                    final longitude = globalController
                                        .weatherData["actualWSLongitude"];

                                    final googleMapsUrl = Uri.parse(
                                        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude');
                                    if (await canLaunchUrl(googleMapsUrl)) {
                                      await launchUrl(googleMapsUrl);
                                    } else {
                                      Fluttertoast.showToast(
                                          msg: 'Could not launch Google Maps');
                                    }
                                  },
                                  child: const Icon(
                                    CupertinoIcons.map,
                                    // ,
                                    color: Colors.black,
                                  ),
                                )
                              : const SizedBox()
                        ],
                      ),
                    ),
                    Container(
                      color: Colors.grey,
                      height: 0.5,
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              const Icon(CupertinoIcons.thermometer,
                                  color: Colors.black),
                              const SizedBox(height: 5),
                              Text(
                                  "${globalController.weatherData["actualTemperatture"]}°C",
                                  style: const TextStyle(color: Colors.black)),
                              const Text("Temperature",
                                  style: TextStyle(color: Colors.black)),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              const Icon(CupertinoIcons.drop,
                                  color: Colors.black),
                              const SizedBox(height: 5),
                              Text(
                                  "${globalController.weatherData["actualHumidity"]}%",
                                  style: const TextStyle(color: Colors.black)),
                              const Text("Humidity",
                                  style: TextStyle(color: Colors.black)),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              const Icon(CupertinoIcons.cloud_rain,
                                  color: Colors.black),
                              const SizedBox(height: 5),
                              Text(
                                  "${globalController.weatherData["actualRain"]} mm",
                                  style: const TextStyle(color: Colors.black)),
                              const Text("Rainfall",
                                  style: TextStyle(color: Colors.black)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text("VIEW GRAPH",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.blue,
                              fontSize: 11,
                            )),
                        SizedBox(
                          width: 3,
                        ),
                        Icon(
                          Icons.arrow_forward_sharp,
                          color: Colors.blue,
                          size: 12,
                        ),
                        SizedBox(width: 20),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          )
        : const SizedBox();
  }
}
