import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SoilTestDetailsWidgetForHealthCard extends StatelessWidget {
  const SoilTestDetailsWidgetForHealthCard({super.key, this.sampleDataState});
  final Map<String, dynamic>? sampleDataState;

  @override
  Widget build(BuildContext context) {
    if (sampleDataState == null || sampleDataState!.isEmpty) {
      return const Center(
        child: SizedBox(),
      );
    }
    final padding = const EdgeInsets.only(bottom: 8);
    final data = sampleDataState!;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (data["soilTestResult"].isNotEmpty)
            Padding(
              padding: padding,
              child: const Text("Soil Test Results",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
          if (data["soilTestResult"].isNotEmpty) _buildSoilTestResultsTable(),
          const SizedBox(height: 20),
          if (data["soilTestResult"].isNotEmpty)
            Padding(
              padding: padding,
              child: const Text("Nutrient Recommendations",
                  style: TextStyle(
                    fontSize: 20,
                  )),
            ),
          if (data["soilTestResult"].isNotEmpty)
            _buildSimpleTable(data["nutrientRecommendation"]),
          const SizedBox(height: 20),
          if (data["soilTestResult"].isNotEmpty)
            Padding(
              padding: padding,
              child: const Text("General Recommendations",
                  style: TextStyle(
                    fontSize: 20,
                  )),
            ),
          if (data["soilTestResult"].isNotEmpty)
            _buildSimpleTable(data["generalRecommendation"]),
          // const SizedBox(height: 20),
          // if (data["soilTestResult"].isNotEmpty)
          //   const Text("Fertilizer Recommendations",
          //       style:
          //           TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          // if (data["soilTestResult"].isNotEmpty) _buildFertilizerTable(),
          // const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSoilTestResultsTable() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LayoutBuilder(builder: (context, constraints) {
        return ConstrainedBox(
          constraints: BoxConstraints(
              maxWidth: constraints.maxWidth, maxHeight: constraints.maxHeight),
          child: DataTable(
            columnSpacing: 8,
            horizontalMargin: 5,
            headingRowColor: WidgetStateProperty.resolveWith<Color>(
                (Set<WidgetState> states) {
              return Colors.green.shade700; // Background color for header row
            }),
            border: TableBorder.all(
              color: Colors.black26, // Border color
              width: 1, // Border width
            ),
            columns: const [
              DataColumn(
                  label: Text(
                "Parameter",
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              )),
              DataColumn(
                  label: Text(
                "Test Value",
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              )),
              DataColumn(
                  label: Text(
                "Rating",
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              )),
            ],
            rows: sampleDataState!["soilTestResult"]
                .map<DataRow>((result) => DataRow(cells: [
                      DataCell(Text(result["parameter"])),
                      DataCell(
                          Text("${result["testValue"]} ${result["unit"]}")),
                      DataCell(SizedBox(
                        width: Get.width * 0.25,
                        child: Text(result["rating"], maxLines: 2),
                      )),
                    ]))
                .toList(),
          ),
        );
      }),
    );
  }

  Widget _buildSimpleTable(List dataList) {
    return SizedBox(
      width: Get.width,
      child: DataTable(
        horizontalMargin: 5,
        headingRowColor:
            WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
          return Colors.green.shade700; // Background color for header row
        }),
        border: TableBorder.all(
          color: Colors.black26, // Border color
          width: 1, // Border width
        ),
        columns: const [
          DataColumn(
              label: Text(
            "Parameter",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          )),
          DataColumn(
              label: Text(
            "Recommendation",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          )),
        ],
        rows: dataList
            .map<DataRow>((item) => DataRow(cells: [
                  DataCell(Text(item["parameter"])),
                  DataCell(Text(item["recommendation"])),
                ]))
            .toList(),
      ),
    );
  }
}
