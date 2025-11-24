import 'dart:convert';

PlantationDetails plantationDetailsFromJson(String str) =>
    PlantationDetails.fromJson(json.decode(str));

String plantationDetailsToJson(PlantationDetails data) =>
    json.encode(data.toJson());

class PlantationDetails {
  String? status;
  GetDetailById? getDetailById;

  PlantationDetails({this.status, this.getDetailById});

  PlantationDetails.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    getDetailById = json['getDetailById'] != null
        ? new GetDetailById.fromJson(json['getDetailById'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.getDetailById != null) {
      data['getDetailById'] = this.getDetailById!.toJson();
    }
    return data;
  }
}

class GetDetailById {
  dynamic id;
  dynamic farmBlockId;
  dynamic cropId;
  dynamic cropVarietyId;
  dynamic noOfPlants;
  dynamic plantationArea;
  dynamic fromDate;
  dynamic toDate;
  dynamic cropName;
  dynamic cropVarietyName;

  GetDetailById(
      {this.id,
      this.farmBlockId,
      this.cropId,
      this.cropVarietyId,
      this.noOfPlants,
      this.plantationArea,
      this.fromDate,
      this.toDate,
      this.cropName,
      this.cropVarietyName});

  GetDetailById.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    farmBlockId = json['farmBlockId'];
    cropId = json['cropId'];
    cropVarietyId = json['cropVarietyId'];
    noOfPlants = json['noOfPlants'];
    plantationArea = json['plantationArea'];
    fromDate = json['fromDate'];
    toDate = json['toDate'];
    cropName = json['cropName'];
    cropVarietyName = json['cropVarietyName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['farmBlockId'] = this.farmBlockId;
    data['cropId'] = this.cropId;
    data['cropVarietyId'] = this.cropVarietyId;
    data['noOfPlants'] = this.noOfPlants;
    data['plantationArea'] = this.plantationArea;
    data['fromDate'] = this.fromDate;
    data['toDate'] = this.toDate;
    data['cropName'] = this.cropName;
    data['cropVarietyName'] = this.cropVarietyName;
    return data;
  }
}
