import 'dart:convert';

MandiRateFilterDataModel mandiRateFilterDataModelFromJson(String str) =>
    MandiRateFilterDataModel.fromJson(json.decode(str));

String mandiRateFilterDataModelToJson(MandiRateFilterDataModel data) =>
    json.encode(data.toJson());

class MandiRateFilterDataModel {
  String? status;
  List<Data>? data;

  MandiRateFilterDataModel({this.status, this.data});

  MandiRateFilterDataModel.fromJson(Map<String, dynamic> json) {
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
  String? arrivalDate;
  String? modalPrice;

  Data({this.arrivalDate, this.modalPrice});

  Data.fromJson(Map<String, dynamic> json) {
    arrivalDate = json['arrivalDate'];
    modalPrice = json['modalPrice'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['arrivalDate'] = this.arrivalDate;
    data['modalPrice'] = this.modalPrice;
    return data;
  }
}
