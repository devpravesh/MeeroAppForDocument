import 'dart:convert';

FpoStorageData fpoStorageDataFromJson(String str) =>
    FpoStorageData.fromJson(json.decode(str));

String fpoStorageDataToJson(FpoStorageData data) => json.encode(data.toJson());

class FpoStorageData {
  String? status;
  List<Crops>? crops;
  List<int>? productionYears;
  List<Seasons>? seasons;

  FpoStorageData({this.status, this.crops, this.productionYears, this.seasons});

  FpoStorageData.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['crops'] != null) {
      crops = <Crops>[];
      json['crops'].forEach((v) {
        crops!.add(Crops.fromJson(v));
      });
    }
    productionYears = json['productionYears'].cast<int>();
    if (json['seasons'] != null) {
      seasons = <Seasons>[];
      json['seasons'].forEach((v) {
        seasons!.add(Seasons.fromJson(v));
      });
    }
    //seasons = json['seasons'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.crops != null) {
      data['crops'] = this.crops!.map((v) => v.toJson()).toList();
    }
    data['productionYears'] = this.productionYears;
    if (this.seasons != null) {
      data['seasons'] = this.seasons!.map((v) => v.toJson()).toList();
    }
    // data['seasons'] = this.seasons;
    return data;
  }
}

class Crops {
  int? cropId;
  String? cropName;
  List<CropVariety>? cropVariety;

  Crops({this.cropId, this.cropName, this.cropVariety});

  Crops.fromJson(Map<String, dynamic> json) {
    cropId = json['cropId'];
    cropName = json['cropName'];
    if (json['cropVariety'] != null) {
      cropVariety = <CropVariety>[];
      json['cropVariety'].forEach((v) {
        cropVariety!.add(CropVariety.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['cropId'] = this.cropId;
    data['cropName'] = this.cropName;
    if (this.cropVariety != null) {
      data['cropVariety'] = this.cropVariety!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CropVariety {
  int? cropVarietyId;
  String? cropVarietyName;

  CropVariety({this.cropVarietyId, this.cropVarietyName});

  CropVariety.fromJson(Map<String, dynamic> json) {
    cropVarietyId = json['cropVarietyId'];
    cropVarietyName = json['cropVarietyName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['cropVarietyId'] = this.cropVarietyId;
    data['cropVarietyName'] = this.cropVarietyName;
    return data;
  }
}

class Seasons {
  int? id;
  String? seasonName;

  Seasons({this.id, this.seasonName});

  Seasons.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    seasonName = json['seasonName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = this.id;
    data['seasonName'] = this.seasonName;
    return data;
  }
}
