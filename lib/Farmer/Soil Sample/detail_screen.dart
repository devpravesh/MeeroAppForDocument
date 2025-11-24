import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';

import '../../Dashboard/controller/dashboardcontroller.dart';
import '../../FPO/Controller/fpoSoilSampleController.dart';
import '../../FPO/widgets/label.dart';
import '../../SoilTest/Controller/controller.dart';
import '../../utils/Packages/downloader.dart';
import '../../widgets/custom_widgets.dart';
import 'farmerSoilSampleController.dart';

class SoilSampleDetailPage extends StatefulWidget {
  final Map<String, dynamic>? sampleData;

  const SoilSampleDetailPage({super.key, this.sampleData});

  @override
  State<SoilSampleDetailPage> createState() => _SoilSampleDetailPageState();
}

class _SoilSampleDetailPageState extends State<SoilSampleDetailPage> {
  final ScrollController _scrollControllerHorizontal2 = ScrollController();
  final ScrollController _scrollController = ScrollController();

  final fcontroller =
      Get.put(FpoSoilSampleController()); //Get.find<FpoSoilSampleController>();
  final controller =
      Get.put(ViewSoilTestController()); //Get.find<ViewSoilTestController>();
  final fileExist = false.obs;
  final sampleData = <String, dynamic>{}.obs;
  final _formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    sampleData.value = widget.sampleData ?? {};
    fcontroller.selectedParameter.value = '';
    // fcontroller.parameterController.clear();
    checkFile();
  }

  void checkFile() async {
    downloadProgressInString('');
    fileExist(await checkFileExistOrNot(
        "SoilSampleTest${sampleData['soilSampleDetails']['id']}Report.pdf"));
  }

  List<String> parameterList = [
    'pH',
    'EC(mS/cm)',
    'Organic Carbon (OC)',
    'Nitrogen (N)',
    'Phosphorus (P)',
    'Potassium (K)',
    'Sulphur (S)',
    'Zinc (Zn)',
    'Iron (Fe)',
    'Boron (B)',
    'Manganese (Mn)',
    'Copper (Cu)',
    // 'Lime',
    // 'Gypsum'
  ];

  @override
  Widget build(BuildContext context) {
    // log("Sample Data: $sampleData");

    return Scaffold(
      appBar: customAppBar("SoilSampleDetail".tr),
      body: Obx(() {
        final data = sampleData;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("SoilSampleDetail".tr,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              customeTextRow(
                  title: "sampleId".tr,
                  text: "${data['soilSampleDetails']['id']}"),
              customeTextRow(
                  title: "name".tr,
                  text:
                      "${data['soilSampleDetails']['salutation']} ${data['soilSampleDetails']['firstName'].trim()} ${data['soilSampleDetails']['middleName'].trim()} ${data['soilSampleDetails']['lastName'].trim()}"),
              customeTextRow(
                  title: "farmBlockExtension".tr,
                  text: "${data['soilSampleDetails']['farmBlockExtension']}"),
              customeTextRow(
                  title: "cropName".tr,
                  text: "${data['soilSampleDetails']['cropName']}"),
              customeTextRow(
                  title: "sampleNumber".tr,
                  text: "${data['soilSampleDetails']['sampleNo']}"),
              customeTextRow(
                  title: "kitSampleNumber".tr,
                  text: "${data['soilSampleDetails']['kitSampleNo']}"),
              customeTextRow(
                  title: "sampleDate".tr,
                  text: "${data['soilSampleDetails']['sampleDate']}"),
              const SizedBox(height: 20),
              if (data["soilTestResult"].isNotEmpty) ...[
                Text("soilTestResults".tr,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                _buildDataTable(data["soilTestResult"]),
                const SizedBox(height: 20),
                Text("nutrientRecommendations".tr,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                _buildSimpleTable(data["nutrientRecommendation"]),
                const SizedBox(height: 20),
                Text("generalRecommendations".tr,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                _buildSimpleTable(data["generalRecommendation"]),
                const SizedBox(height: 20),
                // Text("fertilizerRecommendations".tr,
                //     style: const TextStyle(
                //         fontSize: 20, fontWeight: FontWeight.bold)),
                // _buildFertilizerTable(data["fertilizerRecommendation"]),
                // const SizedBox(height: 20),
              ],
              if (data["userRecommendation"] != null &&
                  data["userRecommendation"].isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("userRecommendations".tr,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    RawScrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      trackVisibility: true,
                      padding: const EdgeInsets.only(bottom: -10),
                      thickness: 4,
                      trackRadius: const Radius.circular(10),
                      thumbColor: knewTextColor,
                      trackColor: const Color.fromARGB(255, 216, 216, 216),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        controller: _scrollController,
                        child: _buildUserRecommendationsTable(
                            data["userRecommendation"]),
                      ),
                    )
                  ],
                ),
              const SizedBox(height: 20),
              if (['2', '10', '11', '12']
                  .contains(Get.find<DashboardController>().role))
                _buildAddRecommendationSection(data),

              // _buildAddRecommendationSection(data),
              const SizedBox(
                height: 50,
              ),
              if (sampleData["soilTestResult"].isNotEmpty)
                Obx(() {
                  return Center(
                      child: MLButton(
                    onTap: () async {
                      Get.find<DashboardController>().role == "7"
                          ? await Get.find<FarmerSoilSampleController>()
                              .getDownloadURLOfSample(
                                  sampleData['soilSampleDetails']['id'])
                          : await Get.find<FpoSoilSampleController>()
                              .getDownloadURLOfSample(
                                  sampleData['soilSampleDetails']['id']);
                    },
                    text: fileExist.value
                        ? "Open Report"
                        : downloadProgressInString.value.isNotEmpty &&
                                downloadProgressInString.value != "100%"
                            ? "Downloading... ${downloadProgressInString.value}"
                            : downloadProgressInString.value == "100%"
                                ? "Open Report"
                                : "Download Report",
                  ));
                }),
              const SizedBox(
                height: 20,
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildDataTable(List data) {
    return DataTable(
      columnSpacing: 8,
      horizontalMargin: 5,
      headingRowColor:
          WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
        return Colors.grey.shade300; // Background color for header row
      }),
      border: TableBorder.all(
        color: Colors.black26, // Border color
        width: 1, // Border width
      ),
      columns: [
        DataColumn(label: Text("parameter".tr)),
        DataColumn(label: Text("testValue".tr)),
        DataColumn(label: Text("rating".tr)),
      ],
      rows: data
          .map<DataRow>((result) => DataRow(
                cells: [
                  DataCell(Text(result["parameter"])),
                  DataCell(Text("${result["testValue"]} ${result["unit"]}")),
                  DataCell(SizedBox(
                    width: Get.width * 0.25,
                    child: Text(
                      result["rating"],
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  )),
                ],
              ))
          .toList(),
    );
  }

  Widget _buildSimpleTable(List data) {
    return SizedBox(
      width: Get.width,
      child: DataTable(
        horizontalMargin: 5,
        headingRowColor:
            WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          return Colors.grey.shade300; // Background color for header row
        }),
        border: TableBorder.all(
          color: Colors.black26, // Border color
          width: 1, // Border width
        ),
        columns: [
          DataColumn(label: Text("parameter".tr)),
          DataColumn(label: Text("recommendation".tr)),
        ],
        rows: data
            .map<DataRow>((item) => DataRow(cells: [
                  DataCell(Text(item["parameter"])),
                  DataCell(Text(item["recommendation"])),
                ]))
            .toList(),
      ),
    );
  }

  Widget _buildUserRecommendationsTable(List data) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        columnWidths: const {
          0: FixedColumnWidth(150),
          1: FixedColumnWidth(300),
          2: FixedColumnWidth(200),
          3: FixedColumnWidth(150),
        },
        border: TableBorder.all(color: Colors.black26, width: 1),
        children: [
          // Header row
          TableRow(
            decoration: BoxDecoration(color: Colors.grey.shade300),
            children: [
              _buildTableHeader("parameter".tr),
              _buildTableHeader("recommendation".tr),
              _buildTableHeader("recommendedBy".tr),
              _buildTableHeader("recommendationDate".tr),
            ],
          ),
          // Data rows
          ...data.map<TableRow>((rec) {
            return TableRow(
              children: [
                _buildTableCell(rec["parameter"] ?? ""),
                _buildTableCell(rec["recommendation"] ?? ""),
                _buildTableCell(rec["recommendationBy"] ?? ""),
                _buildTableCell(rec["recommendationDate"] ?? ""),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildTableCell(String text) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        softWrap: true,
        overflow: TextOverflow.visible,
      ),
    );
  }

  Widget _buildAddRecommendationSection(RxMap<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: MLColors.black.withOpacity(.1)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Form(
        key: _formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("addRecommendations".tr,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: parameterList.contains(fcontroller.selectedParameter.value)
                ? fcontroller.selectedParameter.value
                : null,
            items: parameterList
                .map((param) => DropdownMenuItem(
                      value: param,
                      child: Text(param),
                    ))
                .toList(),
            onChanged: (value) {
              fcontroller.selectedParameter.value = value ?? '';
            },
            decoration: InputDecoration(
              hintText: 'typingHint'.tr,
              label: Label(label: 'parameter'.tr),
              border: blueOutlineinputborder(),
            ),
          ),
          const SizedBox(height: 15),
          TextFormField(
            maxLines: 3,
            maxLength: 1000,
            controller: fcontroller.recommendationController,
            decoration: InputDecoration(
              hintText: 'typingHint'.tr,
              label: requiredField("recommendation"),
              border: blueOutlineinputborder(),
              counterText: '',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return "Recommendation is required";
              }
              if (value.length > 1000) {
                return "Recommendation cannot exceed 1000 characters";
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          Align(
              alignment: Alignment.center,
              child: Obx(() => fcontroller.isRecommendationLoading.value
                  ? const Center(child: CircularProgressIndicator())
                  : MLButton(
                      text: 'Submit'.tr,
                      color: kSecondaryColor,
                      onTap: () async {
                        if (_formKey.currentState?.validate() ?? false) {
                          await fcontroller
                              .storeSoilTestReportUserRecommendation(
                            soilSampleId: '${data['soilSampleDetails']['id']}',
                          );

                          fcontroller.selectedParameter.value = '';
                          fcontroller.recommendationController.clear();

                          final updatedData =
                              await controller.getSoilSampleDetails(
                                  '${data['soilSampleDetails']['id']}');
                          sampleData.value = updatedData;
                        }
                      },
                    ))),
        ]),
      ),
    );
  }
}
