import 'dart:convert';

MandiCommoditiesModel mandiCommoditiesModelFromJson(String str) =>
    MandiCommoditiesModel.fromJson(json.decode(str));

String mandiCommoditiesModelToJson(MandiCommoditiesModel data) =>
    json.encode(data.toJson());

class MandiCommoditiesModel {
  String? status;
  List<Data>? data;

  MandiCommoditiesModel({this.status, this.data});

  MandiCommoditiesModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  int? id;
  dynamic districtName;
  dynamic market;
  dynamic variety;
  dynamic grade;
  dynamic arrivalDate;
  dynamic arrivalDateLang;
  dynamic modalPrice;
  dynamic minPrice;
  dynamic maxPrice;
  dynamic isExists;

  Data(
      {this.id,
      this.districtName,
      this.market,
      this.variety,
      this.grade,
      this.arrivalDate,
      this.arrivalDateLang,
      this.modalPrice,
      this.maxPrice,
      this.minPrice,
      this.isExists});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    districtName = json['districtName'];
    market = json['market'];
    variety = json['variety'];
    grade = json['grade'];
    arrivalDate = json['arrivalDate'];
    arrivalDateLang = json['arrivalDateLang'];
    modalPrice = json['modalPrice'];
    maxPrice = json['maxPrice'];
    minPrice = json['minPrice'];
    isExists = json['isExists'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = this.id;
    data['districtName'] = this.districtName;
    data['market'] = this.market;
    data['variety'] = this.variety;
    data['grade'] = this.grade;
    data['arrivalDate'] = this.arrivalDate;
    data['arrivalDateLang'] = this.arrivalDateLang;
    data['modalPrice'] = this.modalPrice;
    data['minPrice'] = this.minPrice;
    data['maxPrice'] = this.maxPrice;
    data['isExists'] = this.isExists;
    return data;
  }
}
