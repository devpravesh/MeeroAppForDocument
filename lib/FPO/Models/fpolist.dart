// To parse this JSON data, do
//
//     final fpoListModel = fpoListModelFromJson(jsonString);

import 'dart:convert';

FpoListModel fpoListModelFromJson(String str) =>
    FpoListModel.fromJson(json.decode(str));

String fpoListModelToJson(FpoListModel data) => json.encode(data.toJson());

class FpoListModel {
  String? status;
  List<Fpo>? fpo;

  FpoListModel({
    this.status,
    this.fpo,
  });

  factory FpoListModel.fromJson(Map<String, dynamic> json) => FpoListModel(
        status: json["status"],
        fpo: json["fpo"] == null
            ? []
            : List<Fpo>.from(json["fpo"]!.map((x) => Fpo.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "fpo":
            fpo == null ? [] : List<dynamic>.from(fpo!.map((x) => x.toJson())),
      };
}

class Fpo {
  int? fpoId;
  String? fpoName;

  Fpo({
    this.fpoId,
    this.fpoName,
  });

  factory Fpo.fromJson(Map<String, dynamic> json) => Fpo(
        fpoId: json["fpoId"],
        fpoName: json["fpoName"],
      );

  Map<String, dynamic> toJson() => {
        "fpoId": fpoId,
        "fpoName": fpoName,
      };
}
