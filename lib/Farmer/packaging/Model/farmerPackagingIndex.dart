// To parse this JSON data, do
//
//     final farmerPackagingIndexModel = farmerPackagingIndexModelFromJson(jsonString);

import 'dart:convert';

FarmerPackagingIndexModel farmerPackagingIndexModelFromJson(String str) =>
    FarmerPackagingIndexModel.fromJson(json.decode(str));

String farmerPackagingIndexModelToJson(FarmerPackagingIndexModel data) =>
    json.encode(data.toJson());

class FarmerPackagingIndexModel {
  String? status;
  List<Stickering>? stickerings;

  FarmerPackagingIndexModel({
    this.status,
    this.stickerings,
  });

  factory FarmerPackagingIndexModel.fromJson(Map<String, dynamic> json) =>
      FarmerPackagingIndexModel(
        status: json["status"],
        stickerings: json["stickerings"] == null
            ? []
            : List<Stickering>.from(
                json["stickerings"]!.map((x) => Stickering.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "stickerings": stickerings == null
            ? []
            : List<dynamic>.from(stickerings!.map((x) => x.toJson())),
      };
}

class Stickering {
  int? id;
  String? packagingDate;
  String? packagingDateLang;
  String? createDate;
  String? createDateLang;
  String? companyName;

  Stickering({
    this.id,
    this.packagingDate,
    this.packagingDateLang,
    this.createDate,
    this.createDateLang,
    this.companyName,
  });

  factory Stickering.fromJson(Map<String, dynamic> json) => Stickering(
        id: json["id"],
        packagingDate: json["packagingDate"],
        packagingDateLang: json["packagingDateLang"],
        createDate: json["createDate"],
        createDateLang: json["createDateLang"],
        companyName: json["companyName"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "packagingDate": packagingDate,
        "packagingDateLang": packagingDateLang,
        "createDate": createDate,
        "createDateLang": createDateLang,
        "companyName": companyName,
      };
}
