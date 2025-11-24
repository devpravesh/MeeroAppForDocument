// To parse this JSON data, do
//
//     final notificationDetailModel = notificationDetailModelFromJson(jsonString);

import 'dart:convert';

NotificationDetailModel notificationDetailModelFromJson(String str) =>
    NotificationDetailModel.fromJson(json.decode(str));

String notificationDetailModelToJson(NotificationDetailModel data) =>
    json.encode(data.toJson());

class NotificationDetailModel {
  String? status;
  Notification? notification;

  NotificationDetailModel({
    this.status,
    this.notification,
  });

  factory NotificationDetailModel.fromJson(Map<String, dynamic> json) =>
      NotificationDetailModel(
        status: json["status"],
        notification: json["notification"] == null
            ? null
            : Notification.fromJson(json["notification"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "notification": notification?.toJson(),
      };
}

class Notification {
  int? id;
  int? categoryId;
  int? isReply;
  String? categoryTitle;
  String? company;
  String? subject;
  String? bodyText;
  int? criticalityId;
  String? criticalityTitle;
  DateTime? notificationDate;
  dynamic relatedId;
  String? relatedPage;
  String? notificationDateLang;
  String? imagePath;
  String? imageTitle;
  List? imagePaths;
  List? imageTitles;
  List? replies;
  String? videoUrl;
  String? notificationDetailId;

  Notification({
    this.id,
    this.categoryId,
    this.isReply,
    this.categoryTitle,
    this.company,
    this.subject,
    this.bodyText,
    this.criticalityId,
    this.criticalityTitle,
    this.notificationDate,
    this.relatedId,
    this.relatedPage,
    this.notificationDateLang,
    this.imagePath,
    this.imageTitle,
    this.imagePaths,
    this.imageTitles,
    this.replies,
    this.videoUrl,
    this.notificationDetailId,
  });

  factory Notification.fromJson(Map<String, dynamic> json) => Notification(
        id: json["id"],
        categoryId: json["categoryId"],
        isReply: json["isReply"],
        categoryTitle: json["categoryTitle"],
        company: json["company"],
        subject: json["subject"],
        bodyText: json["bodyText"],
        criticalityId: json["criticalityId"],
        criticalityTitle: json["criticalityTitle"],
        notificationDate: json["notificationDate"] == null
            ? null
            : DateTime.parse(json["notificationDate"]),
        imagePath: json["imagePath"],
        imageTitle: json["imageTitle"],
        relatedId: json["relatedId"],
        relatedPage: json["relatedPage"],
        notificationDateLang: json["notificationDateLang"],
        imagePaths: json["imagePaths"] == null
            ? []
            : List<String>.from(json["imagePaths"].map((x) => x.toString())),
        imageTitles: json["imageTitles"] == null
            ? []
            : List<String>.from(json["imageTitles"].map((x) => x.toString())),
        replies: json["replies"],
        videoUrl: json["videoUrl"],
        notificationDetailId: json["notificationDetailId"].toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "categoryId": categoryId,
        "isReply": isReply,
        "categoryTitle": categoryTitle,
        "company": company,
        "subject": subject,
        "bodyText": bodyText,
        "criticalityId": criticalityId,
        "criticalityTitle": criticalityTitle,
        "notificationDate":
            "${notificationDate!.year.toString().padLeft(4, '0')}-${notificationDate!.month.toString().padLeft(2, '0')}-${notificationDate!.day.toString().padLeft(2, '0')}",
        "notificationDateLang": notificationDateLang,
        "relatedId": relatedId,
        "relatedPage": relatedPage,
        "imagePath": imagePath,
        "imageTitle": imageTitle,
        "imagePaths": imagePaths == null
            ? []
            : List<dynamic>.from(imagePaths!.map((x) => x)),
        "imageTitles": imageTitles == null
            ? []
            : List<dynamic>.from(imageTitles!.map((x) => x)),
        "replies":
            replies == null ? [] : List<dynamic>.from(replies!.map((x) => x)),
        "videoUrl": videoUrl,
        "notificationDetailId": notificationDetailId,
      };
}
