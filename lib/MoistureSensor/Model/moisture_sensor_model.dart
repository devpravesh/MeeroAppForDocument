// To parse this JSON data, do
//
//     final moistureSensorModel = moistureSensorModelFromJson(jsonString);

import 'dart:convert';

MoistureSensorModel moistureSensorModelFromJson(String str) =>
    MoistureSensorModel.fromJson(json.decode(str));

String moistureSensorModelToJson(MoistureSensorModel data) =>
    json.encode(data.toJson());

class MoistureSensorModel {
  String? status;
  List<FarmBlockGateway>? farmBlockGateway;
  bool? lastPage;

  MoistureSensorModel({
    this.status,
    this.farmBlockGateway,
    this.lastPage,
  });

  factory MoistureSensorModel.fromJson(Map<String, dynamic> json) =>
      MoistureSensorModel(
        status: json["status"],
        farmBlockGateway: json["farmBlockGateway"] == null
            ? []
            : List<FarmBlockGateway>.from(json["farmBlockGateway"]!
                .map((x) => FarmBlockGateway.fromJson(x))),
        lastPage: json["last_page"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "farmBlockGateway": farmBlockGateway == null
            ? []
            : List<dynamic>.from(farmBlockGateway!.map((x) => x.toJson())),
        "last_page": lastPage,
      };
}

class FarmBlockGateway {
  int? id;
  int? farmerId;
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;
  String? farmBlockExtension;
  String? nodeName;
  DateTime? installationDate;
  String? gatewayId;
  dynamic referenceNo;
  String? simNo;
  String? simMobileNo;
  String? latitude;
  String? longitude;
  dynamic sensor1Depth;
  dynamic sensor2Depth;
  dynamic sensor3Depth;
  int? createBy;
  DateTime? createDate;
  String? createIp;
  dynamic updateBy;
  DateTime? updateDate;
  dynamic updateIp;
  int? companyFarmerId;
  String? location;

  FarmBlockGateway({
    this.id,
    this.farmerId,
    this.salutation,
    this.firstName,
    this.middleName,
    this.lastName,
    this.farmBlockExtension,
    this.nodeName,
    this.installationDate,
    this.gatewayId,
    this.referenceNo,
    this.simNo,
    this.simMobileNo,
    this.latitude,
    this.longitude,
    this.sensor1Depth,
    this.sensor2Depth,
    this.sensor3Depth,
    this.createBy,
    this.createDate,
    this.createIp,
    this.updateBy,
    this.updateDate,
    this.updateIp,
    this.companyFarmerId,
    this.location,
  });

  factory FarmBlockGateway.fromJson(Map<String, dynamic> json) =>
      FarmBlockGateway(
        id: json["id"],
        farmerId: json["farmerId"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleName: json["middleName"],
        lastName: json["lastName"],
        farmBlockExtension: json["farmBlockExtension"],
        nodeName: json["nodeName"],
        installationDate: json["installationDate"] == null
            ? null
            : DateTime.parse(json["installationDate"]),
        gatewayId: json["gatewayId"],
        referenceNo: json["referenceNo"],
        simNo: json["simNo"],
        simMobileNo: json["simMobileNo"],
        latitude: json["latitude"],
        longitude: json["longitude"],
        sensor1Depth: json["sensor1Depth"],
        sensor2Depth: json["sensor2Depth"],
        sensor3Depth: json["sensor3Depth"],
        createBy: json["createBy"],
        createDate: json["createDate"] == null
            ? null
            : DateTime.parse(json["createDate"]),
        createIp: json["createIP"],
        updateBy: json["updateBy"],
        updateDate: json["updateDate"] == null
            ? null
            : DateTime.parse(json["updateDate"]),
        updateIp: json["updateIP"],
        companyFarmerId: json["companyFarmerId"],
        location: json["location"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "farmerId": farmerId,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "farmBlockExtension": farmBlockExtension,
        "nodeName": nodeName,
        "installationDate":
            "${installationDate!.year.toString().padLeft(4, '0')}-${installationDate!.month.toString().padLeft(2, '0')}-${installationDate!.day.toString().padLeft(2, '0')}",
        "gatewayId": gatewayId,
        "referenceNo": referenceNo,
        "simNo": simNo,
        "simMobileNo": simMobileNo,
        "latitude": latitude,
        "longitude": longitude,
        "sensor1Depth": sensor1Depth,
        "sensor2Depth": sensor2Depth,
        "sensor3Depth": sensor3Depth,
        "createBy": createBy,
        "createDate": createDate?.toIso8601String(),
        "createIP": createIp,
        "updateBy": updateBy,
        "updateDate": updateDate?.toIso8601String(),
        "updateIP": updateIp,
        "companyFarmerId": companyFarmerId,
        "location": location,
      };
}
