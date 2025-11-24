// To parse this JSON data, do
//
//     final farmerDetailModel = farmerDetailModelFromJson(jsonString);

import 'dart:convert';

FarmerDetailModel farmerDetailModelFromJson(String str) =>
    FarmerDetailModel.fromJson(json.decode(str));

String farmerDetailModelToJson(FarmerDetailModel data) =>
    json.encode(data.toJson());

class FarmerDetailModel {
  String? status;
  Farmer? farmer;
  List<FarmBlock>? farmBlock;

  FarmerDetailModel({
    this.status,
    this.farmer,
    this.farmBlock,
  });

  factory FarmerDetailModel.fromJson(Map<String, dynamic> json) =>
      FarmerDetailModel(
        status: json["status"],
        farmer: json["farmer"] == null ? null : Farmer.fromJson(json["farmer"]),
        farmBlock: json["farmBlock"] == null
            ? []
            : List<FarmBlock>.from(
                json["farmBlock"]!.map((x) => FarmBlock.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "farmer": farmer?.toJson(),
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

  FarmBlock({
    this.farmBlockId,
    this.farmBlockExtension,
    this.acerage,
    this.cityName,
  });

  factory FarmBlock.fromJson(Map<String, dynamic> json) => FarmBlock(
        farmBlockId: json["farmBlockId"],
        farmBlockExtension: json["farmBlockExtension"],
        acerage: json["acerage"],
        cityName: json["cityName"],
      );

  Map<String, dynamic> toJson() => {
        "farmBlockId": farmBlockId,
        "farmBlockExtension": farmBlockExtension,
        "acerage": acerage,
        "cityName": cityName,
      };
}

class Farmer {
  int? farmerId;
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;
  String? fatherSalutation;
  String? fatherFirstName;
  String? fatherMiddleName;
  String? fatherLastName;
  String? mobile;
  String? emailId;
  DateTime? birthDate;
  String? street1;
  String? street2;
  int? countryId;
  String? countryName;
  int? stateId;
  String? stateName;
  int? cityId;
  String? cityName;
  int? pincodeId;
  String? pincodeName;
  dynamic giNo;
  int? educationLevelId;
  String? educationLevelName;
  int? farmerTypeId;
  String? farmerTypeName;
  String? totalAcreage;
  String? filePath;

  Farmer({
    this.farmerId,
    this.salutation,
    this.firstName,
    this.middleName,
    this.lastName,
    this.fatherSalutation,
    this.fatherFirstName,
    this.fatherMiddleName,
    this.fatherLastName,
    this.mobile,
    this.emailId,
    this.birthDate,
    this.street1,
    this.street2,
    this.countryId,
    this.countryName,
    this.stateId,
    this.stateName,
    this.cityId,
    this.cityName,
    this.pincodeId,
    this.pincodeName,
    this.giNo,
    this.educationLevelId,
    this.educationLevelName,
    this.farmerTypeId,
    this.farmerTypeName,
    this.totalAcreage,
    this.filePath,
  });

  factory Farmer.fromJson(Map<String, dynamic> json) => Farmer(
        farmerId: json["farmerId"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleName: json["middleName"],
        lastName: json["lastName"],
        fatherSalutation: json["fatherSalutation"],
        fatherFirstName: json["fatherFirstName"],
        fatherMiddleName: json["fatherMiddleName"],
        fatherLastName: json["fatherLastName"],
        mobile: json["mobile"],
        emailId: json["emailId"],
        birthDate: json["birthDate"] == null
            ? null
            : DateTime.parse(json["birthDate"]),
        street1: json["street1"],
        street2: json["street2"],
        countryId: json["countryId"],
        countryName: json["countryName"],
        stateId: json["stateId"],
        stateName: json["stateName"],
        cityId: json["cityId"],
        cityName: json["cityName"],
        pincodeId: json["pincodeId"],
        pincodeName: json["pincodeName"],
        giNo: json["giNo"],
        educationLevelId: json["educationLevelId"],
        educationLevelName: json["educationLevelName"],
        farmerTypeId: json["farmerTypeId"],
        farmerTypeName: json["farmerTypeName"],
        totalAcreage: json["totalAcreage"],
        filePath: json["filePath"],
      );

  Map<String, dynamic> toJson() => {
        "farmerId": farmerId,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "fatherSalutation": fatherSalutation,
        "fatherFirstName": fatherFirstName,
        "fatherMiddleName": fatherMiddleName,
        "fatherLastName": fatherLastName,
        "mobile": mobile,
        "emailId": emailId,
        "birthDate":
            "${birthDate!.year.toString().padLeft(4, '0')}-${birthDate!.month.toString().padLeft(2, '0')}-${birthDate!.day.toString().padLeft(2, '0')}",
        "street1": street1,
        "street2": street2,
        "countryId": countryId,
        "countryName": countryName,
        "stateId": stateId,
        "stateName": stateName,
        "cityId": cityId,
        "cityName": cityName,
        "pincodeId": pincodeId,
        "pincodeName": pincodeName,
        "giNo": giNo,
        "educationLevelId": educationLevelId,
        "educationLevelName": educationLevelName,
        "farmerTypeId": farmerTypeId,
        "farmerTypeName": farmerTypeName,
        "totalAcreage": totalAcreage,
        "filePath": filePath,
      };
}
