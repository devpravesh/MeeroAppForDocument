import 'dart:convert';

SoilCropList soilCropListFromJson(
        String str) =>
    SoilCropList.fromJson(json.decode(str));

String soilCropListToJson(
        SoilCropList data) =>
    json.encode(data.toJson());

class SoilCropList {
  String? status;
  List<Crops>? crops;

  SoilCropList({this.status, this.crops});

  SoilCropList.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['crops'] != null) {
      crops = <Crops>[];
      json['crops'].forEach((v) {
        crops!.add(Crops.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.crops != null) {
      data['crops'] = this.crops!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Crops {
  int? cropId;
  String? cropName;

  Crops({this.cropId, this.cropName});

  Crops.fromJson(Map<String, dynamic> json) {
    cropId = json['cropId'];
    cropName = json['cropName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['cropId'] = this.cropId;
    data['cropName'] = this.cropName;
    return data;
  }
}