// To parse this JSON data, do
//
//     final plantationCropModel = plantationCropModelFromJson(jsonString);

import 'dart:convert';

PlantationCropModel plantationCropModelFromJson(String str) =>
    PlantationCropModel.fromJson(json.decode(str));

String plantationCropModelToJson(PlantationCropModel data) =>
    json.encode(data.toJson());

class PlantationCropModel {
  String? status;
  List<Crop>? crop;

  PlantationCropModel({this.status, this.crop});

  factory PlantationCropModel.fromJson(Map<String, dynamic> json) =>
      PlantationCropModel(
        status: json["status"],
        crop: json["crop"] == null
            ? []
            : List<Crop>.from(json["crop"]!.map((x) => Crop.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "crop": crop == null
            ? []
            : List<dynamic>.from(crop!.map((x) => x.toJson())),
      };
}

class Crop {
  int? cropId;
  String? cropName;
  int? isNumberOfPlant;
  List? cropVariety;
  List? disease;
  List? pest;
  List? cropStage;

  Crop({
    this.cropId,
    this.cropName,
    this.isNumberOfPlant,
    this.cropVariety,
    this.disease,
    this.pest,
    this.cropStage,
  });

  factory Crop.fromJson(Map<String, dynamic> json) => Crop(
        cropId: json["cropId"],
        cropName: json["cropName"],
        isNumberOfPlant: json["isNumberOfPlant"],
        cropVariety: json["cropVariety"],
        disease: json["disease"],
        pest: json["pest"],
        cropStage: json["cropStage"],
      );

  Map<String, dynamic> toJson() => {
        "cropId": cropId,
        "cropName": cropName,
        "isNumberOfPlant": isNumberOfPlant,
        "cropVariety": cropVariety,
        "disease": disease,
        "pest": pest,
        "cropStage": cropStage,
      };
}
