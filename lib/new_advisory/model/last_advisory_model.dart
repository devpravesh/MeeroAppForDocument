import 'package:meerolink/new_advisory/model/soil_nutrient_model.dart';

import 'cluster_model.dart';
import 'leaf_color_model.dart';
import 'level_model.dart';
import 'stress_condition_model.dart';

class LastAdvisoryDataModel {
  final String status;
  final List<PastAdvisoryData> pastAdvisoryData;
  List<LevelModel>? level;
  List<LeafColorModel>? leafColor;
  List<StressConditionModel>? stressCondition;
  List<ClusterModel>? cluster;
  List<SoilNutrientModel>? soilNutrient;

  LastAdvisoryDataModel({
    required this.status,
    required this.pastAdvisoryData,
    this.level,
    this.leafColor,
    this.stressCondition,
    this.cluster,
    this.soilNutrient,
  });

  factory LastAdvisoryDataModel.fromJson(Map<String, dynamic> json) {
    return LastAdvisoryDataModel(
      status: json['status']?.toString() ?? '',
      pastAdvisoryData: (json['pastAdvisoryData'] as List?)
              ?.map((e) => PastAdvisoryData.fromJson(e))
              .toList() ??
          [],
      level: json["level"] == null
          ? []
          : List<LevelModel>.from(
              json["level"]!.map((x) => LevelModel.fromJson(x))),
      leafColor: json["leafColor"] == null
          ? []
          : List<LeafColorModel>.from(
              json["leafColor"]!.map((x) => LeafColorModel.fromJson(x))),
      stressCondition: json["stressCondition"] == null
          ? []
          : List<StressConditionModel>.from(json["stressCondition"]!
              .map((x) => StressConditionModel.fromJson(x))),
      cluster: json["cluster"] == null
          ? []
          : List<ClusterModel>.from(
              json["cluster"]!.map((x) => ClusterModel.fromJson(x))),
      soilNutrient: json["soilNutrient"] == null
          ? []
          : List<SoilNutrientModel>.from(
              json["soilNutrient"]!.map((x) => SoilNutrientModel.fromJson(x))),
    );
  }
}

class PastAdvisoryData {
  final dynamic cropId;
  final dynamic cropVarietyId;
  final dynamic dateOfPlantation;
  final dynamic plantingDistance;
  final dynamic noOfPlantsPerAcre;

  PastAdvisoryData({
    required this.cropId,
    required this.cropVarietyId,
    required this.dateOfPlantation,
    required this.plantingDistance,
    required this.noOfPlantsPerAcre,
  });

  factory PastAdvisoryData.fromJson(Map<String, dynamic> json) {
    return PastAdvisoryData(
      cropId: json['cropId'],
      cropVarietyId: json['cropVarietyId'],
      dateOfPlantation: json['dateOfPlantation'],
      plantingDistance: json['plantingDistance'],
      noOfPlantsPerAcre: json['noOfPlantsPerAcre'],
    );
  }
}
