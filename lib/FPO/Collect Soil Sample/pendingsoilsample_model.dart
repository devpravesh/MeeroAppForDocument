// To parse this JSON data, do
//
//     final pendingSoilSampleModel = pendingSoilSampleModelFromJson(jsonString);

import 'dart:convert';

PendingSoilSampleModel pendingSoilSampleModelFromJson(String str) =>
    PendingSoilSampleModel.fromJson(json.decode(str));

String pendingSoilSampleModelToJson(PendingSoilSampleModel data) =>
    json.encode(data.toJson());

class PendingSoilSampleModel {
  String? status;
  List<SoilSample>? soilSample;

  PendingSoilSampleModel({
    this.status,
    this.soilSample,
  });

  factory PendingSoilSampleModel.fromJson(Map<String, dynamic> json) =>
      PendingSoilSampleModel(
        status: json["status"],
        soilSample: json["soilSample"] == null
            ? []
            : List<SoilSample>.from(
                json["soilSample"]!.map((x) => SoilSample.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "soilSample": soilSample == null
            ? []
            : List<dynamic>.from(soilSample!.map((x) => x.toJson())),
      };
}

class SoilSample {
  int? kitSampleNo;
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;

  SoilSample({
    this.kitSampleNo,
    this.salutation,
    this.firstName,
    this.middleName,
    this.lastName,
  });

  factory SoilSample.fromJson(Map<String, dynamic> json) => SoilSample(
        kitSampleNo: json["kitSampleNo"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleName: json["middleName"],
        lastName: json["lastName"],
      );

  Map<String, dynamic> toJson() => {
        "kitSampleNo": kitSampleNo,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
      };
}
