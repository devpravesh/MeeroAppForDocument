import 'dart:convert';

FpoProductionItemData fpoProductionItemDataFromJson(String str) =>
    FpoProductionItemData.fromJson(json.decode(str));

String fpoProductionItemDataToJson(FpoProductionItemData data) =>
    json.encode(data.toJson());

class FpoProductionItemData {
  String? status;
  Dedails? dedails;

  FpoProductionItemData({this.status, this.dedails});

  FpoProductionItemData.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    dedails =
        json['dedails'] != null ? Dedails.fromJson(json['dedails']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.dedails != null) {
      data['dedails'] = this.dedails!.toJson();
    }
    return data;
  }
}

class Dedails {
  int? id;
  String? cropName;
  String? cropVarietyName;
  String? seasons;
  int? productionYear;
  String? rate;
  String? quantity;

  Dedails(
      {this.id,
      this.cropName,
      this.cropVarietyName,
      this.seasons,
      this.productionYear,
      this.rate,
      this.quantity});

  Dedails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    cropName = json['cropName'];
    cropVarietyName = json['cropVarietyName'];
    seasons = json['seasons'];
    productionYear = json['productionYear'];
    rate = json['rate'];
    quantity = json['quantity'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = this.id;
    data['cropName'] = this.cropName;
    data['cropVarietyName'] = this.cropVarietyName;
    data['seasons'] = this.seasons;
    data['productionYear'] = this.productionYear;
    data['rate'] = this.rate;
    data['quantity'] = this.quantity;
    return data;
  }
}