import 'dart:convert';

VarietyModel varietyModelFromJson(String str) =>
    VarietyModel.fromJson(json.decode(str));

String varietyModelToJson(VarietyModel data) => json.encode(data.toJson());

class VarietyModel {
  String? status;
  List<Variety>? variety;

  VarietyModel({this.status, this.variety});

  VarietyModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['variety'] != null) {
      variety = <Variety>[];
      json['variety'].forEach((v) {
        variety!.add(Variety.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.variety != null) {
      data['variety'] = this.variety!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Variety {
  String? variety;
  int? varietyId;

  Variety({this.variety, this.varietyId});

  Variety.fromJson(Map<String, dynamic> json) {
    variety = json['variety'];
    varietyId = json['varietyId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['variety'] = this.variety;
    data['varietyId'] = this.varietyId;
    return data;
  }
}
