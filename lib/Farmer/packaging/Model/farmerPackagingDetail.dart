// To parse this JSON data, do
//
//     final farmerPackagingDetailModel = farmerPackagingDetailModelFromJson(jsonString);

import 'dart:convert';

FarmerPackagingDetailModel farmerPackagingDetailModelFromJson(String str) =>
    FarmerPackagingDetailModel.fromJson(json.decode(str));

String farmerPackagingDetailModelToJson(FarmerPackagingDetailModel data) =>
    json.encode(data.toJson());

class FarmerPackagingDetailModel {
  int? id;
  String? packagingDate;
  String? packagingDateLang;
  String? createDate;
  String? createDateLang;
  String? encFromSrNo;
  String? encToSrNo;
  String? fpoName;
  int? farmBlockId;
  String? farmBlockExtension;
  int? cropId;
  String? cropName;
  int? cropVarietyId;
  String? cropVarietyName;
  int? packhouseId;
  String? packhouseName;
  int? stickerYear;
  int? stickerMonth;
  int? fromSrNo;
  int? toSrNo;
  dynamic batchLotNo;
  String? expiryDate;
  String? expiryDateLang;
  String? ripeningDate;
  String? ripeningDateLang;
  String? status;

  FarmerPackagingDetailModel({
    this.id,
    this.packagingDate,
    this.packagingDateLang,
    this.createDate,
    this.createDateLang,
    this.encFromSrNo,
    this.encToSrNo,
    this.fpoName,
    this.farmBlockId,
    this.farmBlockExtension,
    this.cropId,
    this.cropName,
    this.cropVarietyId,
    this.cropVarietyName,
    this.packhouseId,
    this.packhouseName,
    this.stickerYear,
    this.stickerMonth,
    this.fromSrNo,
    this.toSrNo,
    this.batchLotNo,
    this.expiryDate,
    this.expiryDateLang,
    this.ripeningDate,
    this.ripeningDateLang,
    this.status,
  });

  factory FarmerPackagingDetailModel.fromJson(Map<String, dynamic> json) =>
      FarmerPackagingDetailModel(
        id: json["id"],
        packagingDate: json["packagingDate"],
        packagingDateLang: json["packagingDateLang"],
        createDate: json["createDate"],
        createDateLang: json["createDateLang"],
        encFromSrNo: json["encFromSrNo"],
        encToSrNo: json["encToSrNo"],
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
        batchLotNo: json["batchLotNo"],
        expiryDate: json["expiryDate"],
        expiryDateLang: json["expiryDateLang"],
        ripeningDate: json["ripeningDate"],
        ripeningDateLang: json["ripeningDateLang"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "packagingDate": packagingDate,
        "packagingDateLang": packagingDateLang,
        "createDate": createDate,
        "createDateLang": createDateLang,
        "encFromSrNo": encFromSrNo,
        "encToSrNo": encToSrNo,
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
        "batchLotNo": batchLotNo,
        "expiryDate": expiryDate,
        "expiryDateLang": expiryDateLang,
        "ripeningDate": ripeningDate,
        "ripeningDateLang": ripeningDateLang,
        "status": status,
      };
}
