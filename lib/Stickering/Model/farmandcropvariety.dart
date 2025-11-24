// To parse this JSON data, do
//
//     final farmerCropPackhouseModel = farmerCropPackhouseModelFromJson(jsonString);

import 'dart:convert';

FarmerCropPackhouseModel farmerCropPackhouseModelFromJson(String str) =>
    FarmerCropPackhouseModel.fromJson(json.decode(str));

String farmerCropPackhouseModelToJson(FarmerCropPackhouseModel data) =>
    json.encode(data.toJson());

class FarmerCropPackhouseModel {
  FarmerCropPackhouseModel({
    required this.status,
    required this.farmers,
    required this.crops,
    required this.packhouses,
  });

  String status;
  List<Farmer> farmers;
  List<Crop> crops;
  List<Packhouse> packhouses;

  factory FarmerCropPackhouseModel.fromJson(Map<String, dynamic> json) =>
      FarmerCropPackhouseModel(
        status: json["status"],
        farmers:
            List<Farmer>.from(json["farmers"].map((x) => Farmer.fromJson(x))),
        crops: List<Crop>.from(json["crops"].map((x) => Crop.fromJson(x))),
        packhouses: List<Packhouse>.from(
            json["packhouses"].map((x) => Packhouse.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "farmers": List<dynamic>.from(farmers.map((x) => x.toJson())),
        "crops": List<dynamic>.from(crops.map((x) => x.toJson())),
        "packhouses": List<dynamic>.from(packhouses.map((x) => x.toJson())),
      };
}

class Crop {
  Crop({
    required this.cropId,
    required this.cropName,
    required this.cropvariety,
  });

  int cropId;
  String cropName;
  List<Cropvariety> cropvariety;

  factory Crop.fromJson(Map<String, dynamic> json) => Crop(
        cropId: json["cropId"],
        cropName: json["cropName"],
        cropvariety: List<Cropvariety>.from(
            json["cropvariety"].map((x) => Cropvariety.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "cropId": cropId,
        "cropName": cropName,
        "cropvariety": List<dynamic>.from(cropvariety.map((x) => x.toJson())),
      };
}

class Cropvariety {
  Cropvariety({
    required this.cropVarietyId,
    required this.cropVarietyName,
  });

  int cropVarietyId;
  String cropVarietyName;

  factory Cropvariety.fromJson(Map<String, dynamic> json) => Cropvariety(
        cropVarietyId: json["cropVarietyId"],
        cropVarietyName: json["cropVarietyName"],
      );

  Map<String, dynamic> toJson() => {
        "cropVarietyId": cropVarietyId,
        "cropVarietyName": cropVarietyName,
      };
}

class Farmer {
  Farmer({
    required this.farmerId,
    required this.salutation,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.farmblocks,
  });

  int farmerId;
  String salutation;
  String firstName;
  String middleName;
  String lastName;
  List<Farmblock> farmblocks;

  factory Farmer.fromJson(Map<String, dynamic> json) => Farmer(
        farmerId: json["farmerId"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleName: json["middleName"] ?? "",
        lastName: json["lastName"],
        farmblocks: List<Farmblock>.from(
            json["farmblocks"].map((x) => Farmblock.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "farmerId": farmerId,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "farmblocks": List<dynamic>.from(farmblocks.map((x) => x.toJson())),
      };
}

class Farmblock {
  Farmblock({
    required this.farmBlockId,
    required this.farmBlockExtension,
  });

  int farmBlockId;
  String farmBlockExtension;

  factory Farmblock.fromJson(Map<String, dynamic> json) => Farmblock(
        farmBlockId: json["farmBlockId"],
        farmBlockExtension: json["farmBlockExtension"],
      );

  Map<String, dynamic> toJson() => {
        "farmBlockId": farmBlockId,
        "farmBlockExtension": farmBlockExtension,
      };
}

class Packhouse {
  Packhouse({
    required this.packhouseId,
    required this.packhouseName,
  });

  int packhouseId;
  String packhouseName;

  factory Packhouse.fromJson(Map<String, dynamic> json) => Packhouse(
        packhouseId: json["packhouseId"],
        packhouseName: json["packhouseName"],
      );

  Map<String, dynamic> toJson() => {
        "packhouseId": packhouseId,
        "packhouseName": packhouseName,
      };
}
