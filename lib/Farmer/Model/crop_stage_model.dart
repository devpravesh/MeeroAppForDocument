import 'disease_model.dart';
import 'pest_model.dart';

class CropStageModel {
  dynamic cropStageId;
  String? cropStageName;
  List<DiseaseModel>? disease;
  List<PestModel>? pest;

  CropStageModel({
    this.cropStageId,
    this.cropStageName,
    this.disease,
    this.pest,
  });

  factory CropStageModel.fromJson(Map<String, dynamic> json) => CropStageModel(
        cropStageId: json["cropStageId"],
        cropStageName: json["cropStageName"],
        disease: json["csDisease"] == null
            ? []
            : List<DiseaseModel>.from(
                json["csDisease"]!.map((x) => DiseaseModel.fromJson(x))),
        pest: json["csPest"] == null
            ? []
            : List<PestModel>.from(
                json["csPest"]!.map((x) => PestModel.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "cropStageId": cropStageId,
        "cropStageName": cropStageName,
        "csDisease": disease == null
            ? []
            : List<dynamic>.from(disease!.map((x) => x.toJson())),
        "csPest": pest == null
            ? []
            : List<dynamic>.from(pest!.map((x) => x.toJson())),
      };
}