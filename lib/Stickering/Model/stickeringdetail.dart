// To parse this JSON data, do
//
//     final stickeringDetailModel = stickeringDetailModelFromJson(jsonString);

import 'dart:convert';

StickeringDetailModel stickeringDetailModelFromJson(String str) =>
    StickeringDetailModel.fromJson(json.decode(str));

String stickeringDetailModelToJson(StickeringDetailModel data) =>
    json.encode(data.toJson());

class StickeringDetailModel {
  StickeringDetailModel({
    required this.id,
    required this.packagingDate,
    this.packagingDateLang,
    required this.createDate,
    this.createDateLang,
    required this.encFromSrNo,
    required this.encToSrNo,
    required this.farmerId,
    required this.farmerFirstName,
    required this.farmerLastName,
    this.fpoName,
    required this.farmBlockId,
    required this.farmBlockExtension,
    required this.cropId,
    required this.cropName,
    required this.cropVarietyId,
    required this.cropVarietyName,
    required this.packhouseId,
    required this.packhouseName,
    required this.stickerYear,
    required this.stickerMonth,
    required this.fromSrNo,
    required this.toSrNo,
    required this.status,
    this.batchLotNo,
    this.expiryDateLang,
    this.ripeningDateLang,
  });

  int id;
  String packagingDate;
  String? packagingDateLang;
  String createDate;
  String? createDateLang;
  String encFromSrNo;
  String encToSrNo;
  int farmerId;
  String farmerFirstName;
  String farmerLastName;
  String? fpoName;
  int farmBlockId;
  String farmBlockExtension;
  int cropId;
  String cropName;
  int cropVarietyId;
  String cropVarietyName;
  int packhouseId;
  String packhouseName;
  int stickerYear;
  int stickerMonth;
  int fromSrNo;
  int toSrNo;
  String status;
  String? batchLotNo;
  String? expiryDateLang;
  String? ripeningDateLang;

  factory StickeringDetailModel.fromJson(Map<String, dynamic> json) =>
      StickeringDetailModel(
        id: json["id"],
        packagingDate: json["packagingDate"],
        packagingDateLang: json["packagingDateLang"],
        createDate: json["createDate"],
        createDateLang: json["createDateLang"],
        encFromSrNo: json["encFromSrNo"],
        encToSrNo: json["encToSrNo"],
        farmerId: json["farmerId"],
        farmerFirstName: json["farmerFirstName"],
        farmerLastName: json["farmerLastName"],
        fpoName: json["fpoName"],
        farmBlockId: json["farmBlockId"],
        farmBlockExtension: json["farmBlockExtension"],
        cropId: json["cropId"],
        cropName: json["cropName"],
        cropVarietyId: json["cropVarietyId"],
        cropVarietyName: json["cropVarietyName"],
        packhouseId: json["packhouseId"],
        packhouseName: json["packhouseName"],
        stickerYear: json["stickerYear"],
        stickerMonth: json["stickerMonth"],
        fromSrNo: json["fromSrNo"],
        toSrNo: json["toSrNo"],
        status: json["status"],
        batchLotNo: json["batchLotNo"],
        expiryDateLang: json["expiryDateLang"],
        ripeningDateLang: json["ripeningDateLang"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "packagingDate": packagingDate,
        "packagingDateLang": packagingDateLang,
        "createDate": createDate,
        "createDateLang": createDateLang,
        "encFromSrNo": encFromSrNo,
        "encToSrNo": encToSrNo,
        "farmerId": farmerId,
        "farmerFirstName": farmerFirstName,
        "farmerLastName": farmerLastName,
        "fpoName": fpoName,
        "farmBlockId": farmBlockId,
        "farmBlockExtension": farmBlockExtension,
        "cropId": cropId,
        "cropName": cropName,
        "cropVarietyId": cropVarietyId,
        "cropVarietyName": cropVarietyName,
        "packhouseId": packhouseId,
        "packhouseName": packhouseName,
        "stickerYear": stickerYear,
        "stickerMonth": stickerMonth,
        "fromSrNo": fromSrNo,
        "toSrNo": toSrNo,
        "status": status,
        "batchLotNo": batchLotNo,
        "expiryDateLang": expiryDateLang,
        "ripeningDateLang": ripeningDateLang,
      };
}
