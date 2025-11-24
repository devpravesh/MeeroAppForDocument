// To parse this JSON data, do
//
//     final loginModel = loginModelFromJson(jsonString);

import 'dart:convert';

LoginModel loginModelFromJson(String str) =>
    LoginModel.fromJson(json.decode(str));

String loginModelToJson(LoginModel data) => json.encode(data.toJson());

class LoginModel {
  String? status;
  int? userId;
  int? companyId;
  int? farmerId;
  String? userName;
  dynamic companyTitle;
  String? salutation;
  String? firstName;
  String? lastName;
  String? apiToken;
  List<MoistureSensorsGateway>? moistureSensorsGateways;
  bool? isMeeroSureOpted;
  String? dataEntryAt;
  bool? isMoistureSensorOpted;
  bool? isSoilTestKitOpted;
  int? role;
  bool? isFPO;
  bool? isBMCOpted;
  String? rolename;
  int? nftStatus;
  String? walletAddress;
  String? cidHash;
  int? isFPOManagementUser;
  bool? isCompanyWebsiteMapped;
  bool? isPaymentApplicable;
  int? paymentDueDays;
  int? linkingRequestPending;
  LoginModel(
      {this.status,
      this.userId,
      this.companyId,
      this.farmerId,
      this.userName,
      this.companyTitle,
      this.salutation,
      this.firstName,
      this.lastName,
      this.apiToken,
      this.moistureSensorsGateways,
      this.isMeeroSureOpted,
      this.dataEntryAt,
      this.isMoistureSensorOpted,
      this.isSoilTestKitOpted,
      this.role,
      this.isFPO,
      this.isBMCOpted,
      this.rolename,
      this.nftStatus,
      this.walletAddress,
      this.cidHash,
      this.isFPOManagementUser,
      this.isCompanyWebsiteMapped,
      this.isPaymentApplicable,
      this.paymentDueDays,
      this.linkingRequestPending});

  factory LoginModel.fromJson(Map<String, dynamic> json) => LoginModel(
        status: json["status"],
        userId: json["userId"],
        companyId: json["companyId"],
        farmerId: json["farmerId"],
        userName: json["userName"],
        companyTitle: json["companyTitle"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        lastName: json["lastName"],
        apiToken: json["api-token"],
        moistureSensorsGateways: json["moistureSensorsGateways"] != null
            ? List<MoistureSensorsGateway>.from(json["moistureSensorsGateways"]
                .map((x) => MoistureSensorsGateway.fromJson(x)))
            : [],
        isMeeroSureOpted: json["isMeeroSureOpted"],
        dataEntryAt: json["dataEntryAt"],
        isMoistureSensorOpted: json["isMoistureSensorOpted"],
        isSoilTestKitOpted: json["isSoilTestKitOpted"],
        role: json["role"],
        isFPO: json["isFPO"],
        isBMCOpted: json["isBMCOpted"],
        rolename: json["rolename"],
        nftStatus: json["nftStatus"],
        walletAddress: json["walletAddress"],
        cidHash: json["cidHash"],
        isFPOManagementUser: json["isFPOManagementUser"],
        isCompanyWebsiteMapped: json["isCompanyWebsiteMapped"],
        isPaymentApplicable: json["isPaymentApplicable"],
        paymentDueDays: json["paymentDueDays"],
        linkingRequestPending: json["linkingRequestPending"] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "userId": userId,
        "companyId": companyId,
        "farmerId": farmerId,
        "userName": userName,
        "companyTitle": companyTitle,
        "salutation": salutation,
        "firstName": firstName,
        "lastName": lastName,
        "api-token": apiToken,
        "moistureSensorsGateways": moistureSensorsGateways != null
            ? List<dynamic>.from(
                moistureSensorsGateways!.map((x) => x.toJson()))
            : [],
        "isMeeroSureOpted": isMeeroSureOpted,
        "dataEntryAt": dataEntryAt,
        "isMoistureSensorOpted": isMoistureSensorOpted,
        "isSoilTestKitOpted": isSoilTestKitOpted,
        "role": role,
        "isFPO": isFPO,
        "isBMCOpted": isBMCOpted,
        "rolename": rolename,
        "nftStatus": nftStatus,
        "walletAddress": walletAddress,
        "cidHash": cidHash,
        "isFPOManagementUser": isFPOManagementUser,
        "isCompanyWebsiteMapped": isCompanyWebsiteMapped,
        "isPaymentApplicable": isPaymentApplicable,
        "paymentDueDays": paymentDueDays,
        "linkingRequestPending": linkingRequestPending,
      };
}

class MoistureSensorsGateway {
  String? title;
  String? shortName;
  String? salutation;
  String? firstName;
  String? middleNAme;
  String? lastName;
  String? mobile;
  String? location;
  int? farmBlockId;
  String? farmBlockName;
  String? farmBlockNameView;
  String? nodeName;
  String? gatewayId;
  String? referenceNo;
  String? latitude;
  String? longitude;
  String? sensor1Depth;
  String? sensor2Depth;
  String? sensor3Depth;
  String? isPaymentPending;

  MoistureSensorsGateway({
    this.title,
    this.shortName,
    this.salutation,
    this.firstName,
    this.middleNAme,
    this.lastName,
    this.mobile,
    this.location,
    this.farmBlockId,
    this.farmBlockName,
    this.gatewayId,
    this.referenceNo,
    this.latitude,
    this.longitude,
    this.sensor1Depth,
    this.sensor2Depth,
    this.sensor3Depth,
    this.farmBlockNameView,
    this.nodeName,
    this.isPaymentPending,
  });

  factory MoistureSensorsGateway.fromJson(Map<String, dynamic> json) =>
      MoistureSensorsGateway(
        title: json["title"],
        shortName: json["shortName"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleNAme: json["middleNAme"],
        lastName: json["lastName"],
        mobile: json["mobile"],
        location: json["location"],
        farmBlockId: json["farmBlockId"],
        farmBlockName: json["farmBlockName"],
        gatewayId: json["gatewayId"],
        referenceNo: json["referenceNo"],
        latitude: json["latitude"],
        longitude: json["longitude"],
        sensor1Depth: json["sensor1Depth"],
        sensor2Depth: json["sensor2Depth"],
        sensor3Depth: json["sensor3Depth"],
        farmBlockNameView: json["farmBlockNameView"],
        nodeName: json["nodeName"],
        isPaymentPending: json['isPaymentPending'],
      );

  Map<String, dynamic> toJson() => {
        "title": title,
        "shortName": shortName,
        "salutation": salutation,
        "firstName": firstName,
        "middleNAme": middleNAme,
        "lastName": lastName,
        "mobile": mobile,
        "location": location,
        "farmBlockId": farmBlockId,
        "farmBlockName": farmBlockName,
        "gatewayId": gatewayId,
        "referenceNo": referenceNo,
        "latitude": latitude,
        "longitude": longitude,
        "sensor1Depth": sensor1Depth,
        "sensor2Depth": sensor2Depth,
        "sensor3Depth": sensor3Depth,
        "farmBlockNameView": farmBlockNameView,
        "nodeName": nodeName,
        'isPaymentPending': isPaymentPending
      };
}
