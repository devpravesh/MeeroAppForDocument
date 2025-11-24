// To parse this JSON data, do
//
//     final fertilizerListModel = fertilizerListModelFromJson(jsonString);

import 'dart:convert';

FertilizerListModel fertilizerListModelFromJson(String str) =>
    FertilizerListModel.fromJson(json.decode(str));

String fertilizerListModelToJson(FertilizerListModel data) =>
    json.encode(data.toJson());

class FertilizerListModel {
  String? status;
  List<Fertillizer>? fertillizers;

  FertilizerListModel({
    this.status,
    this.fertillizers,
  });

  factory FertilizerListModel.fromJson(Map<String, dynamic> json) =>
      FertilizerListModel(
        status: json["status"],
        fertillizers: json["fertillizers"] == null
            ? []
            : List<Fertillizer>.from(
                json["fertillizers"]!.map((x) => Fertillizer.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "fertillizers": fertillizers == null
            ? []
            : List<dynamic>.from(fertillizers!.map((x) => x.toJson())),
      };
}

class Fertillizer {
  int? id;
  String? consumptionDate;
  String? consumptionDateLang;
  String? recordType;

  Fertillizer({
    this.id,
    this.consumptionDate,
    this.consumptionDateLang,
    this.recordType,
  });

  factory Fertillizer.fromJson(Map<String, dynamic> json) => Fertillizer(
        id: json["id"],
        consumptionDate: json["consumptionDate"],
        consumptionDateLang: json["consumptionDateLang"],
        recordType: json["recordType"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "consumptionDate": consumptionDate,
        "consumptionDateLang": consumptionDateLang,
        "recordType": recordType,
      };
}
