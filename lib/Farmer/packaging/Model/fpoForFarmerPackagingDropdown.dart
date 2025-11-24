// To parse this JSON data, do
//
//     final fpoForFarmerPackagingDropDownModel = fpoForFarmerPackagingDropDownModelFromJson(jsonString);

import 'dart:convert';

FpoForFarmerPackagingDropDownModel fpoForFarmerPackagingDropDownModelFromJson(
        String str) =>
    FpoForFarmerPackagingDropDownModel.fromJson(json.decode(str));

String fpoForFarmerPackagingDropDownModelToJson(
        FpoForFarmerPackagingDropDownModel data) =>
    json.encode(data.toJson());

class FpoForFarmerPackagingDropDownModel {
  String? status;
  List<Fpo>? fpo;
  List<FarmBlock>? farmBlock;

  FpoForFarmerPackagingDropDownModel({
    this.status,
    this.fpo,
    this.farmBlock,
  });

  factory FpoForFarmerPackagingDropDownModel.fromJson(
          Map<String, dynamic> json) =>
      FpoForFarmerPackagingDropDownModel(
        status: json["status"],
        fpo: json["fpo"] == null
            ? []
            : List<Fpo>.from(json["fpo"]!.map((x) => Fpo.fromJson(x))),
        farmBlock: json["farmBlock"] == null
            ? []
            : List<FarmBlock>.from(
                json["farmBlock"]!.map((x) => FarmBlock.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "fpo":
            fpo == null ? [] : List<dynamic>.from(fpo!.map((x) => x.toJson())),
        "farmBlock": farmBlock == null
            ? []
            : List<dynamic>.from(farmBlock!.map((x) => x.toJson())),
      };
}

class FarmBlock {
  int? farmBlockId;
  String? farmBlockExtension;

  FarmBlock({
    this.farmBlockId,
    this.farmBlockExtension,
  });

  factory FarmBlock.fromJson(Map<String, dynamic> json) => FarmBlock(
        farmBlockId: json["farmBlockId"],
        farmBlockExtension: json["farmBlockExtension"],
      );

  Map<String, dynamic> toJson() => {
        "farmBlockId": farmBlockId,
        "farmBlockExtension": farmBlockExtension,
      };
}

class Fpo {
  int? id;
  String? title;
  List<Crop>? crops;
  List<Packhouse>? packhouse;

  Fpo({
    this.id,
    this.title,
    this.crops,
    this.packhouse,
  });

  factory Fpo.fromJson(Map<String, dynamic> json) => Fpo(
        id: json["id"],
        title: json["title"],
        crops: json["crops"] == null
            ? []
            : List<Crop>.from(json["crops"]!.map((x) => Crop.fromJson(x))),
        packhouse: json["packhouse"] == null
            ? []
            : List<Packhouse>.from(
                json["packhouse"]!.map((x) => Packhouse.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "crops": crops == null
            ? []
            : List<dynamic>.from(crops!.map((x) => x.toJson())),
        "packhouse": packhouse == null
            ? []
            : List<dynamic>.from(packhouse!.map((x) => x.toJson())),
      };
}

class Crop {
  int? cropId;
  String? cropName;
  List<Cropvariety>? cropvariety;

  Crop({
    this.cropId,
    this.cropName,
    this.cropvariety,
  });

  factory Crop.fromJson(Map<String, dynamic> json) => Crop(
        cropId: json["cropId"],
        cropName: json["cropName"],
        cropvariety: json["cropvariety"] == null
            ? []
            : List<Cropvariety>.from(
                json["cropvariety"]!.map((x) => Cropvariety.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "cropId": cropId,
        "cropName": cropName,
        "cropvariety": cropvariety == null
            ? []
            : List<dynamic>.from(cropvariety!.map((x) => x.toJson())),
      };
  @override
  bool operator ==(other) {
    return other is Crop && other.cropId == cropId;
  }

  @override
  int get hashCode => cropId.hashCode;
}

class Cropvariety {
  int? cropVarietyId;
  String? cropVarietyName;
  int? expiryDay;

  Cropvariety({
    this.cropVarietyId,
    this.cropVarietyName,
    this.expiryDay,
  });

  factory Cropvariety.fromJson(Map<String, dynamic> json) => Cropvariety(
        cropVarietyId: json["cropVarietyId"],
        cropVarietyName: json["cropVarietyName"],
        expiryDay: json["expiryDay"],
      );

  Map<String, dynamic> toJson() => {
        "cropVarietyId": cropVarietyId,
        "cropVarietyName": cropVarietyName,
        "expiryDay": expiryDay,
      };
  @override
  bool operator ==(other) {
    return other is Cropvariety && other.cropVarietyId == cropVarietyId;
  }

  @override
  int get hashCode => cropVarietyId.hashCode;
}

class Packhouse {
  int? packhouseId;
  String? packhouseName;

  Packhouse({
    this.packhouseId,
    this.packhouseName,
  });

  factory Packhouse.fromJson(Map<String, dynamic> json) => Packhouse(
        packhouseId: json["packhouseId"],
        packhouseName: json["packhouseName"],
      );

  Map<String, dynamic> toJson() => {
        "packhouseId": packhouseId,
        "packhouseName": packhouseName,
      };
  @override
  bool operator ==(other) {
    return other is Packhouse && other.packhouseId == packhouseId;
  }

  @override
  int get hashCode => packhouseId.hashCode;
}
