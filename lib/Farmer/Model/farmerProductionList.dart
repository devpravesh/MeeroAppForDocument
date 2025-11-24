import 'dart:convert';

FarmerProductionData farmerProductionDataFromJson(String str) =>
    FarmerProductionData.fromJson(json.decode(str));

String farmerProductionDataToJson(FarmerProductionData data) =>
    json.encode(data.toJson());

class FarmerProductionData {
  String? status;
  List<FarmerProduction>? farmerProduction;

  FarmerProductionData({this.status, this.farmerProduction});

  FarmerProductionData.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['farmerProduction'] != null) {
      farmerProduction = <FarmerProduction>[];
      json['farmerProduction'].forEach((v) {
        farmerProduction!.add(FarmerProduction.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.farmerProduction != null) {
      data['farmerProduction'] =
          this.farmerProduction!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FarmerProduction {
  int? id;
  String? cropName;
  String? cropVarietyName;
  String? seasons;
  int? productionYear;

  FarmerProduction(
      {this.id,
      this.cropName,
      this.cropVarietyName,
      this.seasons,
      this.productionYear});

  FarmerProduction.fromJson(Map<String, dynamic> json) {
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
