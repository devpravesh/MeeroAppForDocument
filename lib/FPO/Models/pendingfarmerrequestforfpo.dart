// To parse this JSON data, do
//
//     final pendindFarmerRequestForFpoModel = pendindFarmerRequestForFpoModelFromJson(jsonString);

import 'dart:convert';

PendindFarmerRequestForFpoModel pendindFarmerRequestForFpoModelFromJson(
        String str) =>
    PendindFarmerRequestForFpoModel.fromJson(json.decode(str));

String pendindFarmerRequestForFpoModelToJson(
        PendindFarmerRequestForFpoModel data) =>
    json.encode(data.toJson());

class PendindFarmerRequestForFpoModel {
  String? status;
  List<Farmer>? farmer;

  PendindFarmerRequestForFpoModel({
    this.status,
    this.farmer,
  });

  factory PendindFarmerRequestForFpoModel.fromJson(Map<String, dynamic> json) =>
      PendindFarmerRequestForFpoModel(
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
  int? farmerId;
  String? farmerName;
  String? cityName;
  DateTime? createDate;
  String? createDateLang;

  Farmer({
    this.id,
    this.farmerId,
    this.farmerName,
    this.cityName,
    this.createDate,
    this.createDateLang,
  });

  factory Farmer.fromJson(Map<String, dynamic> json) => Farmer(
        id: json["id"],
        farmerId: json["farmerId"],
        farmerName: json["farmerName"],
        cityName: json["cityName"],
        createDateLang: json["createDateLang"],
        createDate: json["createDate"] == null
            ? null
            : DateTime.parse(json["createDate"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "farmerId": farmerId,
        "farmerName": farmerName,
        "cityName": cityName,
        "createDateLang": createDateLang,
        "createDate":
            "${createDate!.year.toString().padLeft(4, '0')}-${createDate!.month.toString().padLeft(2, '0')}-${createDate!.day.toString().padLeft(2, '0')}",
      };
}
