// To parse this JSON data, do
//
//     final packagingDetailModel = packagingDetailModelFromJson(jsonString);

import 'dart:convert';

PackagingDetailModel packagingDetailModelFromJson(String str) =>
    PackagingDetailModel.fromJson(json.decode(str));

String packagingDetailModelToJson(PackagingDetailModel data) =>
    json.encode(data.toJson());

class PackagingDetailModel {
  String? status;
  Stickerings? stickerings;
  List<StickeringDetail>? stickeringDetails;

  PackagingDetailModel({
    this.status,
    this.stickerings,
    this.stickeringDetails,
  });

  factory PackagingDetailModel.fromJson(Map<String, dynamic> json) =>
      PackagingDetailModel(
        status: json["status"],
        stickerings: json["stickerings"] == null
            ? null
            : Stickerings.fromJson(json["stickerings"]),
        stickeringDetails: json["stickeringDetails"] == null
            ? []
            : List<StickeringDetail>.from(json["stickeringDetails"]!
                .map((x) => StickeringDetail.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "stickerings": stickerings?.toJson(),
        "stickeringDetails": stickeringDetails == null
            ? []
            : List<dynamic>.from(stickeringDetails!.map((x) => x.toJson())),
      };
}

class StickeringDetail {
  int? decSrNo;

  StickeringDetail({
    this.decSrNo,
  });

  factory StickeringDetail.fromJson(Map<String, dynamic> json) =>
      StickeringDetail(
        decSrNo: json["decSrNo"],
      );

  Map<String, dynamic> toJson() => {
        "decSrNo": decSrNo,
      };
}

class Stickerings {
  int? id;
  String? packagingDate;
  String? createDate;
  String? packagingDateLang;
  String? createDateLang;
  String? encFromSrNo;
  String? encToSrNo;
  int? cropId;
  String? cropName;
  int? cropVarietyId;
  String? cropVarietyName;
  int? packhouseId;
  String? packhouseName;
  String? stickerYear;
  String? stickerMonth;
  String? fromSrNo;
  dynamic batchLotNo;
  String? expiryDate;
  String? subOption;
  String? status;
  String? subStickerYear;
  String? subStickerMonth;
  String? subFromSrNo;
  String? subToSrNo;

  Stickerings({
    this.id,
    this.packagingDate,
    this.createDate,
    this.packagingDateLang,
    this.createDateLang,
    this.encFromSrNo,
    this.encToSrNo,
    this.cropId,
    this.cropName,
    this.cropVarietyId,
    this.cropVarietyName,
    this.packhouseId,
    this.packhouseName,
    this.stickerYear,
    this.stickerMonth,
    this.fromSrNo,
    this.batchLotNo,
    this.expiryDate,
    this.subOption,
    this.status,
    this.subStickerYear,
    this.subStickerMonth,
    this.subFromSrNo,
    this.subToSrNo,
  });

  factory Stickerings.fromJson(Map<String, dynamic> json) => Stickerings(
        id: json["id"],
        packagingDate: json["packagingDate"],
        createDate: json["createDate"],
        packagingDateLang: json["packagingDateLang"],
        createDateLang: json["createDateLang"],
        encFromSrNo: json["encFromSrNo"],
        encToSrNo: json["encToSrNo"],
        cropId: json["cropId"],
        cropName: json["cropName"],
        cropVarietyId: json["cropVarietyId"],
        cropVarietyName: json["cropVarietyName"],
        packhouseId: json["packhouseId"],
        packhouseName: json["packhouseName"],
        stickerYear: json["stickerYear"].toString(),
        stickerMonth: json["stickerMonth"].toString(),
        fromSrNo: json["fromSrNo"].toString(),
        batchLotNo: json["batchLotNo"],
        expiryDate: json["expiryDate"],
        subOption: json["subOption"],
        status: json["status"],
        subStickerYear: json["subStickerYear"].toString(),
        subStickerMonth: json["subStickerMonth"].toString(),
        subFromSrNo: json["subFromSrNo"].toString(),
        subToSrNo: json["subToSrNo"].toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "packagingDate": packagingDate,
        "createDate": createDate,
        "packagingDateLang": packagingDateLang,
        "createDateLang": createDateLang,
        "encFromSrNo": encFromSrNo,
        "encToSrNo": encToSrNo,
        "cropId": cropId,
        "cropName": cropName,
        "cropVarietyId": cropVarietyId,
        "cropVarietyName": cropVarietyName,
        "packhouseId": packhouseId,
        "packhouseName": packhouseName,
        "stickerYear": stickerYear,
        "stickerMonth": stickerMonth,
        "fromSrNo": fromSrNo,
        "batchLotNo": batchLotNo,
        "expiryDate": expiryDate,
        "subOption": subOption,
        "status": status,
        "subStickerYear": subStickerYear,
        "subStickerMonth": subStickerMonth,
        "subFromSrNo": subFromSrNo,
        "subToSrNo": subToSrNo,
      };
}
