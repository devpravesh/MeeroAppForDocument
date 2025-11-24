// To parse this JSON data, do
//
//     final soilSampleDetailModel = soilSampleDetailModelFromJson(jsonString);

import 'dart:convert';

SoilSampleDetailModel soilSampleDetailModelFromJson(String str) =>
    SoilSampleDetailModel.fromJson(json.decode(str));

String soilSampleDetailModelToJson(SoilSampleDetailModel data) =>
    json.encode(data.toJson());

class SoilSampleDetailModel {
  String? status;
  SoilSampleDetails? soilSampleDetails;
  List<SoilTestResult>? soilTestResult;
  List<Recommendation>? nutrientRecommendation;
  List<Recommendation>? generalRecommendation;
  List<FertilizerRecommendation>? fertilizerRecommendation;

  SoilSampleDetailModel({
    this.status,
    this.soilSampleDetails,
    this.soilTestResult,
    this.nutrientRecommendation,
    this.generalRecommendation,
    this.fertilizerRecommendation,
  });

  factory SoilSampleDetailModel.fromJson(Map<String, dynamic> json) =>
      SoilSampleDetailModel(
        status: json["status"],
        soilSampleDetails: json["soilSampleDetails"] == null
            ? null
            : SoilSampleDetails.fromJson(json["soilSampleDetails"]),
        soilTestResult: json["soilTestResult"] == null
            ? []
            : List<SoilTestResult>.from(
                json["soilTestResult"]!.map((x) => SoilTestResult.fromJson(x))),
        nutrientRecommendation: json["nutrientRecommendation"] == null
            ? []
            : List<Recommendation>.from(json["nutrientRecommendation"]!
                .map((x) => Recommendation.fromJson(x))),
        generalRecommendation: json["generalRecommendation"] == null
            ? []
            : List<Recommendation>.from(json["generalRecommendation"]!
                .map((x) => Recommendation.fromJson(x))),
        fertilizerRecommendation: json["fertilizerRecommendation"] == null
            ? []
            : List<FertilizerRecommendation>.from(
                json["fertilizerRecommendation"]!
                    .map((x) => FertilizerRecommendation.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "soilSampleDetails": soilSampleDetails?.toJson(),
        "soilTestResult": soilTestResult == null
            ? []
            : List<dynamic>.from(soilTestResult!.map((x) => x.toJson())),
        "nutrientRecommendation": nutrientRecommendation == null
            ? []
            : List<dynamic>.from(
                nutrientRecommendation!.map((x) => x.toJson())),
        "generalRecommendation": generalRecommendation == null
            ? []
            : List<dynamic>.from(generalRecommendation!.map((x) => x.toJson())),
        "fertilizerRecommendation": fertilizerRecommendation == null
            ? []
            : List<dynamic>.from(
                fertilizerRecommendation!.map((x) => x.toJson())),
      };
}

class FertilizerRecommendation {
  String? cropName;
  String? fertilizerName;
  String? fertilizerValue;
  String? fertilizerUnit;

  FertilizerRecommendation({
    this.cropName,
    this.fertilizerName,
    this.fertilizerValue,
    this.fertilizerUnit,
  });

  factory FertilizerRecommendation.fromJson(Map<String, dynamic> json) =>
      FertilizerRecommendation(
        cropName: json["cropName"],
        fertilizerName: json["fertilizerName"],
        fertilizerValue: json["fertilizerValue"],
        fertilizerUnit: json["fertilizerUnit"],
      );

  Map<String, dynamic> toJson() => {
        "cropName": cropName,
        "fertilizerName": fertilizerName,
        "fertilizerValue": fertilizerValue,
        "fertilizerUnit": fertilizerUnit,
      };
}

class Recommendation {
  String? srNo;
  String? parameter;
  String? recommendation;

  Recommendation({
    this.srNo,
    this.parameter,
    this.recommendation,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) => Recommendation(
        srNo: json["srNo"],
        parameter: json["parameter"],
        recommendation: json["recommendation"],
      );

  Map<String, dynamic> toJson() => {
        "srNo": srNo,
        "parameter": parameter,
        "recommendation": recommendation,
      };
}

class SoilTestResult {
  int? srNo;
  String? parameter;
  String? unit;
  String? testValue;
  String? rating;

  SoilTestResult({
    this.srNo,
    this.parameter,
    this.unit,
    this.testValue,
    this.rating,
  });

  factory SoilTestResult.fromJson(Map<String, dynamic> json) => SoilTestResult(
        srNo: json["srNo"],
        parameter: json["parameter"],
        unit: json["unit"],
        testValue: json["testValue"],
        rating: json["rating"],
      );

  Map<String, dynamic> toJson() => {
        "srNo": srNo,
        "parameter": parameter,
        "unit": unit,
        "testValue": testValue,
        "rating": rating,
      };
}

class SoilSampleDetails {
  int? id;
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;
  String? farmBlockExtension;
  String? cropName;
  String? sampleNo;
  int? kitSampleNo;
  DateTime? sampleDate;

  SoilSampleDetails({
    this.id,
    this.salutation,
    this.firstName,
    this.middleName,
    this.lastName,
    this.farmBlockExtension,
    this.cropName,
    this.sampleNo,
    this.kitSampleNo,
    this.sampleDate,
  });

  factory SoilSampleDetails.fromJson(Map<String, dynamic> json) =>
      SoilSampleDetails(
        id: json["id"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleName: json["middleName"],
        lastName: json["lastName"],
        farmBlockExtension: json["farmBlockExtension"],
        cropName: json["cropName"],
        sampleNo: json["sampleNo"],
        kitSampleNo: json["kitSampleNo"],
        sampleDate: json["sampleDate"] == null
            ? null
            : DateTime.parse(json["sampleDate"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "farmBlockExtension": farmBlockExtension,
        "cropName": cropName,
        "sampleNo": sampleNo,
        "kitSampleNo": kitSampleNo,
        "sampleDate":
            "${sampleDate!.year.toString().padLeft(4, '0')}-${sampleDate!.month.toString().padLeft(2, '0')}-${sampleDate!.day.toString().padLeft(2, '0')}",
      };
}
