// To parse this JSON data, do
//
//     final irrigationSummary = irrigationSummaryFromJson(jsonString);

import 'dart:convert';

IrrigationSummary irrigationSummaryFromJson(String str) =>
    IrrigationSummary.fromJson(json.decode(str));

String irrigationSummaryToJson(IrrigationSummary data) =>
    json.encode(data.toJson());

class IrrigationSummary {
  String status;
  List<Irrigation> irrigations;

  IrrigationSummary({
    required this.status,
    required this.irrigations,
  });

  factory IrrigationSummary.fromJson(Map<String, dynamic> json) =>
      IrrigationSummary(
        status: json["status"],
        irrigations: List<Irrigation>.from(
            json["irrigations"].map((x) => Irrigation.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "irrigations": List<dynamic>.from(irrigations.map((x) => x.toJson())),
      };
}

class Irrigation {
  int id;
  String displayId;
  int farmBlockId;
  String farmBlockName;
  String irrigationDate;
  dynamic quantityInLitre;
  String duration;
  String fromTime;
  String toTime;
  String irrigationSystemName;
  String? irrigationDateLang;

  Irrigation({
    required this.id,
    required this.displayId,
    required this.farmBlockId,
    required this.farmBlockName,
    required this.irrigationDate,
    required this.quantityInLitre,
    required this.duration,
    required this.fromTime,
    required this.toTime,
    required this.irrigationSystemName,
    this.irrigationDateLang,
  });

  factory Irrigation.fromJson(Map<String, dynamic> json) => Irrigation(
        id: json["id"],
        displayId: json["displayId"],
        farmBlockId: json["farmBlockId"],
        farmBlockName: json["farmBlockName"],
        irrigationDate: json["irrigationDate"],
        quantityInLitre: json["quantityInLitre"],
        duration: json["duration"],
        fromTime: json["fromTime"],
        toTime: json["toTime"],
        irrigationSystemName: json["irrigationSystemName"],
        irrigationDateLang: json["irrigationDateLang"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "displayId": displayId,
        "farmBlockId": farmBlockId,
        "farmBlockName": farmBlockName,
        "irrigationDate": irrigationDate,
        "quantityInLitre": quantityInLitre,
        "duration": duration,
        "fromTime": fromTime,
        "toTime": toTime,
        "irrigationSystemName": irrigationSystemName,
        "irrigationDateLang": irrigationDateLang
      };
}
