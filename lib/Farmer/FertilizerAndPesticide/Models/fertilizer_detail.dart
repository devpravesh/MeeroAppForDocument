// To parse this JSON data, do
//
//     final fertilizerDetailModel = fertilizerDetailModelFromJson(jsonString);

import 'dart:convert';

FertilizerDetailModel fertilizerDetailModelFromJson(String str) =>
    FertilizerDetailModel.fromJson(json.decode(str));

String fertilizerDetailModelToJson(FertilizerDetailModel data) =>
    json.encode(data.toJson());

class FertilizerDetailModel {
  String? status;
  List<ViewById>? viewById;

  FertilizerDetailModel({
    this.status,
    this.viewById,
  });

  factory FertilizerDetailModel.fromJson(Map<String, dynamic> json) =>
      FertilizerDetailModel(
        status: json["status"],
        viewById: json["viewById"] == null
            ? []
            : List<ViewById>.from(
                json["viewById"]!.map((x) => ViewById.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "viewById": viewById == null
            ? []
            : List<dynamic>.from(viewById!.map((x) => x.toJson())),
      };
}

class ViewById {
  int? id;
  String? farmer;
  String? farmBlock;
  String? cropVarietyName;
  String? recordType;
  DateTime? consumptionDate;
  String? consumptionDateLang;
  String? consumeName;
  String? areaCovered;
  String? quantity;
  String? cost;

  ViewById({
    this.id,
    this.farmer,
    this.farmBlock,
    this.cropVarietyName,
    this.recordType,
    this.consumptionDate,
    this.consumptionDateLang,
    this.consumeName,
    this.areaCovered,
    this.quantity,
    this.cost,
  });

  factory ViewById.fromJson(Map<String, dynamic> json) => ViewById(
        id: json["id"],
        farmer: json["farmer"],
        farmBlock: json["farmBlock"],
        cropVarietyName: json["cropVarietyName"],
        recordType: json["recordType"],
        consumptionDateLang: json["consumptionDateLang"],
        consumptionDate: json["consumptionDate"] == null
            ? null
            : DateTime.parse(json["consumptionDate"]),
        consumeName: json["consumeName"],
        areaCovered: json["areaCovered"],
        quantity: json["quantity"],
        cost: json["cost"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "farmer": farmer,
        "farmBlock": farmBlock,
        "cropVarietyName": cropVarietyName,
        "recordType": recordType,
        "consumptionDateLang": consumptionDateLang,
        "consumptionDate":
            "${consumptionDate!.year.toString().padLeft(4, '0')}-${consumptionDate!.month.toString().padLeft(2, '0')}-${consumptionDate!.day.toString().padLeft(2, '0')}",
        "consumeName": consumeName,
        "areaCovered": areaCovered,
        "quantity": quantity,
        "cost": cost,
      };
}
