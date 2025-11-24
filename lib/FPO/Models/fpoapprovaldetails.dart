// To parse this JSON data, do
//
//     final fpoApprovalDetailsModel = fpoApprovalDetailsModelFromJson(jsonString);

import 'dart:convert';

FpoApprovalDetailsModel fpoApprovalDetailsModelFromJson(String str) =>
    FpoApprovalDetailsModel.fromJson(json.decode(str));

String fpoApprovalDetailsModelToJson(FpoApprovalDetailsModel data) =>
    json.encode(data.toJson());

class FpoApprovalDetailsModel {
  String? status;
  Company? company;

  FpoApprovalDetailsModel({
    this.status,
    this.company,
  });

  factory FpoApprovalDetailsModel.fromJson(Map<String, dynamic> json) =>
      FpoApprovalDetailsModel(
        status: json["status"],
        company:
            json["company"] == null ? null : Company.fromJson(json["company"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "company": company?.toJson(),
      };
}

class Company {
  int? companyId;
  String? title;
  String? loginId;
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;
  dynamic gender;
  String? mobile;
  String? emailId;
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
  dynamic cinNo;
  DateTime? establishmentDate;
  String? gstin;
  String? pan;
  dynamic licenseNo;
  String? bankName;
  String? accountHolderName;
  String? accountNo;
  String? ifscCode;
  String? branchName;
  String? filePath;
  String? idProofFilePath;
  String? rcFilePath;

  Company({
    this.companyId,
    this.title,
    this.loginId,
    this.salutation,
    this.firstName,
    this.middleName,
    this.lastName,
    this.gender,
    this.mobile,
    this.emailId,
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
    this.cinNo,
    this.establishmentDate,
    this.gstin,
    this.pan,
    this.licenseNo,
    this.bankName,
    this.accountHolderName,
    this.accountNo,
    this.ifscCode,
    this.branchName,
    this.filePath,
    this.idProofFilePath,
    this.rcFilePath,
  });

  factory Company.fromJson(Map<String, dynamic> json) => Company(
        companyId: json["companyId"],
        title: json["title"],
        loginId: json["loginId"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleName: json["middleName"],
        lastName: json["lastName"],
        gender: json["gender"],
        mobile: json["mobile"],
        emailId: json["emailId"],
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
        cinNo: json["cinNo"],
        establishmentDate: json["establishmentDate"] == null
            ? null
            : DateTime.parse(json["establishmentDate"]),
        gstin: json["gstin"],
        pan: json["pan"],
        licenseNo: json["licenseNo"],
        bankName: json["bankName"],
        accountHolderName: json["accountHolderName"],
        accountNo: json["accountNo"],
        ifscCode: json["ifscCode"],
        branchName: json["branchName"],
        filePath: json["filePath"],
        idProofFilePath: json["idProofFilePath"],
        rcFilePath: json["rcFilePath"],
      );

  Map<String, dynamic> toJson() => {
        "companyId": companyId,
        "title": title,
        "loginId": loginId,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "gender": gender,
        "mobile": mobile,
        "emailId": emailId,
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
        "cinNo": cinNo,
        "establishmentDate":
            "${establishmentDate!.year.toString().padLeft(4, '0')}-${establishmentDate!.month.toString().padLeft(2, '0')}-${establishmentDate!.day.toString().padLeft(2, '0')}",
        "gstin": gstin,
        "pan": pan,
        "licenseNo": licenseNo,
        "bankName": bankName,
        "accountHolderName": accountHolderName,
        "accountNo": accountNo,
        "ifscCode": ifscCode,
        "branchName": branchName,
        "filePath": filePath,
        "idProofFilePath": idProofFilePath,
        "rcFilePath": rcFilePath,
      };
}
