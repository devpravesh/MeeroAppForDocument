import 'dart:convert';

EnquiryDetailsResponse enquiryDetailsResponseFromJson(String str) =>
    EnquiryDetailsResponse.fromJson(json.decode(str));

String enquiryDetailsResponseToJson(EnquiryDetailsResponse data) =>
    json.encode(data.toJson());

class EnquiryDetailsResponse {
  String? status;
  Details? details;

  EnquiryDetailsResponse({this.status, this.details});

  EnquiryDetailsResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    details =
        json['details'] != null ? Details.fromJson(json['details']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.details != null) {
      data['details'] = this.details!.toJson();
    }
    return data;
  }
}

class Details {
  int? id;
  int? websiteCompanyId;
  String? name;
  String? emailId;
  String? subject;
  String? message;
  int? status;
  int? readStatus;
  String? createDate;
  String? mobile;

  Details(
      {this.id,
      this.websiteCompanyId,
      this.name,
      this.emailId,
      this.subject,
      this.message,
      this.status,
      this.readStatus,
      this.createDate,
      this.mobile});

  Details.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    websiteCompanyId = json['websiteCompanyId'];
    name = json['name'];
    emailId = json['email_id'];
    subject = json['subject'];
    message = json['message'];
    status = json['status'];
    readStatus = json['readStatus'];
    createDate = json['createDate'];
    mobile = json['mobile'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = this.id;
    data['websiteCompanyId'] = this.websiteCompanyId;
    data['name'] = this.name;
    data['email_id'] = this.emailId;
    data['subject'] = this.subject;
    data['message'] = this.message;
    data['status'] = this.status;
    data['readStatus'] = this.readStatus;
    data['createDate'] = this.createDate;
    data['mobile'] = this.mobile;
    return data;
  }
}
