// To parse this JSON data, do
//
//     final farmerListModel = farmerListModelFromJson(jsonString);

import 'dart:convert';

FarmerListModel farmerListModelFromJson(String str) =>
    FarmerListModel.fromJson(json.decode(str));

String farmerListModelToJson(FarmerListModel data) =>
    json.encode(data.toJson());

class FarmerListModel {
  String? status;
  List<Farmer>? farmer;

  FarmerListModel({
    this.status,
    this.farmer,
  });

  factory FarmerListModel.fromJson(Map<String, dynamic> json) =>
      FarmerListModel(
        status: json["status"],
        farmer: json["farmer"] == null
            ? []
            : List<Farmer>.from(json["farmer"]!.map((x) => Farmer.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "farmer": farmer == null
            ? []
            : List<dynamic>.from(farmer!.map((x) => x.toJson())),
      };
}

class Farmer {
  int? farmerId;
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;
  String? mobile;
  String? cityName;
  List<Farmblock>? farmblocks;

  Farmer({
    this.farmerId,
    this.salutation,
    this.firstName,
    this.middleName,
    this.lastName,
    this.mobile,
    this.cityName,
    this.farmblocks,
  });

  factory Farmer.fromJson(Map<String, dynamic> json) => Farmer(
        farmerId: json["farmerId"],
        salutation: json["salutation"]!,
        firstName: json["firstName"],
        middleName: json["middleName"],
        lastName: json["lastName"],
        mobile: json["mobile"],
        cityName: json["cityName"],
        farmblocks: json["farmblocks"] == null
            ? []
            : List<Farmblock>.from(
                json["farmblocks"]!.map((x) => Farmblock.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "farmerId": farmerId,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "mobile": mobile,
        "cityName": cityName,
        "farmblocks": farmblocks == null
            ? []
            : List<dynamic>.from(farmblocks!.map((x) => x.toJson())),
      };
}

class Farmblock {
  int? farmBlockId;
  String? farmBlockExtension;

  Farmblock({
    this.farmBlockId,
    this.farmBlockExtension,
  });

  factory Farmblock.fromJson(Map<String, dynamic> json) => Farmblock(
        farmBlockId: json["farmBlockId"],
        farmBlockExtension: json["farmBlockExtension"],
      );

  Map<String, dynamic> toJson() => {
        "farmBlockId": farmBlockId,
        "farmBlockExtension": farmBlockExtension,
      };
}
