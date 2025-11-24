// ignore_for_file: prefer_typing_uninitialized_variables

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/new_advisory/controller/advisory_details_controller.dart';
import 'package:meerolink/new_advisory/view/view_image_full_screen.dart';
import 'package:meerolink/new_advisory/widget/farmerResponseWidget.dart';
import 'package:meerolink/new_advisory/widget/s3LoadingWidget.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';

import '../widget/conversation_screen.dart';

class AdvisoryDetailsScreen extends StatefulWidget {
  const AdvisoryDetailsScreen({super.key, required this.id});
  final id;

  @override
  State<AdvisoryDetailsScreen> createState() => _AdvisoryDetailsScreenState();
}

class _AdvisoryDetailsScreenState extends State<AdvisoryDetailsScreen> {
  final _controller = Get.put(AdvisoryDetailsController());
  // final _advisoryController = Get.find<AdvisoryController>();

  final ScrollController _scrollController = ScrollController();
  final ScrollController _scrollController1 = ScrollController();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.advisoryDetailsInit();

      _controller.loadAdvisoryDetailData(widget.id);
    });

    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    _controller.audioDisposeMethod();

    _scrollController.dispose();
    _scrollController1.dispose();
  }

  final bool _isDetailsVisible = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: customAppBar('advisoryDetails'.tr),
        bottomNavigationBar: Obx(() =>
            _controller.isAdvisoryDetailsLoadingError.value == false &&
                    _controller.advisoryDetailsList.isNotEmpty &&
                    _controller.advisoryDetailsList[0].status == "Closed"
                ? SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 10),
                      child: MLButton(
                        onTap: () {
                          Get.dialog(
                            AlertDialog(
                              title: Text('Confirmation'.tr),
                              content: Text('archiveChat'.tr),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    _controller.archiveAdvisory(widget.id);
                                    Get.back();
                                  },
                                  child: Text('Yes'.tr),
                                ),
                                TextButton(
                                  onPressed: () {
                                    // Perform action when "No" is pressed
                                    Get.back(result: false);
                                  },
                                  child: Text('No'.tr),
                                ),
                              ],
                            ),
                          );
                          //api call
                        },
                        text: "archive".tr,
                      ),
                    ),
                  )
                : const SizedBox()),
        body: Obx(
          () => _controller.isAdvisoryDetailsLoading.value ||
                  _controller.advisoryDetailsList.isEmpty
              ? const Center(
                  child: LoadingBox(),
                )
              : _controller.isAdvisoryDetailsLoadingError.value
                  ? const NoDataFound()
                  : _controller.isAudioLoadingToS3.value
                      ? const S3UploadingWidget()
                      : Form(
                          // key: _controller.detailsKey,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            height: Get.height,
                            width: Get.width,
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  // const SizedBox(
                                  //   height: 20,
                                  // ),
                                  ListTile(
                                    title: Text(
                                      _controller
                                          .advisoryDetailsList[0].farmerName,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700),
                                    ),
                                    subtitle: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          _controller.advisoryDetailsList[0]
                                              .farmBlockName,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600),
                                        ),
                                        const Text(
                                          " / ",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16),
                                        ),
                                        Text(
                                          "${_controller.advisoryDetailsList[0].cropName ?? ""} - ${_controller.advisoryDetailsList[0].cropVarietyName ?? ""} ",
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  customeTextRow(
                                      title: 'ticketNumber'.tr,
                                      text: _controller
                                          .advisoryDetailsList[0].ticketNo),
                                  const SizedBox(
                                    height: 10,
                                  ),

                                  customeTextRow(
                                      title: 'advisoryDate'.tr,
                                      text: _controller.advisoryDetailsList[0]
                                          .advisoryDateLang),
                                  // const SizedBox(
                                  //   height: 10,
                                  // ),

                                  // if (_isDetailsVisible) ...[
                                  customeTextRow(
                                      title: 'cropStage'.tr,
                                      text: _controller
                                          .advisoryDetailsList[0].cropStage),
                                  // const SizedBox(
                                  //   height: 10,
                                  // ),
                                  customeTextRow(
                                      title: 'plantationDate'.tr,
                                      text: _controller.advisoryDetailsList[0]
                                          .dateOfPlantation),
                                  // const SizedBox(
                                  //   height: 10,
                                  // ),
                                  customeTextRow(
                                      title: 'plantationDistances'.tr,
                                      text: _controller.advisoryDetailsList[0]
                                          .plantingDistance),
                                  // const SizedBox(
                                  //   height: 10,
                                  // ),
                                  customeTextRow(
                                      title: 'noOFPlantsAcre'.tr,
                                      text: _controller.advisoryDetailsList[0]
                                          .noOfPlantsPerAcre),

                                  customeTextRow(
                                      title: 'canopyLevel'.tr,
                                      text: _controller
                                          .advisoryDetailsList[0].canopyLevel),
                                  customeTextRow(
                                      title: 'averagePlantHeight'.tr,
                                      text: _controller.advisoryDetailsList[0]
                                          .averagePlantHeight),
                                  customeTextRow(
                                      title: 'averagePlantDiameter'.tr,
                                      text: _controller.advisoryDetailsList[0]
                                          .averagePlantDiameter),
                                  // const SizedBox(
                                  //   height: 10,
                                  // ),
                                  customeTextRow(
                                      title: 'colorOfLeaves'.tr,
                                      text: _controller
                                          .advisoryDetailsList[0].leafColor),
                                  // const SizedBox(
                                  //   height: 10,
                                  // ),
                                  customeTextRow(
                                      title: 'noOfFruitesFromPlant'.tr,
                                      text: _controller.advisoryDetailsList[0]
                                          .noOfFruitsPerPlant),
                                  // const SizedBox(
                                  //   height: 10,
                                  // ),
                                  customeTextRow(
                                      title: 'stressCondition'.tr,
                                      text: _controller.advisoryDetailsList[0]
                                          .stressCondition),
                                  // const SizedBox(
                                  //   height: 10,
                                  // ),
                                  customeTextRow(
                                      title: 'stressLevel'.tr,
                                      text: _controller
                                          .advisoryDetailsList[0].stressLevel),
                                  // const SizedBox(
                                  //   height: 10,
                                  // ),
                                  customeTextRow(
                                      title: 'fruitQuality'.tr,
                                      text: _controller.advisoryDetailsList[0]
                                                  .fruitQuality ==
                                              '0'
                                          ? 'na'.tr
                                          : _controller.advisoryDetailsList[0]
                                              .fruitQuality),
                                  // const SizedBox(height: 10),
                                  customeTextRow(
                                      title: 'overAllPlantHealth'.tr,
                                      text: _controller.advisoryDetailsList[0]
                                          .overallPlantHealth),
                                  const SizedBox(height: 10),
                                  if (_controller.diseasList.isEmpty)
                                    customeTextRow(
                                        title: 'diseaseList'.tr,
                                        text: 'noDisease'.tr),

                                  if (_controller.diseasList.isNotEmpty) ...[
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Label(
                                        label: 'diseaseList'.tr,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    _controller.diseasList.isEmpty
                                        ? Label(
                                            label: 'noDisease'.tr,
                                          )
                                        : SizedBox(
                                            width: double.infinity,
                                            child: Column(
                                              children: [
                                                Scrollbar(
                                                  controller: _scrollController,
                                                  thumbVisibility: true,
                                                  thickness: 4,
                                                  // thickness: 8,
                                                  radius:
                                                      const Radius.circular(10),
                                                  trackVisibility: true,
                                                  interactive: true,

                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            bottom: 10),
                                                    child:
                                                        SingleChildScrollView(
                                                      controller:
                                                          _scrollController,
                                                      scrollDirection:
                                                          Axis.horizontal,
                                                      child: DataTable(
                                                        headingRowHeight: 40,
                                                        dataRowMaxHeight: 30,
                                                        dataRowMinHeight: 30,
                                                        columnSpacing:
                                                            20, // Adjust spacing
                                                        headingRowColor:
                                                            WidgetStateColor
                                                                .resolveWith(
                                                                    (states) =>
                                                                        Colors
                                                                            .grey
                                                                            .shade300),
                                                        border: TableBorder.all(
                                                            color: Colors
                                                                .black26), // Optional: Adds border to table
                                                        columns: [
                                                          DataColumn(
                                                            label: Text(
                                                              'diseaseName'.tr,
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                          ),
                                                          DataColumn(
                                                            label: Text(
                                                              'level'.tr,
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                          ),
                                                          DataColumn(
                                                            label: Text(
                                                              'productName'.tr,
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                          ),
                                                          DataColumn(
                                                            label: Text(
                                                              'dosage'.tr,
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                          ),
                                                          DataColumn(
                                                            label: Text(
                                                              'image'.tr,
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                          ),
                                                        ],
                                                        rows: _controller
                                                                .diseasList
                                                                .isNotEmpty
                                                            ? _controller
                                                                .diseasList
                                                                .map((disease) {
                                                                return DataRow(
                                                                    cells: [
                                                                      DataCell(Text(
                                                                          disease.diseaseName ??
                                                                              '')),
                                                                      DataCell(Text(
                                                                          disease.diseaseLevel ??
                                                                              '')),
                                                                      DataCell(Text(
                                                                          disease.productName ??
                                                                              '')),
                                                                      DataCell(Text(
                                                                          disease.dosage ??
                                                                              '')),
                                                                      DataCell(disease.filePath != null &&
                                                                              disease.filePath!.isNotEmpty
                                                                          ? InkWell(
                                                                              onTap: () {
                                                                                Get.to(() => ViewImageFullScreen(
                                                                                      url: '${disease.filePath!}',
                                                                                      tag: 'diseaseImage',
                                                                                      // imageUrl: disease.filePath!,
                                                                                    ));
                                                                              },
                                                                              child: Image.network(
                                                                                disease.filePath!,
                                                                                width: 50,
                                                                                height: 50,
                                                                                errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
                                                                              ),
                                                                            )
                                                                          : Text('noImage'.tr)),
                                                                    ]);
                                                              }).toList()
                                                            : [
                                                                DataRow(cells: [
                                                                  DataCell(Text(
                                                                      'noDisease'
                                                                          .tr)),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                  const DataCell(
                                                                      Text('')),
                                                                ])
                                                              ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                  ],
                                  SizedBox(
                                    height: 20,
                                  ),
                                  // Pest List
                                  if (_controller.pestList.isEmpty)
                                    customeTextRow(
                                        title: 'pestList'.tr,
                                        text: 'noPest'.tr),

                                  if (_controller.pestList.isNotEmpty) ...[
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Label(
                                        label: 'pestList'.tr,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    _controller.pestList.isEmpty
                                        ? Label(
                                            label: 'noPest'.tr,
                                          )
                                        : SizedBox(
                                            width: double.infinity,
                                            child: Column(
                                              children: [
                                                Scrollbar(
                                                  controller:
                                                      _scrollController1,
                                                  thumbVisibility: true,
                                                  thickness: 4,
                                                  radius:
                                                      const Radius.circular(10),
                                                  trackVisibility: true,
                                                  interactive: true,
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .only(
                                                        bottom:
                                                            10), // 5–10px gap
                                                    child:
                                                        SingleChildScrollView(
                                                      controller:
                                                          _scrollController1,
                                                      scrollDirection:
                                                          Axis.horizontal,
                                                      child: DataTable(
                                                        headingRowHeight: 40,
                                                        dataRowMaxHeight: 30,
                                                        dataRowMinHeight: 30,
                                                        columnSpacing: 20,
                                                        headingRowColor:
                                                            WidgetStateColor
                                                                .resolveWith(
                                                          (states) => Colors
                                                              .grey.shade300,
                                                        ),
                                                        border: TableBorder.all(
                                                            color:
                                                                Colors.black26),
                                                        columns: [
                                                          DataColumn(
                                                            label: Text(
                                                              'pestName'.tr,
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                          ),
                                                          DataColumn(
                                                            label: Text(
                                                              'level'.tr,
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                          ),
                                                          DataColumn(
                                                            label: Text(
                                                              'productName'.tr,
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                          ),
                                                          DataColumn(
                                                            label: Text(
                                                              'dosage'.tr,
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                          ),
                                                          DataColumn(
                                                            label: Text(
                                                              'image'.tr,
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold),
                                                            ),
                                                          ),
                                                        ],
                                                        rows:
                                                            _controller.pestList
                                                                    .isNotEmpty
                                                                ? _controller
                                                                    .pestList
                                                                    .map(
                                                                        (pest) {
                                                                    return DataRow(
                                                                        cells: [
                                                                          DataCell(Text(pest.pestName ??
                                                                              '')),
                                                                          DataCell(Text(pest.pestLevel ??
                                                                              '')),
                                                                          DataCell(Text(pest.productName ??
                                                                              '')),
                                                                          DataCell(Text(pest.dosage ??
                                                                              '')),
                                                                          DataCell(
                                                                            pest.filePath != null && pest.filePath!.isNotEmpty
                                                                                ? InkWell(
                                                                                    onTap: () {
                                                                                      Get.to(() => ViewImageFullScreen(
                                                                                            url: '${pest.filePath!}',
                                                                                            tag: 'pestImage',
                                                                                            // imageUrl: pest.filePath!,
                                                                                          ));
                                                                                    },
                                                                                    child: Image.network(
                                                                                      pest.filePath!,
                                                                                      width: 50,
                                                                                      height: 50,
                                                                                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
                                                                                    ),
                                                                                  )
                                                                                : Text('noImage'.tr),
                                                                          ),
                                                                        ]);
                                                                  }).toList()
                                                                : [
                                                                    const DataRow(
                                                                        cells: [
                                                                          DataCell(
                                                                              Text('No Pest')),
                                                                          DataCell(
                                                                              Text('')),
                                                                          DataCell(
                                                                              Text('')),
                                                                          DataCell(
                                                                              Text('')),
                                                                          DataCell(
                                                                              Text('')),
                                                                        ])
                                                                  ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                  ],
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (_controller
                                            .physiologicalDisorderList.isEmpty)
                                          customeTextRow(
                                              title: 'PhysiologicalDisorderList'
                                                  .tr,
                                              text: 'NoDisorder'.tr),
                                        // Pest List
                                        if (_controller
                                            .physiologicalDisorderList
                                            .isNotEmpty) ...[
                                          Align(
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                'PhysiologicalDisorderList'.tr,
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              )),
                                          SizedBox(
                                            height: 10,
                                          ),
                                          SizedBox(
                                            width: Get.width,
                                            child: DataTable(
                                              headingRowHeight: 40,
                                              dataRowMaxHeight: 30,
                                              dataRowMinHeight: 30,
                                              columnSpacing: 20,
                                              headingRowColor:
                                                  WidgetStateColor.resolveWith(
                                                (states) =>
                                                    Colors.grey.shade300,
                                              ),
                                              border: TableBorder.all(
                                                  color: Colors.black26),
                                              columns: [
                                                DataColumn(
                                                  label: Text(
                                                    'DisorderName'.tr,
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                                DataColumn(
                                                  label: Text(
                                                    'level'.tr,
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ],
                                              rows: [
                                                ..._controller
                                                    .physiologicalDisorderList
                                                    .map((disorder) {
                                                  return DataRow(
                                                    cells: [
                                                      DataCell(Text(disorder
                                                              .disorderName ??
                                                          '')),
                                                      DataCell(Text(disorder
                                                              .disorderLevel ??
                                                          '')),
                                                    ],
                                                  );
                                                }),
                                              ],
                                            ),
                                          )
                                        ],
                                        SizedBox(
                                          height: 15,
                                        ),
                                        if (_controller
                                            .nutrientDeficiencyList.isEmpty)
                                          customeTextRow(
                                              title:
                                                  'SoilNutrientDeficiencyList'
                                                      .tr,
                                              text: 'NoNutrientDeficiency'.tr),
                                        // SoilNutrientDeficiencyList
                                        if (_controller.nutrientDeficiencyList
                                            .isNotEmpty) ...[
                                          Align(
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                'SoilNutrientDeficiencyList'.tr,
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              )),
                                          SizedBox(
                                            height: 10,
                                          ),
                                          SizedBox(
                                            width: Get.width,
                                            child: DataTable(
                                              headingRowHeight: 40,
                                              dataRowMaxHeight: 30,
                                              dataRowMinHeight: 30,
                                              columnSpacing: 20,
                                              headingRowColor:
                                                  WidgetStateColor.resolveWith(
                                                (states) =>
                                                    Colors.grey.shade300,
                                              ),
                                              border: TableBorder.all(
                                                  color: Colors.black26),
                                              columns: [
                                                DataColumn(
                                                  label: Text(
                                                    'NutrientDeficiencyName'.tr,
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                                DataColumn(
                                                  label: Text(
                                                    'level'.tr,
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ],
                                              rows: [
                                                ..._controller
                                                    .nutrientDeficiencyList
                                                    .map((deficiency) {
                                                  return DataRow(
                                                    cells: [
                                                      DataCell(Text(deficiency
                                                              .nutrientName ??
                                                          '')),
                                                      DataCell(Text(deficiency
                                                              .nutrientLevel ??
                                                          '')),
                                                    ],
                                                  );
                                                }),
                                              ],
                                            ),
                                          ),
                                        ]
                                      ]),

                                  if (_controller
                                          .advisoryDetailsList[0].clusterName !=
                                      null)
                                    const SizedBox(
                                      height: 10,
                                    ),
                                  customeTextRow(
                                      title: 'clusterName'.tr,
                                      text: _controller
                                          .advisoryDetailsList[0].clusterName),
                                  _controller.advisoryDetailsList[0].remarks ==
                                              null ||
                                          _controller.advisoryDetailsList[0]
                                                  .remarks ==
                                              ''
                                      ? Row(
                                          children: [
                                            Expanded(
                                                child: Label(
                                              label: 'playRecording'.tr,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            )),
                                            Label(label: ' : '),
                                            Expanded(
                                              flex: 2,
                                              child: Align(
                                                alignment: Alignment.centerLeft,
                                                child: IconButton(
                                                    icon: _controller
                                                                .isAudioRecordingPlaying
                                                                .value ==
                                                            false
                                                        ? const Icon(
                                                            Icons.play_circle,
                                                            color: Colors.green,
                                                            size: 30)
                                                        : const Icon(
                                                            Icons.pause_circle,
                                                            color: Colors.green,
                                                            size: 30),
                                                    onPressed: () {
                                                      if (_controller
                                                          .isAudioRecordingPlaying
                                                          .value) {
                                                        _controller
                                                            .pauseAudioRecording();
                                                      } else {
                                                        _controller.playAudioRecording(
                                                            _controller
                                                                .advisoryDetailsList[
                                                                    0]
                                                                .audioFileName);
                                                      }
                                                    }),
                                              ),
                                            ),
                                          ],
                                        )
                                      : Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const SizedBox(
                                              height: 20,
                                            ),
                                            Align(
                                              alignment: Alignment.centerLeft,
                                              child: RichText(
                                                  text: TextSpan(children: [
                                                TextSpan(
                                                    text: '${'remarks'.tr} : ',
                                                    style: const TextStyle(
                                                      color: Colors.black,
                                                      // fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    )),
                                                TextSpan(
                                                    text:
                                                        '${_controller.advisoryDetailsList[0].remarks}',
                                                    style: const TextStyle(
                                                        color: Colors.black))
                                              ])),
                                            ),
                                          ],
                                        ),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  _controller.advisoryDetailsList[0].status ==
                                              "Viewed By Agronomist" ||
                                          _controller.advisoryDetailsList[0]
                                                  .status ==
                                              "Registered"
                                      ? customeTextRow(
                                          title: "Status".tr,
                                          text: _controller
                                              .advisoryDetailsList[0].status,
                                          isLast: true)
                                      : const SizedBox(),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  GridView.builder(
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount:
                                                3, // Adjust number of columns
                                            crossAxisSpacing: 5,
                                            mainAxisSpacing: 5),
                                    itemCount: _controller.imagesList.length,
                                    itemBuilder:
                                        (BuildContext context, int index) {
                                      return GestureDetector(
                                        onTap: () =>
                                            Get.to(() => ViewImageFullScreen(
                                                  tag:
                                                      'advisoryDetailsImage${_controller.imagesList[index]}',
                                                  url: _controller
                                                      .imagesList[index]
                                                      .photoFileName,
                                                  imageList:
                                                      _controller.imagesList,
                                                )),
                                        child: Image.network(
                                          _controller
                                              .imagesList[index].photoFileName,
                                          errorBuilder: (BuildContext context,
                                              Object error,
                                              StackTrace? stackTrace) {
                                            return const Center(
                                              child: Icon(
                                                Icons.error,
                                                color: Colors.red,
                                              ),
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(
                                    height: 15,
                                  ),
                                  _controller.responseList.isNotEmpty
                                      ? Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            Label(
                                              label: 'conversation'.tr,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            ListView.builder(
                                              physics:
                                                  const NeverScrollableScrollPhysics(),
                                              shrinkWrap: true,
                                              itemCount: _controller
                                                  .responseList.length,
                                              itemBuilder: (context, index) {
                                                var response = _controller
                                                    .responseList[index];
                                                if (response.audioFileName !=
                                                        null &&
                                                    response.audioFileName!
                                                        .isNotEmpty) {
                                                  return AudioMessageBubble(
                                                    senderType:
                                                        response.responseType,
                                                    response: response,
                                                    index: index,
                                                    // imageUrls:
                                                    //     response.responsePhotos,
                                                  );
                                                } else {
                                                  return MessageBubble(
                                                    senderType:
                                                        response.responseType,
                                                    message:
                                                        response.response ?? '',
                                                    response: response,
                                                    index: index,
                                                    // imageUrls:
                                                    //     response.responsePhotos,
                                                  );
                                                }
                                              },
                                            ),
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            _controller.advisoryDetailsList[0]
                                                            .status ==
                                                        "Response By Agronomist" ||
                                                    _controller
                                                            .advisoryDetailsList[
                                                                0]
                                                            .status ==
                                                        "Replied By Agronomist" ||
                                                    _controller
                                                            .advisoryDetailsList[
                                                                0]
                                                            .status ==
                                                        "Sent Back to Agronomist"
                                                ? Center(
                                                    child: MLButton(
                                                      onTap: () {
                                                        Get.to(() =>
                                                            FarmerResponse(
                                                              id: widget.id,
                                                            ));
                                                      },
                                                      text: 'createResponse'.tr,
                                                    ),
                                                  )
                                                : const SizedBox()
                                          ],
                                        )
                                      : const SizedBox()
                                ],
                              ),
                            ),
                          ),
                        ),
        ));
  }
}
