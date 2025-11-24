import 'dart:convert';

SoilDataSummary soilDataSummaryFromJson(String str) =>
    SoilDataSummary.fromJson(json.decode(str));

String soilDataSummaryToJson(SoilDataSummary data) =>
    json.encode(data.toJson());

class SoilDataSummary {
  String? status;
  List<Soilsample>? soilsample;

  SoilDataSummary({this.status, this.soilsample});

  SoilDataSummary.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['soilsample'] != null) {
      soilsample = <Soilsample>[];
      json['soilsample'].forEach((v) {
        soilsample!.add(Soilsample.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (soilsample != null) {
      data['soilsample'] = soilsample!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Soilsample {
  int? id;
  String? sampleNo;
  String? kitSampleNo;
  String? sampleDate;
  String? cropName;
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;

  Soilsample(
      {this.id,
      this.sampleNo,
      this.kitSampleNo,
      this.sampleDate,
      this.cropName,
      this.salutation,
      this.firstName,
      this.middleName,
      this.lastName});

  Soilsample.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    sampleNo = json['sampleNo'];
    kitSampleNo = json['kitSampleNo'];
    sampleDate = json['sampleDate'];
    cropName = json['cropName'];
    salutation = json['salutation'];
    firstName = json['firstName'];
    middleName = json['middleName'];
    lastName = json['lastName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['sampleNo'] = sampleNo;
    data['kitSampleNo'] = kitSampleNo;
    data['sampleDate'] = sampleDate;
    data['cropName'] = cropName;
    data['salutation'] = salutation;
    data['firstName'] = firstName;
    data['middleName'] = middleName;
    data['lastName'] = lastName;
    return data;
  }
}
