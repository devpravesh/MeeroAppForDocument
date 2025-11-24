// To parse this JSON data, do
//
//     final aadharDetailsModel = aadharDetailsModelFromJson(jsonString);

import 'dart:convert';

AadharDetailsModel aadharDetailsModelFromJson(String str) =>
    AadharDetailsModel.fromJson(json.decode(str));

String aadharDetailsModelToJson(AadharDetailsModel data) =>
    json.encode(data.toJson());

class AadharDetailsModel {
  String? status;
  Data? data;
  dynamic msg;

  AadharDetailsModel({
    this.status,
    this.data,
    this.msg,
  });

  factory AadharDetailsModel.fromJson(Map<String, dynamic> json) =>
      AadharDetailsModel(
        status: json["status"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
        msg: json["msg"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "data": data?.toJson(),
        "msg": msg,
      };
}

class Data {
  int? farmerId;
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;
  String? aadharNo;
  String? mobile;
  String? emailId;
  dynamic birthDate;
  String? gender;
  String? addressId;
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
  String? filePath;
  String? companyId;
  String? companyName;

  Data({
    this.farmerId,
    this.salutation,
    this.firstName,
    this.middleName,
    this.lastName,
    this.aadharNo,
    this.mobile,
    this.emailId,
    this.birthDate,
    this.gender,
    this.addressId,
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
    this.filePath,
    this.companyId,
    this.companyName,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        farmerId: json["farmerId"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleName: json["middleName"],
        lastName: json["lastName"],
        aadharNo: json["aadharNo"],
        mobile: json["mobile"],
        emailId: json["emailId"],
        birthDate: json["birthDate"] == null
            ? null
            : DateTime.parse(json["birthDate"]),
        gender: json["gender"],
        addressId: json["addressId"],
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
        filePath: json["filePath"],
        companyId: json["companyId"].toString(),
        companyName: json["companyName"],
      );

  Map<String, dynamic> toJson() => {
        "farmerId": farmerId,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "aadharNo": aadharNo,
        "mobile": mobile,
        "emailId": emailId,
        "birthDate":
            "${birthDate!.year.toString().padLeft(4, '0')}-${birthDate!.month.toString().padLeft(2, '0')}-${birthDate!.day.toString().padLeft(2, '0')}",
        "gender": gender,
        "addressId": addressId,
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
        "filePath": filePath,
        "companyId": companyId,
        "companyName": companyName,
      };
}
