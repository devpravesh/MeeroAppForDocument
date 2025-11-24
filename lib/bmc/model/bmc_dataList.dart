import 'dart:convert';

BmcListDataModel bmcListDataModelFromJson(String str) =>
    BmcListDataModel.fromJson(json.decode(str));

String bmcListDataModelToJson(BmcListDataModel data) =>
    json.encode(data.toJson());

class BmcListDataModel {
  String? status;
  List<Bmc>? bmc;

  BmcListDataModel({this.status, this.bmc});

  BmcListDataModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['bmc'] != null) {
      bmc = <Bmc>[];
      json['bmc'].forEach((v) {
        bmc!.add(Bmc.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (bmc != null) {
      data['bmc'] = bmc!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Bmc {
  int? bmcId;
  String? title;

  Bmc({this.bmcId, this.title});

  Bmc.fromJson(Map<String, dynamic> json) {
    bmcId = json['bmcId'];
    title = json['title'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['bmcId'] = bmcId;
    data['title'] = title;
    return data;
  }
}
