// To parse this JSON data, do
//
//     final plantationDetailModel = plantationDetailModelFromJson(jsonString);

import 'dart:convert';

PlantationDetailModel plantationDetailModelFromJson(String str) =>
    PlantationDetailModel.fromJson(json.decode(str));

String plantationDetailModelToJson(PlantationDetailModel data) =>
    json.encode(data.toJson());

class PlantationDetailModel {
  String? status;
  FarmBlockCropingPattern? farmBlockCropingPattern;

  PlantationDetailModel({
    this.status,
    this.farmBlockCropingPattern,
  });

  factory PlantationDetailModel.fromJson(Map<String, dynamic> json) =>
      PlantationDetailModel(
        status: json["status"],
        farmBlockCropingPattern: json["farmBlockCropingPattern"] == null
            ? null
            : FarmBlockCropingPattern.fromJson(json["farmBlockCropingPattern"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "farmBlockCropingPattern": farmBlockCropingPattern?.toJson(),
      };
}

class FarmBlockCropingPattern {
  int? id;
  String? cropName;
  int? cropVarietyId;
  String? cropVarietyName;
  int? noOfPlants;
  String? plantationArea;
  DateTime? plantationDate;
  int? isActive;

  FarmBlockCropingPattern({
    this.id,
    this.cropName,
    this.cropVarietyId,
    this.cropVarietyName,
    this.noOfPlants,
    this.plantationArea,
    this.plantationDate,
    this.isActive,
  });

  factory FarmBlockCropingPattern.fromJson(Map<String, dynamic> json) =>
      FarmBlockCropingPattern(
        id: json["id"],
        cropName: json["cropName"],
        cropVarietyId: json["cropVarietyId"],
        cropVarietyName: json["cropVarietyName"],
        noOfPlants: json["noOfPlants"],
        plantationArea: json["plantationArea"],
        plantationDate: json["plantationDate"] == null
            ? null
            : DateTime.parse(json["plantationDate"]),
        isActive: json["isActive"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "cropName": cropName,
        "cropVarietyId": cropVarietyId,
        "cropVarietyName": cropVarietyName,
        "noOfPlants": noOfPlants,
        "plantationArea": plantationArea,
        "plantationDate":
            "${plantationDate!.year.toString().padLeft(4, '0')}-${plantationDate!.month.toString().padLeft(2, '0')}-${plantationDate!.day.toString().padLeft(2, '0')}",
        "isActive": isActive,
      };
}
