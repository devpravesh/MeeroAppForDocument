import 'dart:convert';

ViewNotifications viewNotificationsFromJson(String str) =>
    ViewNotifications.fromJson(json.decode(str));

String viewNotificationsToJson(ViewNotifications data) =>
    json.encode(data.toJson());

class ViewNotifications {
  String? status;
  List<Notification>? notification;
  bool? lastPage;

  ViewNotifications({this.status, this.notification, this.lastPage});

  ViewNotifications.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['notification'] != null) {
      notification = <Notification>[];
      json['notification'].forEach((v) {
        notification!.add(Notification.fromJson(v));
      });
    }
    lastPage = json['last_page'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (notification != null) {
      data['notification'] = notification!.map((v) => v.toJson()).toList();
    }
    data['last_page'] = lastPage;
    return data;
  }
}

class Notification {
  int? notificationId;
  String? subject;
  String? notificationDate;
  String? notificationDateLang;

  Notification({this.notificationId, this.subject, this.notificationDate});

  Notification.fromJson(Map<String, dynamic> json) {
    notificationId = json['notificationId'];
    subject = json['subject'];
    notificationDate = json['notificationDate'];
    notificationDateLang = json['notificationDateLang'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['notificationId'] = notificationId;
    data['subject'] = subject;
    data['notificationDate'] = notificationDate;
    data['notificationDateLang'] = notificationDateLang;
    return data;
  }
}
