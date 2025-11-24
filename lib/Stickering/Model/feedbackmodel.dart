// To parse this JSON data, do
//
//     final feedbacklistModel = feedbacklistModelFromJson(jsonString);

import 'dart:convert';

FeedbacklistModel feedbacklistModelFromJson(String str) =>
    FeedbacklistModel.fromJson(json.decode(str));

String feedbacklistModelToJson(FeedbacklistModel data) =>
    json.encode(data.toJson());

class FeedbacklistModel {
  String? status;
  List<Feedback>? feedbacks;

  FeedbacklistModel({
    this.status,
    this.feedbacks,
  });

  factory FeedbacklistModel.fromJson(Map<String, dynamic> json) =>
      FeedbacklistModel(
        status: json["status"],
        feedbacks: json["feedbacks"] == null
            ? []
            : List<Feedback>.from(
                json["feedbacks"]!.map((x) => Feedback.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "feedbacks": feedbacks == null
            ? []
            : List<dynamic>.from(feedbacks!.map((x) => x.toJson())),
      };
}

class Feedback {
  int? id;
  String? feedbackDate;
  String? feedbackDateLang;
  String? encStickerNo;
  String? decStickerNo;
  int? rating;
  String? remarks;
  String? farmer;
  String? crop;
  String? cropvariety;

  Feedback({
    this.id,
    this.feedbackDate,
    this.feedbackDateLang,
    this.encStickerNo,
    this.decStickerNo,
    this.rating,
    this.remarks,
    this.farmer,
    this.crop,
    this.cropvariety,
  });

  factory Feedback.fromJson(Map<String, dynamic> json) => Feedback(
        id: json["id"],
        feedbackDate: json["feedbackDate"],
        feedbackDateLang: json["feedbackDateLang"],
        encStickerNo: json["encStickerNo"],
        decStickerNo: json["decStickerNo"],
        rating: json["rating"] ?? "",
        remarks: json["remarks"] ?? "",
        farmer: json["farmer"] ?? "",
        crop: json["crop"] ?? "",
        cropvariety: json["cropvariety"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "feedbackDate": feedbackDate,
        "feedbackDateLang": feedbackDateLang,
        "encStickerNo": encStickerNo,
        "decStickerNo": decStickerNo,
        "rating": rating,
        "remarks": remarks,
        "farmer": farmer,
        "crop": crop,
        "cropvariety": cropvariety,
      };
}

// enum Crop { MANGO }

// final cropValues = EnumValues({"Mango": Crop.MANGO});

// enum Cropvariety { DASHEHRI_MANGO }

// final cropvarietyValues =
//     EnumValues({"Dashehri Mango": Cropvariety.DASHEHRI_MANGO});

// enum Farmer { SHRI }

// final farmerValues = EnumValues({"Shri": Farmer.SHRI});

// class EnumValues<T> {
//   Map<String, T> map;
//   late Map<T, String> reverseMap;

//   EnumValues(this.map);

//   Map<T, String> get reverse {
//     reverseMap = map.map((k, v) => MapEntry(v, k));
//     return reverseMap;
//   }
// }
