import 'dart:convert';

EnquiriesResponse enquiriesResponseFromJson(String str) =>
    EnquiriesResponse.fromJson(json.decode(str));

String enquiriesResponseToJson(EnquiriesResponse data) =>
    json.encode(data.toJson());

class EnquiriesResponse {
  String? status;
  List<ContactUs>? contactUs;
  bool? lastPage;

  EnquiriesResponse({this.status, this.contactUs, this.lastPage});

  EnquiriesResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['contactUs'] != null) {
      contactUs = <ContactUs>[];
      json['contactUs'].forEach((v) {
        contactUs!.add(ContactUs.fromJson(v));
      });
    }
    lastPage = json['last_page'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.contactUs != null) {
      data['contactUs'] = this.contactUs!.map((v) => v.toJson()).toList();
    }
    data['last_page'] = this.lastPage;
    return data;
  }
}

class ContactUs {
  int? id;
  int? websiteCompanyId;
  String? name;
  String? emailId;
  String? subject;
  String? message;
  int? status;
  int? readStatus;
  String? mobile;

  ContactUs(
      {this.id,
      this.websiteCompanyId,
      this.name,
      this.emailId,
      this.subject,
      this.message,
      this.status,
      this.readStatus,
      this.mobile});

  ContactUs.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    websiteCompanyId = json['websiteCompanyId'];
    name = json['name'];
    emailId = json['email_id'];
    subject = json['subject'];
    message = json['message'];
    status = json['status'];
    readStatus = json['readStatus'];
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
    data['mobile'] = this.mobile;
    return data;
  }
}
