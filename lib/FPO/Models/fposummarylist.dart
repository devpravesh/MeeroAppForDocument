// To parse this JSON data, do
//
//     final fpoSummaryListModel = fpoSummaryListModelFromJson(jsonString);

import 'dart:convert';

FpoSummaryListModel fpoSummaryListModelFromJson(String str) =>
    FpoSummaryListModel.fromJson(json.decode(str));

String fpoSummaryListModelToJson(FpoSummaryListModel data) =>
    json.encode(data.toJson());

class FpoSummaryListModel {
  String? status;
  List<FPO>? farmer;

  FpoSummaryListModel({
    this.status,
    this.farmer,
  });

  factory FpoSummaryListModel.fromJson(Map<String, dynamic> json) =>
      FpoSummaryListModel(
        status: json["status"],
        farmer: json["farmer"] == null
            ? []
            : List<FPO>.from(json["farmer"]!.map((x) => FPO.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "farmer": farmer == null
            ? []
            : List<dynamic>.from(farmer!.map((x) => x.toJson())),
      };
}

class FPO {
  String? title;
  String? companyCode;
  int? id;
  String? recType;

  FPO({
    this.title,
    this.companyCode,
    this.id,
    this.recType,
  });

  factory FPO.fromJson(Map<String, dynamic> json) => FPO(
        title: json["title"],
        companyCode: json["companyCode"],
        id: json["id"],
        recType: json["recType"],
      );

  Map<String, dynamic> toJson() => {
        "title": title,
        "companyCode": companyCode,
        "id": id,
        "recType": recType,
      };
}
