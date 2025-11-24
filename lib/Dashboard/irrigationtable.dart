// ignore_for_file: prefer_typing_uninitialized_variables, must_be_immutable

import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';
import 'package:timeline_tile/timeline_tile.dart';

class IrrigationCard extends StatelessWidget {
  IrrigationCard({super.key, required this.irridationdata});
  final irridationdata;

  final formatter = NumberFormat('#,##,##,##,###');
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            if (irridationdata.length > 1)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  "IrrigationsAndObservations".tr,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            IrrigationAndObservation(
              irrigationObservationData: irridationdata,
            )
          ],
        ),
      ],
    );
  }
}

class IrrigationAndObservation extends StatelessWidget {
  IrrigationAndObservation({super.key, this.irrigationObservationData});
  var irrigationObservationData;
  @override
  Widget build(BuildContext context) {
    return irrigationObservationData.isEmpty
        ? const SizedBox()
        : ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: irrigationObservationData.length,
            itemBuilder: (context, index) => TimelineTile(
                afterLineStyle: LineStyle(color: Colors.grey.shade300),
                beforeLineStyle: LineStyle(color: Colors.grey.shade300),
                hasIndicator: true,
                indicatorStyle: IndicatorStyle(
                  width: 30,
                  height: 30,
                  color: Colors.grey.shade300,
                  iconStyle: irrigationObservationData[index].recordType ==
                              'Observation' &&
                          irrigationObservationData[index].conversation == null
                      ? IconStyle(
                          iconData: Icons.search, color: Colors.red.shade300)
                      : irrigationObservationData[index].recordType ==
                              'Observation'
                          ? IconStyle(
                              iconData: Icons.chat,
                              color: Colors.green.shade500)
                          : irrigationObservationData[index].recordType ==
                                      "Irrigation" &&
                                  irrigationObservationData[index]
                                          .irrigationSystemName ==
                                      "Rain"
                              ? IconStyle(
                                  iconData: Icons.cloudy_snowing,
                                  color: Colors.blue.shade500)
                              : IconStyle(
                                  iconData: Icons.water_drop_outlined,
                                  color: MLColors.newBlueColor),
                ),
                // startChild: Text("24th"),
                endChild: irrigationObservationData[index].recordType ==
                            'Observation' &&
                        irrigationObservationData[index].conversation == null
                    ? ObservationWidget(
                        observationData: irrigationObservationData[index],
                      )
                    : irrigationObservationData[index].recordType ==
                            'Observation'
                        ? ConversationWidget(
                            conversationData: irrigationObservationData[index],
                          )
                        : irrigationObservationData[index].recordType ==
                                    "Irrigation" &&
                                irrigationObservationData[index]
                                        .irrigationSystemName ==
                                    "Rain"
                            ? RainFallWidget(
                                rainfallData: irrigationObservationData[index],
                              )
                            : IrrigationWidget(
                                irrigationData:
                                    irrigationObservationData[index],
                              )));
  }
}

class IrrigationWidget extends StatelessWidget {
  IrrigationWidget({super.key, this.irrigationData});
  var irrigationData;
  final formatter = NumberFormat('#,##,##,##,###');
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.only(left: 5, bottom: 10),
      decoration: BoxDecoration(
          color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Label(
                label: 'Irrigation'.tr,
                color: MLColors.newBlueColor,
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
              Expanded(
                  child: Align(
                      alignment: Alignment.centerRight,
                      child: Label(
                        label: irrigationData.irrigationDateLang,
                        color: MLColors.newBlueColor,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      )))
            ],
          ),
          const SizedBox(
            height: 15,
          ),
          customeTextRow(
              title: 'TIME'.tr,
              text: irrigationData.toTimeActual != null &&
                      irrigationData.toTimeActual.isNotEmpty
                  ? '${DateFormat('hh:mm aa').format(DateTime.parse(irrigationData.fromTime)).toString()} - ${DateFormat('hh:mm aa').format(DateTime.parse(irrigationData.toTimeActual)).toString()}'
                  : DateFormat('hh:mm aa')
                      .format(DateTime.parse(irrigationData.fromTime))
                      .toString()),
          customeTextRow(title: 'Type'.tr, text: '${irrigationData.type}'),
          if (irrigationData.quantity != null)
            customeTextRow(
                title: 'Quantity'.tr,
                text: '${formatter.format(irrigationData.quantity)} L',
                isLast: true)
        ],
      ),
    );
  }
}

class RainFallWidget extends StatelessWidget {
  RainFallWidget({super.key, this.rainfallData});
  var rainfallData;

  getRainDuration(String startTime, String endTime) {
    DateTime fromTime = DateTime.parse(startTime);

    DateTime toTime = DateTime.parse(endTime);

    // Calculate the difference between fromTime and toTime
    Duration difference = toTime.difference(fromTime);

    // Get the total rain time in hours and minutes
    int hours = difference.inHours;
    int minutes = difference.inMinutes.remainder(60);
    // print('Total rain time: $hours hours and $minutes minutes');
    return "${hours.toString().padLeft(2, "0")}:${minutes.toString().padLeft(2, "0")} Hrs Of Rain";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.only(left: 5, bottom: 10),
      decoration: BoxDecoration(
          color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Label(
                label: 'Rainfall'.tr,
                color: Colors.blue.shade400,
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
              Expanded(
                  child: Align(
                      alignment: Alignment.centerRight,
                      child: Label(
                        label: rainfallData.irrigationDateLang,
                        color: Colors.blue.shade400,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      )))
            ],
          ),
          const SizedBox(
            height: 15,
          ),
          customeTextRow(
            title: 'TIME'.tr,
            text:
                '${DateFormat('hh:mm aa').format(DateTime.parse(rainfallData.fromTime)).toString()} - ${DateFormat('hh:mm aa').format(DateTime.parse(rainfallData.toTime)).toString()}',
          ),
          customeTextRow(
              title: 'Rainfall_duration'.tr,
              text: getRainDuration(rainfallData.fromTime, rainfallData.toTime)
              //'${DateFormat('hh:mm aa').format(DateTime.parse(irrigationData.fromTime)).toString()}-${DateFormat('hh:mm aa').format(DateTime.parse(irrigationData.toTime)).toString()}'

              ),
          customeTextRow(
              title: 'Rainfall_received'.tr,
              text: '${rainfallData.quantity} ${'mm'.tr} ',
              isLast: true)
        ],
      ),
    );
  }
}

class ConversationWidget extends StatelessWidget {
  ConversationWidget({super.key, this.conversationData});
  var conversationData;

  @override
  Widget build(BuildContext context) {
    debugPrint(
        'middle sensor status is ${conversationData.middleSensorStatus}');
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.only(left: 5, bottom: 10),
      decoration: BoxDecoration(
          color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Label(
                label: 'Conversation'.tr,
                color: Colors.green,
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
              Expanded(
                  child: Align(
                      alignment: Alignment.centerRight,
                      child: Label(
                        label: conversationData.observationDateLang,
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      )))
            ],
          ),
          const SizedBox(
            height: 15,
          ),
          customeTextRow(
            title: 'Observation'.tr,
            text: conversationData.observation,
          ),
          customeTextRow(
            title: 'Conversation'.tr,
            text: conversationData.conversation,
          ),
          Align(
              alignment: Alignment.centerLeft,
              child: Label(
                label: 'Sensors_status'.tr,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              )),
          Row(
            children: [
              Expanded(
                  child: Icon(
                Icons.commit,
                color: conversationData.topSensorStatus == 'Dry'
                    ? MLColors.graphOrangeColor
                    : conversationData.topSensorStatus == "Irrigate"
                        ? MLColors.graphyellowColor
                        : conversationData.topSensorStatus == 'Good'
                            ? MLColors.graphGreenColor
                            : MLColors.graphBlueColor,
              )),
              if (conversationData.middleSensorStatus != '')
                Expanded(
                    child: Icon(
                  Icons.commit,
                  color: conversationData.middleSensorStatus == 'Dry'
                      ? MLColors.graphOrangeColor
                      : conversationData.middleSensorStatus == "Irrigate"
                          ? MLColors.graphyellowColor
                          : conversationData.middleSensorStatus == 'Good'
                              ? MLColors.graphGreenColor
                              : MLColors.graphBlueColor,
                )),
              Expanded(
                  child: Icon(Icons.commit,
                      color: conversationData.bottomSensorStatus == 'Dry'
                          ? MLColors.graphOrangeColor
                          : conversationData.bottomSensorStatus == "Irrigate"
                              ? MLColors.graphyellowColor
                              : conversationData.bottomSensorStatus == 'Good'
                                  ? MLColors.graphGreenColor
                                  : MLColors.graphBlueColor)),
            ],
          ),
          Row(
            children: [
              Expanded(
                  child: Align(
                      alignment: Alignment.center,
                      child: Label(
                        label: 'Top_sensor'.tr,
                        fontSize: 14,
                      ))),
              if (conversationData.middleSensorStatus != '')
                Expanded(
                    child: Align(
                  alignment: Alignment.center,
                  child: Label(
                    label: 'Middle_sensor'.tr,
                    textAlign: TextAlign.center,
                    fontSize: 14,
                  ),
                )),
              Expanded(
                  child: Align(
                alignment: Alignment.center,
                child: Label(
                  label: 'Bottom_sensor'.tr,
                  textAlign: TextAlign.center,
                  fontSize: 14,
                ),
              )),
            ],
          ),
        ],
      ),
    );
  }
}

class ObservationWidget extends StatelessWidget {
  ObservationWidget({super.key, this.observationData});
  var observationData;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.only(left: 5, bottom: 10),
      decoration: BoxDecoration(
          color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Label(
                label: 'Observation'.tr,
                color: Colors.red.shade300,
                fontWeight: FontWeight.w500,
                fontSize: 16,
              ),
              Expanded(
                  child: Align(
                      alignment: Alignment.centerRight,
                      child: Label(
                        label: observationData.observationDateLang,
                        color: Colors.red.shade300,
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                      )))
            ],
          ),
          const SizedBox(
            height: 15,
          ),
          customeTextRow(
            title: 'Observation'.tr,
            text: observationData.observation,
          ),
          Align(
              alignment: Alignment.centerLeft,
              child: Label(
                label: 'Sensors_status'.tr,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              )),
          Row(
            children: [
              Expanded(
                  child: Icon(
                Icons.commit,
                color: observationData.topSensorStatus == 'Dry'
                    ? MLColors.graphOrangeColor
                    : observationData.topSensorStatus == "Irrigate"
                        ? MLColors.graphyellowColor
                        : observationData.topSensorStatus == 'Good'
                            ? MLColors.graphGreenColor
                            : MLColors.graphBlueColor,
              )),
              if (observationData.middleSensorStatus != '')
                Expanded(
                    child: Icon(
                  Icons.commit,
                  color: observationData.middleSensorStatus == 'Dry'
                      ? MLColors.graphOrangeColor
                      : observationData.middleSensorStatus == "Irrigate"
                          ? MLColors.graphyellowColor
                          : observationData.middleSensorStatus == 'Good'
                              ? MLColors.graphGreenColor
                              : MLColors.graphBlueColor,
                )),
              Expanded(
                  child: Icon(Icons.commit,
                      color: observationData.bottomSensorStatus == 'Dry'
                          ? MLColors.graphOrangeColor
                          : observationData.bottomSensorStatus == "Irrigate"
                              ? MLColors.graphyellowColor
                              : observationData.bottomSensorStatus == 'Good'
                                  ? MLColors.graphGreenColor
                                  : MLColors.graphBlueColor)),
            ],
          ),
          Row(
            children: [
              Expanded(
                  child: Align(
                      alignment: Alignment.center,
                      child: Label(
                        label: 'Top_sensor'.tr,
                        fontSize: 14,
                      ))),
              if (observationData.middleSensorStatus != '')
                Expanded(
                    child: Align(
                  alignment: Alignment.center,
                  child: Label(
                    label: 'Middle_sensor'.tr,
                    textAlign: TextAlign.center,
                    fontSize: 14,
                  ),
                )),
              Expanded(
                  child: Align(
                alignment: Alignment.center,
                child: Label(
                  label: 'Bottom_sensor'.tr,
                  textAlign: TextAlign.center,
                  fontSize: 14,
                ),
              )),
            ],
          ),
        ],
      ),
    );
  }
}
