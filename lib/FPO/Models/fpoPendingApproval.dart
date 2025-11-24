// To parse this JSON data, do
//
//     final fpoPendingApprovalModel = fpoPendingApprovalModelFromJson(jsonString);

import 'dart:convert';

FpoPendingApprovalModel fpoPendingApprovalModelFromJson(String str) =>
    FpoPendingApprovalModel.fromJson(json.decode(str));

String fpoPendingApprovalModelToJson(FpoPendingApprovalModel data) =>
    json.encode(data.toJson());

class FpoPendingApprovalModel {
  String? status;
  List<Company>? company;

  FpoPendingApprovalModel({
    this.status,
    this.company,
  });

  factory FpoPendingApprovalModel.fromJson(Map<String, dynamic> json) =>
      FpoPendingApprovalModel(
        status: json["status"],
        company: json["company"] == null
            ? []
            : List<Company>.from(
                json["company"]!.map((x) => Company.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "company": company == null
            ? []
            : List<dynamic>.from(company!.map((x) => x.toJson())),
      };
}

class Company {
  int? companyId;
  String? title;
  String? cityName;
  String? stateName;

  Company({
    this.companyId,
    this.title,
    this.cityName,
    this.stateName,
  });

  factory Company.fromJson(Map<String, dynamic> json) => Company(
        companyId: json["companyId"],
        title: json["title"],
        cityName: json["cityName"],
        stateName: json["stateName"],
      );

  Map<String, dynamic> toJson() => {
        "companyId": companyId,
        "title": title,
        "cityName": cityName,
        "stateName": stateName,
      };
}
