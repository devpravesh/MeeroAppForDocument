// To parse this JSON data, do
//
//     final soilSampleSummaryForFarmerModel = soilSampleSummaryForFarmerModelFromJson(jsonString);

import 'dart:convert';

SoilSampleSummaryForFarmerModel soilSampleSummaryForFarmerModelFromJson(
        String str) =>
    SoilSampleSummaryForFarmerModel.fromJson(json.decode(str));

String soilSampleSummaryForFarmerModelToJson(
        SoilSampleSummaryForFarmerModel data) =>
    json.encode(data.toJson());

class SoilSampleSummaryForFarmerModel {
  String? status;
  List<Soilsample>? soilsample;

  SoilSampleSummaryForFarmerModel({
    this.status,
    this.soilsample,
  });

  factory SoilSampleSummaryForFarmerModel.fromJson(Map<String, dynamic> json) =>
      SoilSampleSummaryForFarmerModel(
        status: json["status"],
        soilsample: json["soilsample"] == null
            ? []
            : List<Soilsample>.from(
                json["soilsample"]!.map((x) => Soilsample.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "soilsample": soilsample == null
            ? []
            : List<dynamic>.from(soilsample!.map((x) => x.toJson())),
      };
}

class Soilsample {
  int? id;
  String? sampleNo;
  String? kitSampleNo;
  String? sampleDate;
  String? cropName;

  Soilsample({
    this.id,
    this.sampleNo,
    this.kitSampleNo,
    this.sampleDate,
    this.cropName,
  });

  factory Soilsample.fromJson(Map<String, dynamic> json) => Soilsample(
        id: json["id"],
        sampleNo: json["sampleNo"],
        kitSampleNo: json["kitSampleNo"].toString(),
        sampleDate: json["sampleDate"],
        cropName: json["cropName"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "sampleNo": sampleNo,
        "kitSampleNo": kitSampleNo,
        "sampleDate": sampleDate,
        "cropName": cropName,
      };
}
