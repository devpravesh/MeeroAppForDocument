// To parse this JSON data, do
//
//     final farmListModel = farmListModelFromJson(jsonString);

import 'dart:convert';

FarmListModel farmListModelFromJson(String str) =>
    FarmListModel.fromJson(json.decode(str));

String farmListModelToJson(FarmListModel data) => json.encode(data.toJson());

class FarmListResponse {
  final bool isSuccess;
  final String message;
  final FarmListModel? data; // Data model for success
  final dynamic error; // Error details

  FarmListResponse({
    required this.isSuccess,
    required this.message,
    this.data,
    this.error,
  });
}

class FarmListModel {
  String? status;
  List<FarmBlock>? farmBlock;

  FarmListModel({
    this.status,
    this.farmBlock,
  });

  factory FarmListModel.fromJson(Map<String, dynamic> json) => FarmListModel(
        status: json["status"],
        farmBlock: json["farmBlock"] == null
            ? []
            : List<FarmBlock>.from(
                json["farmBlock"]!.map((x) => FarmBlock.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "farmBlock": farmBlock == null
            ? []
            : List<dynamic>.from(farmBlock!.map((x) => x.toJson())),
      };
}

class FarmBlock {
  int? farmBlockId;
  String? farmBlockExtension;
  String? acerage;
  String? cityName;
  String? farmBlockName;
  String? isMoistureSensor;

  FarmBlock({
    this.farmBlockId,
    this.farmBlockExtension,
    this.acerage,
    this.cityName,
    this.farmBlockName,
    this.isMoistureSensor,
  });

  factory FarmBlock.fromJson(Map<String, dynamic> json) => FarmBlock(
        farmBlockId: json["farmBlockId"],
        farmBlockExtension: json["farmBlockExtension"],
        acerage: json["acerage"],
        cityName: json["cityName"],
        farmBlockName: json["farmBlockName"],
        isMoistureSensor: json["isMoistureSensor"],
      );

  Map<String, dynamic> toJson() => {
        "farmBlockId": farmBlockId,
        "farmBlockExtension": farmBlockExtension,
        "acerage": acerage,
        "cityName": cityName,
        "farmBlockName": farmBlockName,
        "isMoistureSensor": isMoistureSensor,
      };
}
