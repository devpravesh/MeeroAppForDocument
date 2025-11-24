import 'dart:convert';

StateCommodityModel stateCommodityFromJson(String str) =>
    StateCommodityModel.fromJson(json.decode(str));

String stateCommodityToJson(StateCommodityModel data) =>
    json.encode(data.toJson());

class StateCommodityModel {
  String? status;
  List<State>? state;
  List<Commodity>? commodity;

  StateCommodityModel({this.status, this.state, this.commodity});

  StateCommodityModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['state'] != null) {
      state = <State>[];
      json['state'].forEach((v) {
        state!.add(State.fromJson(v));
      });
    }
    if (json['commodity'] != null) {
      commodity = <Commodity>[];
      json['commodity'].forEach((v) {
        commodity!.add(Commodity.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.state != null) {
      data['state'] = this.state!.map((v) => v.toJson()).toList();
    }
    if (this.commodity != null) {
      data['commodity'] = this.commodity!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class State {
  dynamic stateId;
  dynamic countryId;
  dynamic shortName;
  dynamic stateName;
  dynamic isActive;
  dynamic createBy;
  dynamic createDate;
  dynamic createIP;
  dynamic createMachine;
  dynamic updateBy;
  dynamic updateDate;
  dynamic updateIP;
  dynamic updateMachine;

  State(
      {this.stateId,
      this.countryId,
      this.shortName,
      this.stateName,
      this.isActive,
      this.createBy,
      this.createDate,
      this.createIP,
      this.createMachine,
      this.updateBy,
      this.updateDate,
      this.updateIP,
      this.updateMachine});

  State.fromJson(Map<String, dynamic> json) {
    stateId = json['stateId'];
    countryId = json['countryId'];
    shortName = json['shortName'];
    stateName = json['stateName'];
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
    data['stateId'] = this.stateId;
    data['countryId'] = this.countryId;
    data['shortName'] = this.shortName;
    data['stateName'] = this.stateName;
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

class Commodity {
  String? commodity;
  int? id;

  Commodity({this.commodity, this.id});

  Commodity.fromJson(Map<String, dynamic> json) {
    commodity = json['commodity'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['commodity'] = this.commodity;
    data['id'] = this.id;
    return data;
  }
}
