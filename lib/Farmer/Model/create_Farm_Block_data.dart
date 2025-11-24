// To parse this JSON data, do
//
//     final createFarmBlockDataModel = createFarmBlockDataModelFromJson(jsonString);

import 'dart:convert';

CreateFarmBlockDataModel createFarmBlockDataModelFromJson(String str) =>
    CreateFarmBlockDataModel.fromJson(json.decode(str));

String createFarmBlockDataModelToJson(CreateFarmBlockDataModel data) =>
    json.encode(data.toJson());

class CreateFarmBlockDataModel {
  String? status;
  List<SoilClassification>? soilClassification;
  List<IrrigationSystem>? irrigationSystem;
  List<SourceOfWater>? sourceOfWater;

  CreateFarmBlockDataModel({
    this.status,
    this.soilClassification,
    this.irrigationSystem,
    this.sourceOfWater,
  });

  factory CreateFarmBlockDataModel.fromJson(Map<String, dynamic> json) =>
      CreateFarmBlockDataModel(
        status: json["status"],
        soilClassification: json["soilClassification"] == null
            ? []
            : List<SoilClassification>.from(json["soilClassification"]!
                .map((x) => SoilClassification.fromJson(x))),
        irrigationSystem: json["irrigationSystem"] == null
            ? []
            : List<IrrigationSystem>.from(json["irrigationSystem"]!
                .map((x) => IrrigationSystem.fromJson(x))),
        sourceOfWater: json["sourceOfWater"] == null
            ? []
            : List<SourceOfWater>.from(
                json["sourceOfWater"]!.map((x) => SourceOfWater.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "soilClassification": soilClassification == null
            ? []
            : List<dynamic>.from(soilClassification!.map((x) => x.toJson())),
        "irrigationSystem": irrigationSystem == null
            ? []
            : List<dynamic>.from(irrigationSystem!.map((x) => x.toJson())),
        "sourceOfWater": sourceOfWater == null
            ? []
            : List<dynamic>.from(sourceOfWater!.map((x) => x.toJson())),
      };
}

class IrrigationSystem {
  int? irrigationId;
  String? irrigationSystemName;

  IrrigationSystem({
    this.irrigationId,
    this.irrigationSystemName,
  });

  factory IrrigationSystem.fromJson(Map<String, dynamic> json) =>
      IrrigationSystem(
        irrigationId: json["irrigationId"],
        irrigationSystemName: json["irrigationSystemName"],
      );

  Map<String, dynamic> toJson() => {
        "irrigationId": irrigationId,
        "irrigationSystemName": irrigationSystemName,
      };
  @override
  bool operator ==(other) {
    return other is IrrigationSystem && irrigationId == other.irrigationId;
  }

  @override
  int get hashCode => irrigationId.hashCode;
}

class SoilClassification {
  int? soilClassificationId;
  String? soilClassificationName;

  SoilClassification({
    this.soilClassificationId,
    this.soilClassificationName,
  });

  factory SoilClassification.fromJson(Map<String, dynamic> json) =>
      SoilClassification(
        soilClassificationId: json["soilClassificationId"],
        soilClassificationName: json["soilClassificationName"],
      );

  Map<String, dynamic> toJson() => {
        "soilClassificationId": soilClassificationId,
        "soilClassificationName": soilClassificationName,
      };

  @override
  bool operator ==(other) {
    return other is SoilClassification &&
        soilClassificationId == other.soilClassificationId;
  }

  @override
  int get hashCode => soilClassificationId.hashCode;
}

class SourceOfWater {
  int? sourceOfWaterId;
  String? sourceOfWaterName;

  SourceOfWater({
    this.sourceOfWaterId,
    this.sourceOfWaterName,
  });

  factory SourceOfWater.fromJson(Map<String, dynamic> json) => SourceOfWater(
        sourceOfWaterId: json["sourceOfWaterId"],
        sourceOfWaterName: json["sourceOfWaterName"],
      );

  Map<String, dynamic> toJson() => {
        "sourceOfWaterId": sourceOfWaterId,
        "sourceOfWaterName": sourceOfWaterName,
      };
  @override
  bool operator ==(other) {
    return other is SourceOfWater && sourceOfWaterId == other.sourceOfWaterId;
  }

  @override
  int get hashCode => sourceOfWaterId.hashCode;
}
