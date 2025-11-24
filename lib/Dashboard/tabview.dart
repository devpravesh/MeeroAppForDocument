import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class TabView extends StatelessWidget {
  // ignore: prefer_typing_uninitialized_variables
  final tabledata;
  const TabView({super.key, required this.tabledata});

  @override
  Widget build(BuildContext context) {
    // log(tabledata.toString(), name: "tabledata");
    return tabledata.isEmpty
        ? Center(
            child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Image.asset('assets/images/Charts.png', scale: 6),
              Column(
                children: [
                  // Text(
                  //   "Ooops!!!".tr,
                  //   style: const TextStyle(fontWeight: FontWeight.bold),
                  // ),
                  Text("Table data not found.".tr),
                ],
              ),
            ],
          ))
        : Container(
            height: Get.height * 0.55,
            margin: const EdgeInsets.all(15),
            decoration: const BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(15)),
                color: Colors.white),
            child: Column(
              children: [
                Container(
                  color: Colors.green,
                  padding: const EdgeInsets.all(5.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "Date Time".tr,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      Column(
                        children: [
                          Text("Top".tr,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                          Text('(KPA)'.tr,
                              style: const TextStyle(
                                  fontSize: 10, color: Colors.white)),
                        ],
                      ),
                      if (tabledata[0].isMiddleSensorAvailable != 0)
                        Column(
                          children: [
                            Text(
                                tabledata[0].isBottomSensorAvailable != 0
                                    ? 'Middle'.tr
                                    : "Bottom".tr,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                            Text('(KPA)'.tr,
                                style: const TextStyle(
                                    fontSize: 10, color: Colors.white)),
                          ],
                        ),
                      if (tabledata[0].isBottomSensorAvailable != 0)
                        Column(
                          children: [
                            Text("Bottom".tr,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                            Text('(KPA)'.tr,
                                style: const TextStyle(
                                    fontSize: 10, color: Colors.white)),
                          ],
                        ),
                    ],
                  ),
                ),
                // const Divider(
                //     // color: knewTextColor,
                //     ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.only(top: 5, bottom: 0),
                    height: Get.height * 0.49,
                    decoration: const BoxDecoration(
                      border: Border(
                        left: BorderSide(color: Colors.grey),
                        right: BorderSide(color: Colors.grey),
                        bottom: BorderSide(color: Colors.grey),
                      ),
                    ),
                    child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: tabledata.length,
                        itemBuilder: (context, index) {
                          var item = tabledata[index];
                          return Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  Text(
                                      DateFormat('dd-MM-yy\nhh:mm aaa').format(
                                        item.year,
                                      ),
                                      style:
                                          const TextStyle(color: Colors.black)),
                                  Text(item.top.toString(),
                                      style:
                                          const TextStyle(color: Colors.black)),
                                  if (tabledata[0].isMiddleSensorAvailable != 0)
                                    Text(item.middle.toString(),
                                        style: const TextStyle(
                                            color: Colors.black)),
                                  if (tabledata[0].isBottomSensorAvailable != 0)
                                    Text(item.bottom.toString(),
                                        style: const TextStyle(
                                            color: Colors.black)),
                                ],
                              ),
                              const Divider(
                                  // thickness: 0.8,
                                  //  color: knewTextColor,
                                  // endIndent: 20,
                                  // indent: 20,
                                  ),
                            ],
                          );
                        }),
                  ),
                )
              ],
            ));
  }
}
