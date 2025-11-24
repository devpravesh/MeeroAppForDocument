// To parse this JSON data, do
//
//     final moistureSensorDetailModel = moistureSensorDetailModelFromJson(jsonString);

import 'dart:convert';

MoistureSensorDetailModel moistureSensorDetailModelFromJson(String str) =>
    MoistureSensorDetailModel.fromJson(json.decode(str));

String moistureSensorDetailModelToJson(MoistureSensorDetailModel data) =>
    json.encode(data.toJson());

class MoistureSensorDetailModel {
  String? status;
  GetDetailById? getDetailById;

  MoistureSensorDetailModel({
    this.status,
    this.getDetailById,
  });

  factory MoistureSensorDetailModel.fromJson(Map<String, dynamic> json) =>
      MoistureSensorDetailModel(
        status: json["status"],
        getDetailById: json["getDetailById"] == null
            ? null
            : GetDetailById.fromJson(json["getDetailById"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "getDetailById": getDetailById?.toJson(),
      };
}

class GetDetailById {
  int? id;
  int? farmerId;
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;
  String? farmBlockExtension;
  String? gatewayId;
  String? referenceNo;
  String? simNo;
  String? simMobileNo;
  String? latitude;
  String? longitude;
  String? sensor1Depth;
  String? sensor2Depth;
  String? sensor3Depth;
  String? nodeName;
  DateTime? installationDate;
  int? farmBlockId;
  List<Farmblock>? farmblocks;

  GetDetailById({
    this.id,
    this.farmerId,
    this.salutation,
    this.firstName,
    this.middleName,
    this.lastName,
    this.farmBlockExtension,
    this.gatewayId,
    this.referenceNo,
    this.simNo,
    this.simMobileNo,
    this.latitude,
    this.longitude,
    this.sensor1Depth,
    this.sensor2Depth,
    this.sensor3Depth,
    this.nodeName,
    this.installationDate,
    this.farmBlockId,
    this.farmblocks,
  });

  factory GetDetailById.fromJson(Map<String, dynamic> json) => GetDetailById(
        id: json["id"],
        farmerId: json["farmerId"],
        salutation: json["salutation"] ?? "",
        firstName: json["firstName"] ?? "",
        middleName: json["middleName"] ?? "",
        lastName: json["lastName"] ?? "",
        farmBlockExtension: json["farmBlockExtension"] ?? "",
        gatewayId: json["gatewayId"] ?? "",
        referenceNo: json["referenceNo"] ?? "",
        simNo: json["simNo"] ?? "",
        simMobileNo: json["simMobileNo"] ?? "",
        latitude: json["latitude"] ?? "",
        longitude: json["longitude"] ?? "",
        sensor1Depth: json["sensor1Depth"] ?? "",
        sensor2Depth: json["sensor2Depth"] ?? "",
        sensor3Depth: json["sensor3Depth"] ?? "",
        nodeName: json["nodeName"],
        installationDate: json["installationDate"] == null
            ? null
            : DateTime.parse(json["installationDate"]),
        farmBlockId: json["farmBlockId"],
        farmblocks: json["farmblocks"] == null
            ? []
            : List<Farmblock>.from(
                json["farmblocks"]!.map((x) => Farmblock.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "farmerId": farmerId,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "farmBlockExtension": farmBlockExtension,
        "gatewayId": gatewayId,
        "referenceNo": referenceNo,
        "simNo": simNo,
        "simMobileNo": simMobileNo,
        "latitude": latitude,
        "longitude": longitude,
        "sensor1Depth": sensor1Depth,
        "sensor2Depth": sensor2Depth,
        "sensor3Depth": sensor3Depth,
        "nodeName": nodeName,
        "installationDate":
            "${installationDate!.year.toString().padLeft(4, '0')}-${installationDate!.month.toString().padLeft(2, '0')}-${installationDate!.day.toString().padLeft(2, '0')}",
        "farmBlockId": farmBlockId,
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
