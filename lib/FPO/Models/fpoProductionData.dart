import 'dart:convert';

FpoProductionData fpoProductionDataFromJson(String str) =>
    FpoProductionData.fromJson(json.decode(str));

String fpoProductionDataToJson(FpoProductionData data) =>
    json.encode(data.toJson());

class FpoProductionData {
  String? status;
  List<FpoProduction>? fpoProduction;

  FpoProductionData({this.status, this.fpoProduction});

  FpoProductionData.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['fpoProduction'] != null) {
      fpoProduction = <FpoProduction>[];
      json['fpoProduction'].forEach((v) {
        fpoProduction!.add(FpoProduction.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.fpoProduction != null) {
      data['fpoProduction'] =
          this.fpoProduction!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FpoProduction {
  int? id;
  String? cropName;
  String? cropVarietyName;
  String? seasons;
  int? productionYear;

  FpoProduction(
      {this.id,
      this.cropName,
      this.cropVarietyName,
      this.seasons,
      this.productionYear});

  FpoProduction.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    cropName = json['cropName'];
    cropVarietyName = json['cropVarietyName'];
    seasons = json['seasons'];
    productionYear = json['productionYear'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = this.id;
    data['cropName'] = this.cropName;
    data['cropVarietyName'] = this.cropVarietyName;
    data['seasons'] = this.seasons;
    data['productionYear'] = this.productionYear;
    return data;
  }
}
