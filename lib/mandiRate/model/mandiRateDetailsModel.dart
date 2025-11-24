import 'dart:convert';

MandiRateDetailsModel mandiRateDetailsModelFromJson(String str) =>
    MandiRateDetailsModel.fromJson(json.decode(str));

String mandiRateDetailsModelToJson(MandiRateDetailsModel data) =>
    json.encode(data.toJson());

class MandiRateDetailsModel {
  String? status;
  String? stateName;
  String? districtName;
  String? market;
  String? commodity;
  String? variety;
  String? grade;
  String? modalPrice;
  String? arrivalDate;
  String? arrivalDateLang;

  MandiRateDetailsModel(
      {this.status,
      this.stateName,
      this.districtName,
      this.market,
      this.commodity,
      this.variety,
      this.grade,
      this.modalPrice,
      this.arrivalDate,
      this.arrivalDateLang});

  MandiRateDetailsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    stateName = json['stateName'];
    districtName = json['districtName'];
    market = json['market'];
    commodity = json['commodity'];
    variety = json['variety'];
    grade = json['grade'];
    modalPrice = json['modalPrice'];
    arrivalDateLang = json['arrivalDateLang'];
    arrivalDate = json['arrivalDate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    data['stateName'] = this.stateName;
    data['districtName'] = this.districtName;
    data['market'] = this.market;
    data['commodity'] = this.commodity;
    data['variety'] = this.variety;
    data['grade'] = this.grade;
    data['modalPrice'] = this.modalPrice;
    data['arrivalDateLang'] = this.arrivalDateLang;
    data['arrivalDate'] = this.arrivalDate;
    return data;
  }
}
