import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/horticulture_health_card/Views/soil_test_details.dart';
import 'package:meerolink/horticulture_health_card/controller.dart';
import 'package:meerolink/horticulture_health_card/widget/pdf_widget.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/utils.dart';
import 'package:meerolink/widgets/custom_widgets.dart';
import 'package:meerolink/widgets/image_on_map.dart';

class HealthCardDetails extends StatefulWidget {
  const HealthCardDetails({super.key});

  @override
  State<HealthCardDetails> createState() => _HealthCardDetailsState();
}

class _HealthCardDetailsState extends State<HealthCardDetails> {
  HealthCardController healthCardController = Get.find<HealthCardController>();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      healthCardController.getDetailsToViewHorticultureHealthCard(
        farmerId: Get.arguments['farmerId'],
        farmblockId: Get.arguments['farmBlockId'],
      );
    });
    super.initState();
  }

  Widget detailTable(List rows) {
    return Table(
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(),
      },
      border: TableBorder.all(color: Colors.grey.shade300),
      children: rows.map((row) {
        return TableRow(
          decoration: BoxDecoration(
            color: rows.indexOf(row).isOdd ? Colors.grey.shade50 : null,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "${row[0]}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: (row.length > 2 && row[2]?["orthomosaicButton"] == true)
                  ? InkWell(
                      onTap: () {
                        final details = row.length > 3 ? row[3] : {};
                        Get.to(() => ImageOnMap(
                              imageType: "orthomosaic",
                              clusterList: details["orthomosaicCluster"],
                              farmCoords: details["farmBlockCoordinates"],
                              networkImage: details["orthomosaicPath"],
                            ));
                      },
                      child: Text(
                        'View',
                        style: TextStyle(
                          color: kSecondaryColor,
                        ),
                        // icon: const Icon(Icons.map, color: Colors.green),
                        // label: const Text('Orthomosaic View'),
                      ),
                    )
                  : Text(
                      row[1] != null ? row[1].toString() : '',
                      style: const TextStyle(),
                    ),
            ),
          ],
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(""),
      bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Obx(
            () => healthCardController.isLoading.value
                ? SizedBox(
                    height: 50,
                    child: const Center(
                      child: CustomCircularProgressIndicator(),
                    ),
                  )
                : healthCardController.healthCardDetails.isEmpty
                    ? SizedBox()
                    : MLButton(
                        onTap: () async {
                          try {
                            await generatePdf(healthCardController);
                          } catch (e) {
                            DialogUtils.getwarningsnack(e.toString());
                          }
                        },
                        text: "Download Health Card",
                      ),
          )),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                "Digital Orchard Health Card".toUpperCase(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Obx(() {
              if (healthCardController.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              } else if (healthCardController.healthCardDetails.isEmpty) {
                return const Center(
                  child: Text('No health card details found.'),
                );
              }
              final details = healthCardController.healthCardDetails.first;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(left: 14.0, bottom: 8),
                    child: Text("Farmer Details",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14.0),
                    child: detailTable([
                      ["Farmer ID", details['farmerDisplayId']],
                      ["Farmer", details['farmerName']],
                      ["Village", details['villageName']],
                      ["Block", details['blockName']],
                      ["District", details['districtName']],
                      ["State", details['stateName']],
                      ["Mobile", details['mobile']],
                      ["Aadhar No", maskAadharNo(details['aadharNo'])]
                    ]),
                  ),
                  SizedBox(height: 10),
                  Padding(
                    padding:
                        const EdgeInsets.only(left: 14.0, bottom: 8, top: 8),
                    child: Text("Farm Block Details",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14.0),
                    child: detailTable([
                      ["Orchard ID", details['farmBlockDisplayId']],
                      ["Crop", details['cropName']],
                      ["Variety", details['cropVarietyName']],
                      ["Soil Type", details['soilType']],
                      ["Area", details['fbArea']],
                      ["Latitude", details['latitude']],
                      ["Longitude", details['longitude']],
                      // [
                      //   "Plant Count",
                      //   formatIndianNumber(details['plantCount']).toString()
                      // ],
                      ["Tree Age", details['plantAge']],
                    ]),
                  ),
                  SizedBox(height: 10),
                  Padding(
                    padding:
                        const EdgeInsets.only(left: 14.0, bottom: 8, top: 8),
                    child: Text("Plant Health and Survey Details",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14.0),
                    child: detailTable([
                      ["Date of mapping/survey", details['mappingDateLang']],
                      [
                        "Total no. of tree(s)",
                        formatIndianNumber(details['totalTrees'].toString())
                      ],
                      // ["Instrument used", details['instrumentUsed']],
                      [
                        "Orthomosaic",
                        details['healthyPlants'],
                        {"orthomosaicButton": true},
                        details
                      ],
                      [
                        "No. of healthy tree(s)",
                        details['healthyTrees'],
                      ],
                      // ["No. of weak trees", details['weakTrees']],
                      [
                        "No. of pest infected tree(S)",
                        details['pestInfectedTrees']
                      ],
                      [
                        "No. of nutrient deficient tree(s)",
                        details['nutrientDeficientTrees']
                      ],
                      [
                        "No. of wilt affected tree(s)",
                        details['wiltAffectedTrees']
                      ],
                      ["Average yield", details['averageYeild']],
                      // [
                      //   "Location of affected plants",
                      //   details['affectedLocation'],
                      // ],
                      [
                        "Orchard health score",
                        details['orchardHealthScore'],
                      ],
                    ]),
                  ),
                  SizedBox(height: 10),
                  healthCardController.isSoilTestsLoading.value
                      ? Center(
                          child: CustomCircularProgressIndicator(),
                        )
                      : SoilTestDetailsWidgetForHealthCard(
                          sampleDataState:
                              healthCardController.soilSampleDetails[0],
                        ),
                  RecommendationsTable(),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class RecommendationsTable extends StatefulWidget {
  const RecommendationsTable({super.key});

  @override
  State<RecommendationsTable> createState() => _RecommendationsTableState();
}

class _RecommendationsTableState extends State<RecommendationsTable> {
  final HealthCardController healthCardController =
      Get.find<HealthCardController>();

  final Map<int, TextEditingController> _detailsCtrls = {};
  final Map<int, TextEditingController> _remarksCtrls = {};

  @override
  void dispose() {
    for (final c in _detailsCtrls.values) {
      c.dispose();
    }
    for (final c in _remarksCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // ✅ Safely check if data is available
    if (healthCardController.healthCardDetails.isEmpty ||
        healthCardController.healthCardDetails[0]["recommendations"] == null) {
      return const Center(child: Text("No recommendations available"));
    }

    final List<dynamic> recommendations =
        healthCardController.healthCardDetails[0]["recommendations"];

    final List<String> particulars = recommendations
        .map<String>((rec) => rec["particulars"] as String)
        .toList();

    final List<String> details =
        recommendations.map<String>((rec) => rec["details"] as String).toList();

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              'Recommendations',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),

          // Horizontal scroll for small screens
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: Get.width),
              child: Table(
                columnWidths: const {
                  0: FlexColumnWidth(1.5),
                  1: FlexColumnWidth(3),
                },
                border: TableBorder.all(
                  color: Colors.grey.shade400,
                  width: 1,
                ),
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  _headerRow(theme),
                  ...List.generate(particulars.length,
                      (i) => _dataRow(i, particulars[i], details[i])),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  TableRow _headerRow(ThemeData theme) {
    Widget cell(String text) => Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          color: Colors.green[700],
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        );

    return TableRow(
      children: [
        cell('Particulars'),
        cell('Details'),
      ],
    );
  }

  TableRow _dataRow(int index, String particular, String detail) {
    _detailsCtrls.putIfAbsent(index, () => TextEditingController(text: detail));
    _remarksCtrls.putIfAbsent(index, () => TextEditingController());

    Widget readonlyCell(String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          child: Text(text),
        );

    return TableRow(
      decoration: BoxDecoration(
        color: index.isOdd ? Colors.grey.shade50 : null,
      ),
      children: [
        readonlyCell(particular),
        readonlyCell(detail),
      ],
    );
  }
}
