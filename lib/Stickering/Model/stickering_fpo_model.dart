// To parse this JSON data, do
//
//     final stickeringCategoryModel = stickeringCategoryModelFromJson(jsonString);

import 'dart:convert';

StickeringCategoryModel stickeringCategoryModelFromJson(String str) =>
    StickeringCategoryModel.fromJson(json.decode(str));

String stickeringCategoryModelToJson(StickeringCategoryModel data) =>
    json.encode(data.toJson());

class StickeringCategoryModel {
  String? status;
  List<Stickering>? stickerings;

  StickeringCategoryModel({
    this.status,
    this.stickerings,
  });

  factory StickeringCategoryModel.fromJson(Map<String, dynamic> json) =>
      StickeringCategoryModel(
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
  String? createDate;
  String? packagingDateLang;
  String? createDateLang;
  String? cropVariety;

  Stickering({
    this.id,
    this.packagingDate,
    this.createDate,
    this.packagingDateLang,
    this.createDateLang,
    this.cropVariety,
  });

  factory Stickering.fromJson(Map<String, dynamic> json) => Stickering(
        id: json["id"],
        packagingDate: json["packagingDate"],
        createDate: json["createDate"],
        packagingDateLang: json["packagingDateLang"],
        createDateLang: json["createDateLang"],
        cropVariety: json["cropVariety"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "packagingDate": packagingDate,
        "createDate": createDate,
        "packagingDateLang": packagingDateLang,
        "createDateLang": createDateLang,
        "cropVariety": cropVariety,
      };
}
