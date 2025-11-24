// To parse this JSON data, do
//
//     final educationLevelModel = educationLevelModelFromJson(jsonString);

import 'dart:convert';

EducationLevelModel educationLevelModelFromJson(String str) =>
    EducationLevelModel.fromJson(json.decode(str));

String educationLevelModelToJson(EducationLevelModel data) =>
    json.encode(data.toJson());

class EducationLevelModel {
  String? status;
  List<Datum>? data;

  EducationLevelModel({
    this.status,
    this.data,
  });

  factory EducationLevelModel.fromJson(Map<String, dynamic> json) =>
      EducationLevelModel(
        status: json["status"],
        data: json["data"] == null
            ? []
            : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Datum {
  int? educationLevelId;
  String? educationLevelName;

  Datum({
    this.educationLevelId,
    this.educationLevelName,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        educationLevelId: json["educationLevelId"],
        educationLevelName: json["educationLevelName"],
      );

  Map<String, dynamic> toJson() => {
        "educationLevelId": educationLevelId,
        "educationLevelName": educationLevelName,
      };
  @override
  bool operator ==(other) {
    return other is Datum && other.educationLevelId == educationLevelId;
  }

  // Override hashCode to use the educationLevelId as a hash code
  @override
  int get hashCode => educationLevelId.hashCode;
}
