import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../controller/global_controller.dart';

class CurrentForcast extends StatelessWidget {
  final GlobalController globalController;

  const CurrentForcast({Key? key, required this.globalController})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // GestureDetector(
              //   onTap: () {
              //     // Get.back();
              //   },
              //   child: const Icon(
              //     Icons.arrow_back_ios,
              //     color: Colors.white,
              //   ),
              // ),
              Column(
                children: [
                  Text(
                    globalController.weatherData["current"]?["cityName"] ?? "",
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  if (globalController.farmblockName.isNotEmpty)
                    Text(
                      globalController.farmblockName.value,
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.black45,
                      ),
                    ),
                ],
              ),
              // const SizedBox()
              // globalController.weatherData["actualWSLatitude"] != null &&
              //         globalController.weatherData["actualWSLongitude"] !=
              //             null &&
              //         globalController.weatherData["actualWSLatitude"]
              //             .toString()
              //             .isNotEmpty &&
              //         globalController.weatherData["actualWSLongitude"]
              //             .toString()
              //             .isNotEmpty
              //     ? GestureDetector(
              //         onTap: () async {
              //           final latitude =
              //               globalController.weatherData["actualWSLatitude"];
              //           final longitude =
              //               globalController.weatherData["actualWSLongitude"];

              //           final googleMapsUrl = Uri.parse(
              //               'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude');
              //           if (await canLaunchUrl(googleMapsUrl)) {
              //             await launchUrl(googleMapsUrl);
              //           } else {
              //             Fluttertoast.showToast(
              //                 msg: 'Could not launch Google Maps');
              //           }
              //         },
              //         child: const Icon(
              //           Icons.map_outlined,
              //           color: Colors.black,
              //         ),
              //       )
              //     : const SizedBox()
            ],
          ),
        ),
        // const SizedBox(height: 10),
        Text(
          DateFormat('EEEE, MMM d, yyyy').format(DateTime.now()),
          style: const TextStyle(
            fontSize: 18,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Image.asset(
              "assets/weather/${globalController.weatherData["current"]?["iconCode"]}.png",
              scale: 1.8,
            ),
            // const SizedBox(height: 10),
            // const SizedBox(height: 10),
            Column(
              children: [
                Text(
                  "${globalController.weatherData["current"]?["temperature"]}°C",
                  style: const TextStyle(
                    fontSize: 50,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  globalController.weatherData["current"]?["wxPhraseLong"],
                  style: const TextStyle(
                    fontSize: 24,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
