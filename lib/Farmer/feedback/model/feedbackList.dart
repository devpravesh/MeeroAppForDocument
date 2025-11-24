import 'dart:convert';

FarmerFeedbackListResponse farmerFeedbackListResponseFromJson(String str) =>
    FarmerFeedbackListResponse.fromJson(json.decode(str));

String farmerFeedbackListResponseToJson(FarmerFeedbackListResponse data) =>
    json.encode(data.toJson());

class FarmerFeedbackListResponse {
  String? status;
  List<Feedbacks>? feedbacks;

  FarmerFeedbackListResponse({this.status, this.feedbacks});

  FarmerFeedbackListResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['feedbacks'] != null) {
      feedbacks = <Feedbacks>[];
      json['feedbacks'].forEach((v) {
        feedbacks!.add(new Feedbacks.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.feedbacks != null) {
      data['feedbacks'] = this.feedbacks!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Feedbacks {
  int? id;
  String? feedbackDate;
  String? feedbackDateLang;
  String? encStickerNo;
  String? decStickerNo;
  int? rating;
  String? remarks;
  String? fpoName;
  String? crop;
  String? cropvariety;

  Feedbacks(
      {this.id,
      this.feedbackDate,
      this.feedbackDateLang,
      this.encStickerNo,
      this.decStickerNo,
      this.rating,
      this.remarks,
      this.fpoName,
      this.crop,
      this.cropvariety});

  Feedbacks.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    feedbackDate = json['feedbackDate'];
    feedbackDateLang = json['feedbackDateLang'];
    encStickerNo = json['encStickerNo'];
    decStickerNo = json['decStickerNo'];
    rating = json['rating'];
    remarks = json['remarks'];
    fpoName = json['fpoName'];
    crop = json['crop'];
    cropvariety = json['cropvariety'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['feedbackDate'] = this.feedbackDate;
    data['feedbackDateLang'] = this.feedbackDateLang;
    data['encStickerNo'] = this.encStickerNo;
    data['decStickerNo'] = this.decStickerNo;
    data['rating'] = this.rating;
    data['remarks'] = this.remarks;
    data['fpoName'] = this.fpoName;
    data['crop'] = this.crop;
    data['cropvariety'] = this.cropvariety;
    return data;
  }
}
