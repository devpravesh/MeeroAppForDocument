import 'package:flutter/material.dart';

import 'hourly_card.dart';

class DayForcast extends StatefulWidget {
  final Map<String, dynamic> day;
  const DayForcast({required this.day, super.key});

  @override
  State<DayForcast> createState() => _DayForcastState();
}

class _DayForcastState extends State<DayForcast> {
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
          child: Padding(
            padding: const EdgeInsets.all(0.0),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            "assets/weather/${widget.day["iconCode"]}.png",
                            scale: 7,
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.day["day"],
                                  style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                              Text(widget.day["recordDate"],
                                  style: const TextStyle(
                                      color: Colors.black, fontSize: 14)),
                            ],
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "${widget.day["minTemperature"]}°C - ${widget.day["maxTemperature"]}°C",
                            style: const TextStyle(
                                color: Colors.black, fontSize: 18),
                          ),
                          Text(
                            "Rain: ${widget.day["qpf"]} mm",
                            style: const TextStyle(
                                color: Colors.black, fontSize: 14),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isExpanded) ...[
                  Column(
                    children: [
                      Container(
                        color: Colors.grey,
                        height: 0.5,
                      ),
                      SizedBox(
                        height: 200, // Adjust the height as needed
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.all(10),
                          itemCount: widget.day["hourlyData"].length,
                          itemBuilder: (context, hourIndex) {
                            var hour = widget.day["hourlyData"][hourIndex];
                            return HourlyCard(hour: hour);
                          },
                        ),
                      ),
                    ],
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }
}
