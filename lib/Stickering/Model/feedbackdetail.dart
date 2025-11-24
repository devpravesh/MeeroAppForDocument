// To parse this JSON data, do
//
//     final feedbackdetailModel = feedbackdetailModelFromJson(jsonString);

import 'dart:convert';

FeedbackdetailModel feedbackdetailModelFromJson(String str) =>
    FeedbackdetailModel.fromJson(json.decode(str));

String feedbackdetailModelToJson(FeedbackdetailModel data) =>
    json.encode(data.toJson());

class FeedbackdetailModel {
  int? id;
  String? feedbackDateTime;
  String? feedbackDateTimeLang;
  String? feedbackDate;
  String? encStickerNo;
  String? decStickerNo;
  int? rating;
  dynamic remarks;
  String? ratingDescription;
  String? farmer;
  String? crop;
  String? cropvariety;
  String? status;

  FeedbackdetailModel({
    this.id,
    this.feedbackDateTime,
    this.feedbackDateTimeLang,
    this.feedbackDate,
    this.encStickerNo,
    this.decStickerNo,
    this.rating,
    this.remarks,
    this.ratingDescription,
    this.farmer,
    this.crop,
    this.cropvariety,
    this.status,
  });

  factory FeedbackdetailModel.fromJson(Map<String, dynamic> json) =>
      FeedbackdetailModel(
        id: json["id"],
        feedbackDateTime: json["feedbackDateTime"],
        feedbackDateTimeLang: json["feedbackDateTimeLang"],
        feedbackDate: json["feedbackDate"],
        encStickerNo: json["encStickerNo"],
        decStickerNo: json["decStickerNo"],
        rating: json["rating"],
        remarks: json["remarks"],
        ratingDescription: json["ratingDescription"],
        farmer: json["farmer"],
        crop: json["crop"],
        cropvariety: json["cropvariety"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "feedbackDateTime": feedbackDateTime,
        "feedbackDateTimeLang": feedbackDateTimeLang,
        "feedbackDate": feedbackDate,
        "encStickerNo": encStickerNo,
        "decStickerNo": decStickerNo,
        "rating": rating,
        "remarks": remarks,
        "ratingDescription": ratingDescription,
        "farmer": farmer,
        "crop": crop,
        "cropvariety": cropvariety,
        "status": status,
      };
}
