import 'dart:convert';

import 'package:meerolink/new_advisory/model/physiological_disorder_model.dart';

import 'crop_stage_model.dart';
import 'disease_model.dart';
import 'pest_model.dart';

CropVarietyModel cropVarietyModelFromJson(String str) =>
    CropVarietyModel.fromJson(json.decode(str));

String cropVarietyModelToJson(CropVarietyModel data) =>
    json.encode(data.toJson());

class CropVarietyModel {
  String? status;
  List<CropVariety>? cropVariety;
  List<DiseaseModel>? disease;
  List<PestModel>? pest;
  List<CropStageModel>? cropStage;
  List<PhysiologicalDisorder>? physiologicalDisorder;

  CropVarietyModel(
      {this.status, this.cropVariety, this.disease, this.pest, this.cropStage,this.physiologicalDisorder});

  factory CropVarietyModel.fromJson(Map<String, dynamic> json) =>
      CropVarietyModel(
        status: json["status"],
        cropVariety: json["cropVariety"] == null
            ? []
            : List<CropVariety>.from(
                json["cropVariety"]!.map((x) => CropVariety.fromJson(x))),
        disease: json["disease"] == null
            ? []
            : List<DiseaseModel>.from(
                json["disease"]!.map((x) => DiseaseModel.fromJson(x))),
        pest: json["pest"] == null
            ? []
            : List<PestModel>.from(
                json["pest"]!.map((x) => PestModel.fromJson(x))),
        cropStage: json["cropStage"] == null
            ? []
            : List<CropStageModel>.from(
                json["cropStage"]!.map((x) => CropStageModel.fromJson(x))),

            physiologicalDisorder: json["physiologicalDisorder"] == null
            ? []
            : List<PhysiologicalDisorder>.from(json["physiologicalDisorder"]!
                .map((x) => PhysiologicalDisorder.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "cropVariety": cropVariety == null
            ? []
            : List<dynamic>.from(cropVariety!.map((x) => x.toJson())),
        "disease": disease == null
            ? []
            : List<dynamic>.from(disease!.map((x) => x.toJson())),
        "pest": pest == null
            ? []
            : List<dynamic>.from(pest!.map((x) => x.toJson())),
        "cropStage": cropStage == null
            ? []
            : List<dynamic>.from(cropStage!.map((x) => x.toJson())),
        "physiologicalDisorder": physiologicalDisorder == null
            ? []
            : List<dynamic>.from(physiologicalDisorder!.map((x) => x.toJson())),
      };
}

class CropVariety {
  int? cropVarietyId;
  String? cropVarietyName;

  CropVariety({
    this.cropVarietyId,
    this.cropVarietyName,
  });

  factory CropVariety.fromJson(Map<String, dynamic> json) => CropVariety(
        cropVarietyId: json["cropVarietyId"],
        cropVarietyName: json["cropVarietyName"],
      );

  Map<String, dynamic> toJson() => {
        "cropVarietyId": cropVarietyId,
        "cropVarietyName": cropVarietyName,
      };
}
