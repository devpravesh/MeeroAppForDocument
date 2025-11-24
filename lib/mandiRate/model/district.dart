import 'dart:convert';

DistrictModel districtModelFromJson(String str) =>
    DistrictModel.fromJson(json.decode(str));

String districtModelToJson(DistrictModel data) => json.encode(data.toJson());

class DistrictModel {
  String? status;
  List<District>? district;

  DistrictModel({this.status, this.district});

  DistrictModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['district'] != null) {
      district = <District>[];
      json['district'].forEach((v) {
        district!.add(District.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.district != null) {
      data['district'] = this.district!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class District {
  int? districtId;
  int? stateId;
  dynamic shortName;
  dynamic districtName;
  dynamic isActive;
  dynamic createBy;
  dynamic createDate;
  dynamic createIP;
  dynamic createMachine;
  dynamic updateBy;
  dynamic updateDate;
  dynamic updateIP;
  dynamic updateMachine;

  District(
      {this.districtId,
      this.stateId,
      this.shortName,
      this.districtName,
      this.isActive,
      this.createBy,
      this.createDate,
      this.createIP,
      this.createMachine,
      this.updateBy,
      this.updateDate,
      this.updateIP,
      this.updateMachine});

  District.fromJson(Map<String, dynamic> json) {
    districtId = json['districtId'];
    stateId = json['stateId'];
    shortName = json['shortName'];
    districtName = json['districtName'];
    isActive = json['isActive'];
    createBy = json['createBy'];
    createDate = json['createDate'];
    createIP = json['createIP'];
    createMachine = json['createMachine'];
    updateBy = json['updateBy'];
    updateDate = json['updateDate'];
    updateIP = json['updateIP'];
    updateMachine = json['updateMachine'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['districtId'] = this.districtId;
    data['stateId'] = this.stateId;
    data['shortName'] = this.shortName;
    data['districtName'] = this.districtName;
    data['isActive'] = this.isActive;
    data['createBy'] = this.createBy;
    data['createDate'] = this.createDate;
    data['createIP'] = this.createIP;
    data['createMachine'] = this.createMachine;
    data['updateBy'] = this.updateBy;
    data['updateDate'] = this.updateDate;
    data['updateIP'] = this.updateIP;
    data['updateMachine'] = this.updateMachine;
    return data;
  }
}
