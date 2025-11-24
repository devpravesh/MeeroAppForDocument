// To parse this JSON data, do
//
//     final farmerIndexModel = farmerIndexModelFromJson(jsonString);

import 'dart:convert';

FarmerIndexModel farmerIndexModelFromJson(String str) =>
    FarmerIndexModel.fromJson(json.decode(str));

String farmerIndexModelToJson(FarmerIndexModel data) =>
    json.encode(data.toJson());

class FarmerIndexModel {
  String? status;
  List<Farmer>? farmer;
  bool? lastPage;

  FarmerIndexModel({
    this.status,
    this.farmer,
    this.lastPage,
  });

  factory FarmerIndexModel.fromJson(Map<String, dynamic> json) =>
      FarmerIndexModel(
        status: json["status"],
        farmer: json["farmer"] == null
            ? []
            : List<Farmer>.from(json["farmer"]!.map((x) => Farmer.fromJson(x))),
        lastPage: json["last_page"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "farmer": farmer == null
            ? []
            : List<dynamic>.from(farmer!.map((x) => x.toJson())),
        "last_page": lastPage,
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
  String? filePath;

  Farmer({
    this.farmerId,
    this.salutation,
    this.firstName,
    this.middleName,
    this.lastName,
    this.mobile,
    this.cityName,
    this.filePath,
  });

  factory Farmer.fromJson(Map<String, dynamic> json) => Farmer(
        farmerId: json["farmerId"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleName: json["middleName"],
        lastName: json["lastName"],
        mobile: json["mobile"],
        cityName: json["cityName"],
        filePath: json["filePath"],
      );

  Map<String, dynamic> toJson() => {
        "farmerId": farmerId,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "mobile": mobile,
        "cityName": cityName,
        "filePath": filePath,
      };
}
