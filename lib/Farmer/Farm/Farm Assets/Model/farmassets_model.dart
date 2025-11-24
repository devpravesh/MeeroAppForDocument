// To parse this JSON data, do
//
//     final farmAssetsModel = farmAssetsModelFromJson(jsonString);

import 'dart:convert';

FarmAssetsModel farmAssetsModelFromJson(String str) =>
    FarmAssetsModel.fromJson(json.decode(str));

String farmAssetsModelToJson(FarmAssetsModel data) =>
    json.encode(data.toJson());

class FarmAssetsModel {
  String? status;
  List<Assets>? data;

  FarmAssetsModel({
    this.status,
    this.data,
  });

  factory FarmAssetsModel.fromJson(Map<String, dynamic> json) =>
      FarmAssetsModel(
        status: json["status"],
        data: json["data"] == null
            ? []
            : List<Assets>.from(json["data"]!.map((x) => Assets.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Assets {
  int? farmAssetsId;
  String? farmAssetsName;

  Assets({
    this.farmAssetsId,
    this.farmAssetsName,
  });

  factory Assets.fromJson(Map<String, dynamic> json) => Assets(
        farmAssetsId: json["farmAssetsId"],
        farmAssetsName: json["farmAssetsName"],
      );

  Map<String, dynamic> toJson() => {
        "farmAssetsId": farmAssetsId,
        "farmAssetsName": farmAssetsName,
      };
}
