import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// ignore: library_prefixes
import 'package:flutter/services.dart' as rootBundle;
import 'package:get/get.dart';
import 'package:meerolink/horticulture_health_card/controller.dart';
import 'package:meerolink/utils/Packages/pdfviewer.dart';
import 'package:meerolink/widgets/custom_widgets.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

PdfColor tableBorder = PdfColor.fromInt(0xFF0073A8);
PdfColor tableHeader = PdfColor.fromInt(0xFFD9EAF2);

pw.Widget pdfdetailTable(List rows, {double fontSize = 6}) {
  return pw.Padding(
      padding: pw.EdgeInsets.all(4.0),
      child: pw.Table(
        columnWidths: const {
          0: pw.FlexColumnWidth(), // first col takes 1 part
          1: pw.FlexColumnWidth(), // second col takes 2 parts
        },
        border: pw.TableBorder.all(color: tableBorder),
        children: rows.asMap().entries.map((entry) {
          final index = entry.key;
          final row = entry.value;

          return pw.TableRow(
            decoration: pw.BoxDecoration(
              color: index.isOdd ? tableHeader : null, // alternate row color
            ),
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.all(4.0), // reduced padding
                child: pw.Text(
                  "${row[0]}",
                  style: pw.TextStyle(
                    // fontWeight: pw.FontWeight.bold,
                    fontSize: fontSize,
                  ),
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(4.0),
                child: pw.Text(
                  row[1] != null ? row[1].toString() : '',
                  style: pw.TextStyle(fontSize: fontSize),
                ),
              ),
            ],
          );
        }).toList(),
      ));
}

pw.Widget buildHeader(
    {Uint8List? leftLogo,
    Uint8List? rightLogo,
    // required pw.Font hindiFont,
    pw.Widget? headerText,
    Uint8List? hindiText}) {
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.center,
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      // Left Logo
      if (leftLogo != null)
        pw.Container(
          height: 50,
          width: 50,
          child: pw.Image(pw.MemoryImage(leftLogo), fit: pw.BoxFit.contain),
        ),
      pw.Padding(
          padding: pw.EdgeInsets.symmetric(horizontal: 8),
          child: pw.Expanded(
            child: pw.Container(
                padding: const pw.EdgeInsets.all(8),
                color: PdfColor.fromHex("#858e62"), // Adjust your color
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: [
                          pw.Image(
                            pw.MemoryImage(hindiText!),
                            height: 16,
                          ),
                        ]),
                    pw.Text(
                      "ICAR - Central Institute for Subtropical Horticulture, Lucknow",
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                )),
          )),

      // Right Logo
      if (rightLogo != null)
        pw.Container(
          height: 50,
          width: 50,
          child: pw.Image(pw.MemoryImage(rightLogo), fit: pw.BoxFit.contain),
        ),
    ],
  );
}

Future<void> generatePdf(HealthCardController healthCardController) async {
  final details = healthCardController.healthCardDetails.first;
  var soildata = healthCardController.soilSampleDetails[0]['soilTestResult'];

  // logger.d(soildata);
  final pdf = pw.Document();
  PdfColor sectionHeading = PdfColor.fromInt(0xFFE6B97A);
  // final hindiFont = pw.Font.ttf(
  //   await rootBundle.rootBundle.load("assets/fonts/Akshar-Unicode.ttf"),
  // );

  // Load logo images before building the PDF
  var orthomosaic;
  final response = await http.get(Uri.parse(
    'https://spectralimaging.s3.ap-south-1.amazonaws.com/orthomosaic/${details['farmerDisplayId'].toString().split("/").last}/orthomosaic.jpg',
  ));

  if (response.statusCode == 200) {
    orthomosaic = response.bodyBytes; // Uint8List
  }

  final drone =
      (await rootBundle.rootBundle.load('assets/images/flyingdrone.png'))
          .buffer
          .asUint8List();
  final mangotree1 =
      (await rootBundle.rootBundle.load('assets/images/mango-tree.jpg'))
          .buffer
          .asUint8List();
  final mangotree =
      (await rootBundle.rootBundle.load('assets/images/mango_tree.jpg'))
          .buffer
          .asUint8List();
  final leftLogoBytes =
      (await rootBundle.rootBundle.load('assets/icons/icarlogo.png'))
          .buffer
          .asUint8List();
  final rightLogoBytes =
      (await rootBundle.rootBundle.load('assets/icons/cish.png'))
          .buffer
          .asUint8List();
  final svgRaw =
      await rootBundle.rootBundle.loadString('assets/icons/meerolabs_logo.svg');
  final hindiText =
      (await rootBundle.rootBundle.load('assets/images/hindiText.png'))
          .buffer
          .asUint8List();
  final notoSans = pw.Font.ttf(
    await rootBundle.rootBundle
        .load("assets/fonts/NotoSansDevanagari-Regular.ttf"),
  );
  // final imgBytes = await renderHeaderAsImage();

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      mainAxisAlignment: pw.MainAxisAlignment.start,
      build: (pw.Context context) => [
        // Header
        buildHeader(
          // hindiFont: hindiFont,
          leftLogo: leftLogoBytes,
          rightLogo: rightLogoBytes,
          // headerText: pw.Image(pw.MemoryImage(imgBytes)),
          hindiText: hindiText,
        ),
        pw.Divider(thickness: 1, color: PdfColor.fromInt(0xFF000000)),
        pw.SizedBox(height: 10),

        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.SvgImage(
            svg: svgRaw, // raw string of the SVG
            width: 50,
            height: 50,
          ),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: sectionHeading,
            ),
            child: pw.Text(
              "DIGITAL ORCHARD HEALTH CARD",
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SvgImage(
            svg: svgRaw, // raw string of the SVG
            width: 50,
            height: 50,
          ),
        ]),
        pw.SizedBox(height: 20),
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Expanded(
              child: pdfdetailTable([
            ["Farmer ID", details['farmerDisplayId']],
            ["Name", details['farmerName']],
            ["Village", details['villageName']],
            ["Block", details['blockName']],
            ["District", details['districtName']],
            ["State", details['stateName']],
            ["Mobile", details['mobile']],
            // ["Aadhar No", maskAadharNo(details['aadharNo'])]
          ])),
          pw.Expanded(
            child: pdfdetailTable([
              ["Orchard ID", details['farmBlockDisplayId']],
              ["Crop", details['cropName']],
              ["Variety", details['cropVarietyName']],
              [
                "Location of orchard",
                "${details['blockName'] ?? ""}${details['blockName'] != null ? ", " : ""}${details['districtName'] ?? ""}"
              ],
              // ["Soil Type", details['soilType']],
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
          pw.Expanded(
            child: pdfdetailTable([
              ["Date of mapping/survey", details['mappingDateLang']],
              [
                "Total no. of tree(s)",
                formatIndianNumber(details['totalTrees'].toString())
              ],
              [
                "No. of healthy tree(s)",
                details['healthyTrees'],
              ],
              ["No. of pest infected tree(s)", details['pestInfectedTrees']],
              [
                "No. of nutrient deficient tree(s)",
                details['nutrientDeficientTrees']
              ],
              ["No. of wilt affected tree(s)", details['wiltAffetctedTrees']],
              ["Average yield", details['averageYeild']],
              ["Tree health score", details['orchardHealthScore']],
              // ["Instrument used", details['instrumentUsed']],

              // ["No. of weak trees", details['weakTrees']],

              // [
              //   "Location of affected plants",
              //   details['affectedLocation'],
              // ],
            ]),
          ),
        ]),

        pw.SizedBox(height: 10),

        // Nutrient Status Table
        pw.Center(
            child: pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: tableHeader,
          ),
          child: pw.Text("Nutrient status",
              style:
                  pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        )),

        pw.SizedBox(height: 10),
        pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontSize: 8,
            ),
            textStyleBuilder: (index, data, rowNum) => pw.TextStyle(
                  fontSize: 8,
                ),
            border: pw.TableBorder.all(color: tableBorder),
            headers: [
              'Particulars',
              'PH',
              'OC',
              'N',
              'P',
              'K',
              // 'Ca',
              // 'Mg',
              'Fe',
              'Zn',
              'Mn'
            ],
            data: [
              [
                'Soil',
                '${soildata[0]["testValue"] ?? ""} ${soildata[0]["unit"] ?? ""}', // PH
                '${soildata[2]["testValue"] ?? ""} ${soildata[2]["unit"] ?? ""}', // OC
                '${soildata[3]["testValue"] ?? ""} ${soildata[3]["unit"] ?? ""}', // N
                '${soildata[4]["testValue"] ?? ""} ${soildata[4]["unit"] ?? ""}', // P
                '${soildata[5]["testValue"] ?? ""} ${soildata[5]["unit"] ?? ""}', // K
                // soildata[10]["testValue"], // Ca
                // soildata[9]["testValue"], // Mg
                '${soildata[8]["testValue"] ?? ""} ${soildata[8]["unit"] ?? ""}', // Fe
                '${soildata[6]["testValue"] ?? ""} ${soildata[6]["unit"] ?? ""}', // Zn
                '${soildata[9]["testValue"] ?? ""} ${soildata[9]["unit"] ?? ""}', // Mn
              ],
              [
                'Leaf',
                '',
                '',
                details["leafN"],
                details["leafP"],
                details["leafK"],
                details["leafFe"],
                details["leafZn"],
                details["leafMn"] ?? ""
              ],
            ],
            oddRowDecoration: pw.BoxDecoration(
              color: tableHeader, // alternate color
            )),

        pw.SizedBox(height: 20),
        pw.Center(
            child: pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: tableHeader,
          ),
          child: pw.Text("Recommendations",
              style:
                  pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        )),
        pw.SizedBox(height: 10),
        pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.start,
                  children: [
                    pw.Padding(
                        padding: pw.EdgeInsets.only(right: 5, bottom: 5),
                        child: pw.Container(
                          height: 70,
                          width: 70,
                          child: pw.Image(pw.MemoryImage(mangotree),
                              fit: pw.BoxFit.contain),
                        )),
                    pw.Padding(
                        padding: pw.EdgeInsets.only(right: 5, bottom: 5),
                        child: pw.Container(
                          height: 70,
                          width: 70,
                          child: pw.Image(pw.MemoryImage(mangotree1),
                              fit: pw.BoxFit.contain),
                        )),
                  ]),
              pw.Expanded(
                  child: pw.TableHelper.fromTextArray(
                      headerStyle: pw.TextStyle(fontSize: 10, font: notoSans),
                      columnWidths: {
                        0: pw.FlexColumnWidth(1),
                        1: pw.FlexColumnWidth(3),
                      },
                      textStyleBuilder: (index, data, rowNum) => pw.TextStyle(
                            fontSize: 8,
                          ),
                      border: pw.TableBorder.all(color: tableBorder),
                      headers: [
                        'Particulars',
                        'Details',
                      ],
                      data: (details["recommendations"] as List<dynamic>)
                          .map((rec) => [
                                rec["particulars"] ?? "",
                                rec["details"] ?? "",
                              ])
                          .toList(),
                      oddRowDecoration: pw.BoxDecoration(
                        color: tableHeader, // alternate color
                      ))),
            ]),
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
          pw.Padding(
              padding: pw.EdgeInsets.only(left: 5, bottom: 5),
              child: pw.Container(
                height: 100,
                width: 100,
                child: pw.Image(pw.MemoryImage(drone), fit: pw.BoxFit.contain),
              )),
          pw.Padding(
              padding: pw.EdgeInsets.only(left: 5, bottom: 5),
              child: pw.Container(
                height: 100,
                width: 100,
                child: pw.Image(pw.MemoryImage(orthomosaic),
                    fit: pw.BoxFit.contain),
              ))
        ]),
        pw.SizedBox(height: 20),
        pw.Center(
          child: pw.Text(
            "Digital Partner - Meero Digital Labs Private Limited",
            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
          ),
        ),
      ],
    ),
  );

  // Get storage path
  final dir = await getApplicationDocumentsDirectory();
  final file = File("${dir.path}/Horticulture_HealthCard.pdf");

  await file.writeAsBytes(await pdf.save());

  debugPrint("PDF saved at: ${file.path}");
  Get.to(() => PDFViewerPage(pdfAssetPath: file.path));
}
