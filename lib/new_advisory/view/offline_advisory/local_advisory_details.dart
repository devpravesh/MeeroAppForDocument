import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/new_advisory/controller/advisory_controller_farmer.dart';
import 'package:meerolink/new_advisory/controller/advisory_details_controller.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/utils.dart';
import 'package:path_provider/path_provider.dart';

import '../../../utils/constants.dart';

class AdvisoryDetailPage extends StatefulWidget {
  final Map<String, dynamic> formData;
  final int index;

  const AdvisoryDetailPage({
    super.key,
    required this.formData,
    required this.index,
  });

  @override
  State<AdvisoryDetailPage> createState() => _AdvisoryDetailPageState();
}

class _AdvisoryDetailPageState extends State<AdvisoryDetailPage> {
  final AdvisoryController _controller = Get.find<AdvisoryController>();
  final AdvisoryDetailsController _detailedcontroller =
      Get.isRegistered<AdvisoryDetailsController>()
          ? Get.find<AdvisoryDetailsController>()
          : Get.put(AdvisoryDetailsController());
  // Decode Base64 image to a file
  Future<File?> _decodeBase64ToFile(
      String? base64String, String fileName) async {
    if (base64String == null || base64String.isEmpty) return null;
    final directory = await getApplicationDocumentsDirectory();
    final filePath = '${directory.path}/$fileName';
    final bytes = base64Decode(base64String);
    return File(filePath)..writeAsBytesSync(bytes);
  }

  @override
  void initState() {
    super.initState();
    _detailedcontroller.audioPlayerOject = AudioPlayer();
  }

  @override
  void dispose() {
    _controller.clearVariablesOfSavedForm();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final form = widget.formData;
    logger.d(form);
    return Scaffold(
      appBar: customAppBar('advisoryDetails'.tr),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: SafeArea(
          child: Obx(() {
            if (_controller.uploadingSavedForms.value) {
              return const SizedBox(
                  height: 50,
                  child: Center(child: CircularProgressIndicator()));
            } else {
              return MLButton(
                text: 'Submit'.tr,
                onTap: () async {
                  try {
                    _controller.uploadingSavedForms.value = true;
                    bool hasInternet = await Utils.hasInternetConnection();
                    if (hasInternet) {
                      await _controller.uploadSavedForms(
                          data: form, index: widget.index);
                    } else {
                      logger.e("Please check your internet");
                      Fluttertoast.showToast(
                          msg: "Please check your internet".tr);
                    }
                  } catch (e) {
                    logger.e(e);
                    Fluttertoast.showToast(
                        msg: "An error occurred: ${e.toString()}".tr);
                  } finally {
                    _controller.uploadingSavedForms.value = false;
                  }
                },
              );
            }
          }),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailItem(
                'farmerAndFamblockName'.tr,
                // ignore: prefer_interpolation_to_compose_strings
                form['farmerName'] + ' - ' + form['farmBlockName']),
            // _buildDetailItem('Farm Block', form['farmBlockName']),
            Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(child: _buildDetailItem('Crop'.tr, form['cropName'])),
                const SizedBox(
                  width: 5,
                ),
                Expanded(
                    child: _buildDetailItem(
                        'Crop Variety:'.tr, form['cropVarietyName'])),
              ],
            ),

            _buildDetailItem('cropStage'.tr, form['cropStage']),
            _buildDetailItem('plantationDate'.tr, form['dateOfPlantation']),
            Row(
              children: [
                Expanded(
                    child: _buildDetailItem(
                        'plantationDistances'.tr, form['plantingDistance'])),
                const SizedBox(
                  width: 5,
                ),
                Expanded(
                    child: _buildDetailItem(
                        'noOFPlantsAcre'.tr, form['noOfPlantsPerAcre'])),
              ],
            ),
            Row(
              children: [
                Expanded(
                    child: _buildDetailItem(
                        'canopyLevel'.tr, form['canopyLevelName'])),
                const SizedBox(
                  width: 5,
                ),
                Expanded(
                  child: _buildDetailItem(
                      'averagePlantHeight'.tr, form['averagePlantHeight']),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                      'averagePlantDiameter'.tr, form['averagePlantDiameter']),
                ),
                const SizedBox(
                  width: 5,
                ),
                Expanded(
                    child: _buildDetailItem(
                        'noOfFruitesFromPlant'.tr, form['noOfFruitsPerPlant'])),
              ],
            ),
            Row(
              children: [
                Expanded(
                    child: _buildDetailItem(
                        'colorOfLeaves'.tr, form['leafColorName'])),
                const SizedBox(
                  width: 5,
                ),
                Expanded(
                    child: _buildDetailItem(
                        'stressCondition'.tr, form['stressConditionName'])),
              ],
            ),
            Row(
              children: [
                if (form['stressCondition'] != "None")
                  Expanded(
                      child: _buildDetailItem(
                          'stressLevel'.tr, form['stressLevelName'])),
                const SizedBox(
                  width: 5,
                ),
                if (form['clusterName'] != null &&
                    form['clusterName'].isNotEmpty)
                  Expanded(
                      child: _buildDetailItem(
                          'clusterName'.tr, form['clusterName'])),
              ],
            ),

            Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                      'overAllPlantHealth'.tr, form['overallPlantHealth']),
                ),
                const SizedBox(
                  width: 5,
                ),
                Expanded(
                    child: _buildDetailItem(
                        'fruitQuality'.tr, form['fruitQuality'])),
              ],
            ),
            if (jsonDecode(form['diseaseData']).isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: Label(
                  label: 'diseaseList'.tr,
                  fontWeight: FontWeight.bold,
                ),
              ),
            if (jsonDecode(form['diseaseData']).isEmpty)
              Row(
                children: [
                  Label(
                    label: "${'diseaseList'.tr} :",
                    fontWeight: FontWeight.bold,
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Align(
                      alignment: Alignment.center, child: Text('noDisease'.tr)),
                ],
              ),

            const SizedBox(height: 10),
            if (jsonDecode(form['diseaseData']).isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: DataTable(
                    headingRowHeight: 40,
                    dataRowMaxHeight: 30,
                    dataRowMinHeight: 30,
                    columnSpacing: 20, // Adjust spacing
                    headingRowColor: WidgetStateColor.resolveWith(
                        (states) => Colors.grey.shade300),
                    border: TableBorder.all(
                        color:
                            Colors.black26), // Optional: Adds border to table
                    columns: [
                      DataColumn(
                        label: Text(
                          'diseaseName'.tr,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'level'.tr,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                    rows:
                        jsonDecode(form['diseaseData']).map<DataRow>((disease) {
                      return DataRow(cells: [
                        DataCell(Text(disease['name'] ?? '')),
                        DataCell(Text(disease['level'] ?? '')),
                      ]);
                    }).toList()),
              ),
            const SizedBox(height: 10),
            if (jsonDecode(form['pestData']).isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: Label(
                  label: 'pestList'.tr,
                  fontWeight: FontWeight.bold,
                ),
              ),
            if (jsonDecode(form['pestData']).isEmpty)
              Row(
                children: [
                  Label(
                    label: "${'pestList'.tr} :",
                    fontWeight: FontWeight.bold,
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Align(alignment: Alignment.center, child: Text('noPest'.tr)),
                ],
              ),

            const SizedBox(height: 10),
            if (jsonDecode(form['pestData']).isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: DataTable(
                    headingRowHeight: 40,
                    dataRowMaxHeight: 30,
                    dataRowMinHeight: 30,
                    columnSpacing: 20, // Adjust spacing
                    headingRowColor: WidgetStateColor.resolveWith(
                        (states) => Colors.grey.shade300),
                    border: TableBorder.all(
                        color:
                            Colors.black26), // Optional: Adds border to table
                    columns: [
                      DataColumn(
                        label: Text(
                          'pestName'.tr,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'level'.tr,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                    rows: jsonDecode(form['pestData']).map<DataRow>((pest) {
                      return DataRow(cells: [
                        DataCell(Text(pest['name'] ?? '')),
                        DataCell(Text(pest['level'] ?? '')),
                      ]);
                    }).toList()),
              ),
            const SizedBox(height: 10),
            if (jsonDecode(form['physiologicalDisorderData']).isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: Label(
                  label: 'PhysiologicalDisorderList'.tr,
                  fontWeight: FontWeight.bold,
                ),
              ),
            if (jsonDecode(form['physiologicalDisorderData']).isEmpty)
              Row(
                children: [
                  Label(
                    label: "${'PhysiologicalDisorderList'.tr} :",
                    fontWeight: FontWeight.bold,
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Align(
                      alignment: Alignment.center,
                      child: Text('NoDisorder'.tr)),
                ],
              ),
            //   Align(alignment: Alignment.center, child: Text('NoDisorder'.tr))
            // else
            const SizedBox(height: 10),
            if (jsonDecode(form['physiologicalDisorderData']).isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: DataTable(
                    headingRowHeight: 40,
                    dataRowMaxHeight: 30,
                    dataRowMinHeight: 30,
                    columnSpacing: 20, // Adjust spacing
                    headingRowColor: WidgetStateColor.resolveWith(
                        (states) => Colors.grey.shade300),
                    border: TableBorder.all(
                        color:
                            Colors.black26), // Optional: Adds border to table
                    columns: [
                      DataColumn(
                        label: Text(
                          'DisorderName'.tr,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'level'.tr,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                    rows: jsonDecode(form['physiologicalDisorderData'])
                        .map<DataRow>((disease) {
                      return DataRow(cells: [
                        DataCell(Text(disease['name'] ?? '')),
                        DataCell(Text(disease['level'] ?? '')),
                      ]);
                    }).toList()),
              ),
            SizedBox(height: 10),
            if (jsonDecode(form['nutrientDeficiencyData']).isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: Label(
                  label: 'SoilNutrientDeficiencyList'.tr,
                  fontWeight: FontWeight.bold,
                ),
              ),
            if (jsonDecode(form['nutrientDeficiencyData']).isEmpty)
              Row(
                children: [
                  Label(
                    label: "${'SoilNutrientDeficiencyList'.tr} :",
                    fontWeight: FontWeight.bold,
                  ),
                  const SizedBox(
                    width: 10,
                  ),
                  Align(
                      alignment: Alignment.center,
                      child: Text('NoNutrientDeficiency'.tr)),
                ],
              ),
            const SizedBox(height: 10),

            if (jsonDecode(form['nutrientDeficiencyData']).isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: DataTable(
                    headingRowHeight: 40,
                    dataRowMaxHeight: 30,
                    dataRowMinHeight: 30,
                    columnSpacing: 20, // Adjust spacing
                    headingRowColor: WidgetStateColor.resolveWith(
                        (states) => Colors.grey.shade300),
                    border: TableBorder.all(
                        color:
                            Colors.black26), // Optional: Adds border to table
                    columns: [
                      DataColumn(
                        label: Text(
                          'SoilNutrientDeficiencyList'.tr,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'level'.tr,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                    rows: jsonDecode(form['nutrientDeficiencyData'])
                        .map<DataRow>((disease) {
                      return DataRow(cells: [
                        DataCell(Text(disease['name'] ?? '')),
                        DataCell(Text(disease['level'] ?? '')),
                      ]);
                    }).toList()),
              ),

            const SizedBox(height: 10),
            if (form['remarks'] != null && form['remarks'].isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: RichText(
                    text: TextSpan(children: [
                  TextSpan(
                      text: '${'remarks'.tr} : ',
                      style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          )),
                  TextSpan(
                      text: '${form['remarks']}',
                      style: const TextStyle(color: Colors.black))
                ])),
              ),
            // Text("Remark : ${form['remarks']}"),
            if ((form['remarks'] == null || form['remarks'].isEmpty) &&
                form['audioFile'] != null &&
                form['audioFile'].isNotEmpty)
              FutureBuilder<File?>(
                future: _decodeBase64ToFile(
                    form['audioFile'], form['audioFileName']),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done &&
                      snapshot.data != null) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Obx(() => Row(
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
                                        icon: _detailedcontroller
                                                    .isAudioRecordingPlaying
                                                    .value ==
                                                false
                                            ? const Icon(Icons.play_circle,
                                                color: Colors.green, size: 30)
                                            : const Icon(Icons.pause_circle,
                                                color: Colors.green, size: 30),
                                        onPressed: () {
                                          if (_detailedcontroller
                                              .isAudioRecordingPlaying.value) {
                                            _detailedcontroller
                                                .pauseAudioRecording();
                                          } else {
                                            _detailedcontroller
                                                .playAudioRecording(
                                                    snapshot.data!.path);
                                          }
                                        }

                                        //  playing == false
                                        //     ? playRecording
                                        //     : pauseRecording,
                                        ),
                                  ),
                                ),
                              ],
                            )),
                      ],
                    );
                  }
                  return const SizedBox();
                },
              ),
            const SizedBox(height: 10),
            // const Text('Images:',
            //     style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(6, (i) {
                  return FutureBuilder<File?>(
                    future: _decodeBase64ToFile(form['image${i + 1}'],
                        'image${i + 1}_${widget.index}.jpg'),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done &&
                          snapshot.data != null) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Image.file(snapshot.data!,
                              height: 150, fit: BoxFit.cover),
                        );
                      }
                      return const SizedBox();
                    },
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        initialValue: value ?? '',
        decoration: InputDecoration(
          isDense: true,
          label: SizedBox(
            height: 20,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          border: blueOutlineinputborder(),
          errorBorder: blueOutlineinputborder(),
          enabledBorder: blueOutlineinputborder(),
          focusedBorder: blueOutlineinputborder(),
          disabledBorder: blueOutlineinputborder(),
          focusedErrorBorder: blueOutlineinputborder(),
        ),
        readOnly: true,
      ),
    );
  }
}
