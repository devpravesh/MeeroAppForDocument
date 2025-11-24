// To parse this JSON data, do
//
//     final pendindFpoRequestForFarmerModel = pendindFpoRequestForFarmerModelFromJson(jsonString);

import 'dart:convert';

PendindFpoRequestForFarmerModel pendindFpoRequestForFarmerModelFromJson(
        String str) =>
    PendindFpoRequestForFarmerModel.fromJson(json.decode(str));

String pendindFpoRequestForFarmerModelToJson(
        PendindFpoRequestForFarmerModel data) =>
    json.encode(data.toJson());

class PendindFpoRequestForFarmerModel {
  String? status;
  List<Farmer>? farmer;

  PendindFpoRequestForFarmerModel({
    this.status,
    this.farmer,
  });

  factory PendindFpoRequestForFarmerModel.fromJson(Map<String, dynamic> json) =>
      PendindFpoRequestForFarmerModel(
        status: json["status"],
        farmer: json["farmer"] == null
            ? []
            : List<Farmer>.from(json["farmer"]!.map((x) => Farmer.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "farmer": farmer == null
            ? []
            : List<dynamic>.from(farmer!.map((x) => x.toJson())),
      };
}

class Farmer {
  int? id;
  int? companyId;
  String? companyName;
  String? cityName;
  DateTime? createDate;

  Farmer({
    this.id,
    this.companyId,
    this.companyName,
    this.cityName,
    this.createDate,
  });

  factory Farmer.fromJson(Map<String, dynamic> json) => Farmer(
        id: json["id"],
        companyId: json["companyId"],
        companyName: json["companyName"],
        cityName: json["cityName"],
        createDate: json["createDate"] == null
            ? null
            : DateTime.parse(json["createDate"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "companyId": companyId,
        "companyName": companyName,
        "cityName": cityName,
        "createDate":
            "${createDate!.year.toString().padLeft(4, '0')}-${createDate!.month.toString().padLeft(2, '0')}-${createDate!.day.toString().padLeft(2, '0')}",
      };
}
