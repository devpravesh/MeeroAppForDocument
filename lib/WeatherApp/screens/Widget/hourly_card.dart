import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'weather_summary.dart';

class HourlyCard extends StatefulWidget {
  final Map<String, dynamic> hour;

  const HourlyCard({required this.hour, super.key});

  @override
  State<HourlyCard> createState() => _HourlyCardState();
}

class _HourlyCardState extends State<HourlyCard> {
  bool isExpanded = false;


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: () {
          setState(() {
            isExpanded = !isExpanded;
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey, width: 0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.hour["recordTime"] ?? "",
                              style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                          Text("${widget.hour["wxPhraseLong"] ?? ""}",
                              style: const TextStyle(
                                  color: Colors.black, fontSize: 14)),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Image.asset(
                        "assets/weather/${widget.hour["iconCode"]}.png",
                        scale: 7,
                      ),
                      const SizedBox(height: 5),
                      Text("${widget.hour["temperature"] ?? ""}°C",
                          style: const TextStyle(
                              color: Colors.black, fontSize: 18)),
                    ],
                  ),
                ),
                if (isExpanded) ...[
                  Container(width: 0.5, color: Colors.grey),
                  const SizedBox(width: 10),
                  Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: SizedBox(
                        width: 200,
                        child: GridView(
                          shrinkWrap: true,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3),
                          children: [
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.thermometer,
                              value: "${widget.hour["temperature"] ?? "-"}°C",
                              // label: "Temperature",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.thermometer_sun,
                              value:
                                  "${widget.hour["temperatureFeelsLike"] ?? "-"}°C",
                              // label: "Feels Like",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.wind,
                              value: "${widget.hour["windSpeed"] ?? "-"} km/h",
                              // label: "Wind Speed",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.gauge,
                              value: "${widget.hour["windGust"] ?? "-"} km/h",
                              // label: "Wind Gust",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.compass,
                              value: "${widget.hour["windDirection"] ?? "-"}°",
                              // label: "Wind Direction",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.location_north,
                              value:
                                  "${widget.hour["windDirectionCardinal"] ?? "-"}",
                              // label: "Wind Dir (Cardinal)",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.drop,
                              value:
                                  "${widget.hour["relativeHumidity"] ?? "-"}%",
                              // label: "Humidity",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.thermometer_snowflake,
                              value:
                                  "${widget.hour["temperatureDewPoint"] ?? "-"}°C",
                              // label: "Dew Point",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.thermometer_sun,
                              value:
                                  "${widget.hour["temperatureHeatIndex"] ?? "-"}°C",
                              // label: "Heat Index",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.snow,
                              value:
                                  "${widget.hour["temperatureWindChill"] ?? "-"}°C",
                              // label: "Wind Chill",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.cloud,
                              value: "${widget.hour["cloudCover"] ?? "-"}%",
                              // label: "Cloud Cover",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.sun_max,
                              value: "${widget.hour["uvIndex"] ?? "-"}",
                              // label: "UV Index",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.info,
                              value: "${widget.hour["uvDescription"] ?? "-"}",
                              // label: "UV Description",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.eye,
                              value: "${widget.hour["visibility"] ?? "-"} km",
                              // label: "Visibility",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.umbrella,
                              value: "${widget.hour["precipChance"] ?? "-"}%",
                              // label: "Precip Chance",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.cloud_bolt_rain,
                              value: "${widget.hour["precipType"] ?? "-"}",
                              // label: "Precip Type",
                            ),
                            WeatherInfoColumn(
                              notExpanded: false,
                              icon: CupertinoIcons.cloud_rain,
                              value: "${widget.hour["qpf"] ?? "-"} mm",
                              // label: "Rainfall (QPF)",
                            ),
                          ],
                        ),
                      )
                      // ),

                      ),
                  const SizedBox(width: 10),
                ]
              ],
            ),
          ),
        ));
  }
}
