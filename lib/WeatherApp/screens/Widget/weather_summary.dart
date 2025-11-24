import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../controller/global_controller.dart';

class WeatherDataSummary extends StatelessWidget {
  final GlobalController globalController;
  const WeatherDataSummary({required this.globalController, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          // Row 1: Temperature Details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              WeatherInfoColumn(
                icon: CupertinoIcons.thermometer,
                value:
                    "${globalController.weatherData["current"]["temperature"] ?? "-"}°C",
                label: "Temperature",
              ),
              WeatherInfoColumn(
                icon: CupertinoIcons.thermometer_sun,
                value:
                    "${globalController.weatherData["current"]["temperatureFeelsLike"] ?? "-"}°C",
                label: "Feels Like",
              ),
              WeatherInfoColumn(
                icon: CupertinoIcons.thermometer_snowflake,
                value:
                    "${globalController.weatherData["current"]["temperatureWindChill"] ?? "-"}°C",
                label: "Wind Chill",
              ),
            ],
          ),
          const SizedBox(height: 15),

          // Row 2: Wind Details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              WeatherInfoColumn(
                icon: CupertinoIcons.wind,
                value:
                    "${globalController.weatherData["current"]["windSpeed"] ?? "-"} km/h",
                label: "Wind Speed",
              ),
              WeatherInfoColumn(
                icon: CupertinoIcons.compass,
                value:
                    "${globalController.weatherData["current"]["windDirectionCardinal"] ?? "-"}",
                label: "Wind Direction",
              ),
              WeatherInfoColumn(
                icon: CupertinoIcons.gauge,
                value:
                    "${globalController.weatherData["current"]["windDirection"] ?? "-"}°",
                label: "Wind Degree",
              ),
            ],
          ),
          const SizedBox(height: 15),

          // Row 3: Humidity, Cloud Cover, and UV
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              WeatherInfoColumn(
                icon: CupertinoIcons.drop,
                value:
                    "${globalController.weatherData["current"]["relativeHumidity"] ?? "-"}%",
                label: "Humidity",
              ),
              WeatherInfoColumn(
                icon: CupertinoIcons.cloud,
                value:
                    "${globalController.weatherData["current"]["cloudCover"] ?? "-"}%",
                label: "Cloud Cover",
              ),
              WeatherInfoColumn(
                icon: CupertinoIcons.sun_max,
                value:
                    "UV: ${globalController.weatherData["current"]["uvIndex"] ?? "-"}",
                label:
                    "${globalController.weatherData["current"]["uvDescription"] ?? "-"}",
              ),
            ],
          ),
          const SizedBox(height: 15),

          // Row 4: Rain & Visibility
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              WeatherInfoColumn(
                icon: CupertinoIcons.cloud_rain,
                value:
                    "${globalController.weatherData["current"]["qpf"] ?? "-"} mm",
                label: "Rainfall",
              ),
              WeatherInfoColumn(
                icon: CupertinoIcons.eye,
                value:
                    "${globalController.weatherData["current"]["visibility"] ?? "-"} km",
                label: "Visibility",
              ),
              WeatherInfoColumn(
                icon: CupertinoIcons.umbrella,
                value:
                    "${globalController.weatherData["current"]["precipChance"] ?? "-"}%",
                label: "Precip Chance",
              ),
            ],
          ),
          const SizedBox(height: 15),

          // Row 5: Additional Details
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              WeatherInfoColumn(
                icon: CupertinoIcons.thermometer,
                value:
                    "${globalController.weatherData["current"]["temperatureDewPoint"] ?? "-"}°C",
                label: "Dew Point",
              ),
              WeatherInfoColumn(
                icon: CupertinoIcons.thermometer_sun,
                value:
                    "${globalController.weatherData["current"]["temperatureHeatIndex"] ?? "-"}°C",
                label: "Heat Index",
              ),
              WeatherInfoColumn(
                icon: CupertinoIcons.cloud_bolt_rain,
                value:
                    "${globalController.weatherData["current"]["precipType"] ?? "-"}",
                label: "Precip Type",
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WeatherInfoColumn extends StatelessWidget {
  final IconData icon;
  final String value;
  final String? label;
  final notExpanded;

  const WeatherInfoColumn({
    required this.icon,
    required this.value,
    this.label,
    this.notExpanded = true,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return notExpanded
        ? Expanded(
            child: Column(
              children: [
                Icon(icon, color: Colors.black),
                const SizedBox(height: 5),
                Text(value, style: const TextStyle(color: Colors.black)),
                if (label != null)
                  Text(label!, style: const TextStyle(color: Colors.black)),
              ],
            ),
          )
        : Column(
            children: [
              Icon(icon, color: Colors.black),
              const SizedBox(height: 5),
              Text(value, style: const TextStyle(color: Colors.black)),
              if (label != null)
                Text(label!, style: const TextStyle(color: Colors.black)),
            ],
          );
  }
}
