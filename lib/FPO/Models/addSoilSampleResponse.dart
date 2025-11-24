import 'dart:convert';

SoilSampleData soilSampleDataFromJson(String str) =>
    SoilSampleData.fromJson(json.decode(str));

String soilSampleDataToJson(SoilSampleData data) =>
    json.encode(data.toJson());

class SoilSampleData {
  String? status;
  String? msg;
  String? sampleno;
  int? kitSampleNo;

  SoilSampleData({this.status, this.msg, this.sampleno, this.kitSampleNo});

  SoilSampleData.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    msg = json['msg'];
    sampleno = json['sampleno'];
    kitSampleNo = json['kitSampleNo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    data['msg'] = this.msg;
    data['sampleno'] = this.sampleno;
    data['kitSampleNo'] = this.kitSampleNo;
    return data;
  }
}