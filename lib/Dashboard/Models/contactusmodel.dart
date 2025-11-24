// To parse this JSON data, do
//
//     final contactUsModel = contactUsModelFromJson(jsonString);

import 'dart:convert';

ContactUsModel contactUsModelFromJson(String str) =>
    ContactUsModel.fromJson(json.decode(str));

String contactUsModelToJson(ContactUsModel data) => json.encode(data.toJson());

class ContactUsModel {
  String? status;
  String? recType;
  List<Contact>? contacts;
  List<MeeroContacts>? meeroContacts;

  ContactUsModel({
    this.status,
    this.recType,
    this.contacts,
    this.meeroContacts,
  });

  factory ContactUsModel.fromJson(Map<String, dynamic> json) => ContactUsModel(
        status: json["status"],
        recType: json["recType"],
        contacts: json["contacts"] == null
            ? []
            : List<Contact>.from(
                json["contacts"]!.map((x) => Contact.fromJson(x))),
        meeroContacts: json["meeroContacts"] == null
            ? []
            : List<MeeroContacts>.from(
                json["meeroContacts"]!.map((x) => MeeroContacts.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "recType": recType,
        "contacts": contacts == null
            ? []
            : List<dynamic>.from(contacts!.map((x) => x.toJson())),
        "meeroContacts": meeroContacts == null
            ? []
            : List<dynamic>.from(meeroContacts!.map((x) => x.toJson())),
      };
}

class Contact {
  String? fpoName;
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;
  String? mobile;
  String? emailId;
  String? address;
  String? filePath;
  Contact(
      {this.fpoName,
      this.salutation,
      this.firstName,
      this.middleName,
      this.lastName,
      this.mobile,
      this.emailId,
      this.address,
      this.filePath});

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
        fpoName: json["fpoName"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleName: json["middleName"],
        lastName: json["lastName"],
        mobile: json["mobile"],
        emailId: json["emailId"],
        address: json["address"],
        filePath: json["filePath"],
      );

  Map<String, dynamic> toJson() => {
        "fpoName": fpoName,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "mobile": mobile,
        "emailId": emailId,
        "address": address,
        "filePath": filePath
      };
}

class MeeroContacts {
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;
  String? mobile;
  String? emailId;
  String? address;
  String? filePath;
  MeeroContacts(
      {this.salutation,
      this.firstName,
      this.middleName,
      this.lastName,
      this.mobile,
      this.emailId,
      this.address,
      this.filePath});

  factory MeeroContacts.fromJson(Map<String, dynamic> json) => MeeroContacts(
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleName: json["middleName"],
        lastName: json["lastName"],
        mobile: json["mobile"],
        emailId: json["emailId"],
        address: json["address"],
        filePath: json["filePath"],
      );

  Map<String, dynamic> toJson() => {
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "mobile": mobile,
        "emailId": emailId,
        "address": address,
        "filePath": filePath
      };
}
