import 'dart:convert';

RemoveItemToWatchListModel removeItemToWatchListModelFromJson(String str) =>
    RemoveItemToWatchListModel.fromJson(json.decode(str));

String removeItemToWatchListModelToJson(RemoveItemToWatchListModel data) =>
    json.encode(data.toJson());

class RemoveItemToWatchListModel {
  String? status;
  String? msg;

  RemoveItemToWatchListModel({this.status, this.msg});

  RemoveItemToWatchListModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    msg = json['msg'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    data['msg'] = this.msg;
    return data;
  }
}
