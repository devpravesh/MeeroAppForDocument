import 'dart:convert';

MandiModel mandiModelFromJson(String str) =>
    MandiModel.fromJson(json.decode(str));

String mandiModelToJson(MandiModel data) => json.encode(data.toJson());

class MandiModel {
  String? status;
  List<Mandi>? mandi;

  MandiModel({this.status, this.mandi});

  MandiModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['mandi'] != null) {
      mandi = <Mandi>[];
      json['mandi'].forEach((v) {
        mandi!.add(Mandi.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.mandi != null) {
      data['mandi'] = this.mandi!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Mandi {
  String? market;
  int? Id;

  Mandi({this.market, this.Id});

  Mandi.fromJson(Map<String, dynamic> json) {
    market = json['market'];
    Id = json['Id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['market'] = this.market;
    data['Id'] = this.Id;
    return data;
  }
}
