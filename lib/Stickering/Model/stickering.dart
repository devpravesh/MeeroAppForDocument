// To parse this JSON data, do
//
//     final stickeringModel = stickeringModelFromJson(jsonString);

import 'dart:convert';

StickeringModel stickeringModelFromJson(String str) =>
    StickeringModel.fromJson(json.decode(str));

String stickeringModelToJson(StickeringModel data) =>
    json.encode(data.toJson());

class StickeringModel {
  StickeringModel({
    required this.status,
    required this.stickerings,
  });

  String status;
  List<Stickering> stickerings;

  factory StickeringModel.fromJson(Map<String, dynamic> json) =>
      StickeringModel(
        status: json["status"],
        stickerings: List<Stickering>.from(
            json["stickerings"].map((x) => Stickering.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "stickerings": List<dynamic>.from(stickerings.map((x) => x.toJson())),
      };
}

class Stickering {
  Stickering({
    required this.id,
    required this.packagingDate,
    this.packagingDateLang,
    required this.createDate,
    this.createDateLang,
    // required this.encFromSrNo,
    // required this.encToSrNo,
    required this.farmerFirstName,
    required this.farmerLastName,
    // required this.stickerYear,
    // required this.stickerMonth,
    // required this.fromSrNo,
    // required this.toSrNo,
  });

  int id;
  String packagingDate;
  String? packagingDateLang;

  String createDate;
  String? createDateLang;
  String farmerFirstName;
  String farmerLastName;

  factory Stickering.fromJson(Map<String, dynamic> json) => Stickering(
        id: json["id"],
        packagingDate: json["packagingDate"],
        packagingDateLang: json["packagingDateLang"],
        createDate: json["createDate"],
        createDateLang: json["createDateLang"],
        // encFromSrNo: json["encFromSrNo"],
        // encToSrNo: json["encToSrNo"],
        farmerFirstName: json["farmerFirstName"],
        farmerLastName: json["farmerLastName"],
        // stickerYear: json["stickerYear"],
        // stickerMonth: json["stickerMonth"],
        // fromSrNo: json["fromSrNo"],
        // toSrNo: json["toSrNo"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "packagingDate": packagingDate,
        "packagingDateLang": packagingDateLang,
        "createDate": createDate,
        "createDateLang": createDateLang,
        // "encFromSrNo": encFromSrNo,
        // "encToSrNo": encToSrNo,
        "farmerFirstName": farmerFirstName,
        "farmerLastName": farmerLastName,
        // "stickerYear": stickerYear,
        // "stickerMonth": stickerMonth,
        // "fromSrNo": fromSrNo,
        // "toSrNo": toSrNo,
      };
}
