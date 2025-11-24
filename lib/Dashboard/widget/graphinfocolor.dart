import 'package:flutter/Material.dart';
import 'package:get/get.dart';
import 'package:meerolink/utils/colors.dart';

import '../../FPO/widgets/label.dart';

class GraphInfoColor extends StatelessWidget {
  bool isBottomSensor;
  bool ismiddleSensor;
  String? topSensorDepth;
  String? middleSensorDepth;
  String? bottomSensorDepth;
  GraphInfoColor(
      {super.key,
      required this.isBottomSensor,
      required this.ismiddleSensor,
      this.topSensorDepth,
      this.middleSensorDepth,
      this.bottomSensorDepth});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Get.width,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
          color: Color(0xfff2f2f2),
          borderRadius: BorderRadius.all(Radius.circular(12))),
      child: Column(
        children: [
          Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/dryIcon.png',
                      scale: 2,
                      color: MLColors.graphOrangeColor,
                    ),
                    // const SizedBox(
                    //   width: 2,
                    // ),
                    Flexible(child: Text("Dry".tr)),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/dryIcon.png',
                      scale: 2,
                      color: MLColors.graphyellowColor,
                    ),
                    // const SizedBox(
                    //   width: 2,
                    // ),
                    Flexible(child: Text("Irrigate".tr)),
                  ],
                ),
              ),

              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/goodIcon.png',
                      scale: 2,
                      color: MLColors.graphGreenColor,
                    ),
                    // const SizedBox(
                    //   width: 2,
                    // ),
                    Flexible(child: Text("Good".tr)),
                  ],
                ),
              ),
              // const SizedBox(
              //   width: 20,
              // ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/wetIcon.png',
                      color: MLColors.graphBlueColor,
                      scale: 2,
                    ),
                    // const SizedBox(
                    //   width: 5,
                    // ),
                    Flexible(child: Text("Wet".tr)),
                  ],
                ),
              ),
            ],
          ),
          const Divider(
            color: Colors.grey,
          ),
          Row(
            //  mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.commit,
                          color: Colors.blue,
                        ),
                        // const SizedBox(
                        //   width: 5,
                        // ),
                        Flexible(
                          child: Text(
                            'Top Sensor'.tr,
                            style: const TextStyle(fontSize: 12),
                          ),
                        )
                      ],
                    ),
                    Label(
                      label:
                          "${topSensorDepth?.split(".").first ?? ""} ″ ${'depth'.tr}",
                      fontSize: 10,
                    ),
                  ],
                ),
              ),
              if (ismiddleSensor)
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.commit,
                            color:
                                isBottomSensor ? Colors.black : Colors.yellow,
                          ),
                          // const SizedBox(
                          //   height: 5,
                          // ),
                          Flexible(
                            child: Text(
                              isBottomSensor
                                  ? 'Middle Sensor'.tr
                                  : 'Bottom Sensor'.tr,
                              style: const TextStyle(fontSize: 12),
                            ),
                          )
                        ],
                      ),
                      Label(
                        label:
                            "${middleSensorDepth?.split(".").first ?? ""} ″ ${'depth'.tr}",
                        fontSize: 10,
                      ),
                    ],
                  ),
                ),
              isBottomSensor
                  ? Expanded(
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.commit,
                                color: Colors.yellow,
                              ),
                              // const SizedBox(
                              //   width: 5,
                              // ),
                              Flexible(
                                child: Text(
                                  'Bottom Sensor'.tr,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                          Label(
                            label:
                                "${bottomSensorDepth?.split(".").first ?? ""} ″ ${'depth'.tr}",
                            fontSize: 10,
                          ),
                        ],
                      ),
                    )
                  : const SizedBox()
            ],
          ),
        ],
      ),
    );
  }
}
