import 'dart:convert';

AddItemToWatchListModel addItemToWatchListModelFromJson(String str) =>
    AddItemToWatchListModel.fromJson(json.decode(str));

String addItemToWatchListModelToJson(AddItemToWatchListModel data) =>
    json.encode(data.toJson());

class AddItemToWatchListModel {
  String? status;
  String? msg;
  int? watchllistmandiId;

  AddItemToWatchListModel({this.status, this.msg, this.watchllistmandiId});

  AddItemToWatchListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    msg = json['msg'];
    watchllistmandiId = json['watchllistmandiId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    data['msg'] = this.msg;
    data['watchllistmandiId'] = this.watchllistmandiId;
    return data;
  }
}
