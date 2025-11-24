import 'dart:convert';

WatchListMandiRateModel watchListMandiRateModelFromJson(String str) =>
    WatchListMandiRateModel.fromJson(json.decode(str));

String watchListMandiRateModelToJson(WatchListMandiRateModel data) =>
    json.encode(data.toJson());

class WatchListMandiRateModel {
  String? status;
  List<Data>? data;

  WatchListMandiRateModel({this.status, this.data});

  WatchListMandiRateModel.fromJson(Map<String, dynamic> json) {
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
  String? stateName;
  String? districtName;
  String? market;
  String? commodity;
  String? variety;
  String? grade;
  String? arrivalDate;
  String? arrivalDateLang;
  String? modalPrice;
  String? minPrice;
  String? maxPrice;

  Data(
      {this.id,
      this.stateName,
      this.districtName,
      this.market,
      this.commodity,
      this.variety,
      this.grade,
      this.arrivalDate,
      this.arrivalDateLang,
      this.modalPrice,
      this.maxPrice,
      this.minPrice});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    stateName = json['stateName'];
    districtName = json['districtName'];
    market = json['market'];
    commodity = json['commodity'];
    variety = json['variety'];
    grade = json['grade'];
    arrivalDate = json['arrivalDate'];
    arrivalDateLang = json['arrivalDateLang'];
    modalPrice = json['modalPrice'];
    maxPrice = json['maxPrice'];
    minPrice = json['minPrice'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = this.id;
    data['stateName'] = this.stateName;
    data['districtName'] = this.districtName;
    data['market'] = this.market;
    data['commodity'] = this.commodity;
    data['variety'] = this.variety;
    data['grade'] = this.grade;
    data['arrivalDate'] = this.arrivalDate;
    data['arrivalDateLang'] = this.arrivalDateLang;
    data['modalPrice'] = this.modalPrice;
    data['maxPrice'] = this.maxPrice;
    data['minPrice'] = this.minPrice;
    return data;
  }
}
