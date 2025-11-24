// To parse this JSON data, do
//
//     final farmblockAndCropVarietyModel = farmblockAndCropVarietyModelFromJson(jsonString);

import 'dart:convert';

FarmblockAndCropVarietyModel farmblockAndCropVarietyModelFromJson(String str) =>
    FarmblockAndCropVarietyModel.fromJson(json.decode(str));

String farmblockAndCropVarietyModelToJson(FarmblockAndCropVarietyModel data) =>
    json.encode(data.toJson());

class FarmblockAndCropVarietyModel {
  String? status;
  List<FarmBlock>? farmBlock;

  FarmblockAndCropVarietyModel({
    this.status,
    this.farmBlock,
  });

  factory FarmblockAndCropVarietyModel.fromJson(Map<String, dynamic> json) =>
      FarmblockAndCropVarietyModel(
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
  List<CropVariety>? cropVariety;

  FarmBlock({
    this.farmBlockId,
    this.farmBlockExtension,
    this.acerage,
    this.cityName,
    this.cropVariety,
  });

  factory FarmBlock.fromJson(Map<String, dynamic> json) => FarmBlock(
        farmBlockId: json["farmBlockId"],
        farmBlockExtension: json["farmBlockExtension"],
        acerage: json["acerage"],
        cityName: json["cityName"],
        cropVariety: json["cropVariety"] == null
            ? []
            : List<CropVariety>.from(
                json["cropVariety"]!.map((x) => CropVariety.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "farmBlockId": farmBlockId,
        "farmBlockExtension": farmBlockExtension,
        "acerage": acerage,
        "cityName": cityName,
        "cropVariety": cropVariety == null
            ? []
            : List<dynamic>.from(cropVariety!.map((x) => x.toJson())),
      };
}

class CropVariety {
  int? id;
  String? cropVarietyName;

  CropVariety({
    this.id,
    this.cropVarietyName,
  });

  factory CropVariety.fromJson(Map<String, dynamic> json) => CropVariety(
        id: json["id"],
        cropVarietyName: json["cropVarietyName"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "cropVarietyName": cropVarietyName,
      };

  @override
  int get hashCode {
    // Combine the hash codes of the fields you want to include in the hash
    return id.hashCode ^ cropVarietyName.hashCode;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CropVariety &&
        other.id == id &&
        other.cropVarietyName == cropVarietyName;
  }
}
