// To parse this JSON data, do
//
//     final notificationListModel = notificationListModelFromJson(jsonString);

import 'dart:convert';

NotificationListModel notificationListModelFromJson(String str) =>
    NotificationListModel.fromJson(json.decode(str));

String notificationListModelToJson(NotificationListModel data) =>
    json.encode(data.toJson());

class NotificationListModel {
  String? status;
  List<Notification>? notification;
  bool? lastPage;

  NotificationListModel({
    this.status,
    this.notification,
    this.lastPage,
  });

  factory NotificationListModel.fromJson(Map<String, dynamic> json) =>
      NotificationListModel(
        status: json["status"],
        notification: json["notification"] == null
            ? []
            : List<Notification>.from(
                json["notification"]!.map((x) => Notification.fromJson(x))),
        lastPage: json["last_page"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "notification": notification == null
            ? []
            : List<dynamic>.from(notification!.map((x) => x.toJson())),
        "last_page": lastPage,
      };
}

class Notification {
  int? notificationId;
  String? subject;
  DateTime? notificationDate;

  Notification({
    this.notificationId,
    this.subject,
    this.notificationDate,
  });

  factory Notification.fromJson(Map<String, dynamic> json) => Notification(
        notificationId: json["notificationId"],
        subject: json["subject"],
        notificationDate: json["notificationDate"] == null
            ? null
            : DateTime.parse(json["notificationDate"]),
      );

  Map<String, dynamic> toJson() => {
        "notificationId": notificationId,
        "subject": subject,
        "notificationDate":
            "${notificationDate!.year.toString().padLeft(4, '0')}-${notificationDate!.month.toString().padLeft(2, '0')}-${notificationDate!.day.toString().padLeft(2, '0')}",
      };
}
