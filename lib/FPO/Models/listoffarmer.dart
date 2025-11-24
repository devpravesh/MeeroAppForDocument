// To parse this JSON data, do
//
//     final listOfFarmerModel = listOfFarmerModelFromJson(jsonString);

import 'dart:convert';

ListOfFarmerModel listOfFarmerModelFromJson(String str) =>
    ListOfFarmerModel.fromJson(json.decode(str));

String listOfFarmerModelToJson(ListOfFarmerModel data) =>
    json.encode(data.toJson());

class ListOfFarmerModel {
  String? status;
  List<Farmer>? farmer;
  bool? lastPage;
  int? farmerCount;

  ListOfFarmerModel(
      {this.status, this.farmer, this.lastPage, this.farmerCount});

  factory ListOfFarmerModel.fromJson(Map<String, dynamic> json) =>
      ListOfFarmerModel(
        status: json["status"],
        farmer: json["farmer"] == null
            ? []
            : List<Farmer>.from(json["farmer"]!.map((x) => Farmer.fromJson(x))),
        lastPage: json["last_page"],
        farmerCount: json["farmerCount"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "farmer": farmer == null
            ? []
            : List<dynamic>.from(farmer!.map((x) => x.toJson())),
        "last_page": lastPage,
        "farmerCount": farmerCount,
      };
}

class Farmer {
  int? farmerId;
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;
  String? mobile;
  String? recType;
  String? filePath;

  Farmer({
    this.farmerId,
    this.salutation,
    this.firstName,
    this.middleName,
    this.lastName,
    this.mobile,
    this.recType,
    this.filePath,
  });

  factory Farmer.fromJson(Map<String, dynamic> json) => Farmer(
      farmerId: json["farmerId"],
      salutation: json["salutation"],
      firstName: json["firstName"],
      middleName: json["middleName"],
      lastName: json["lastName"],
      mobile: json["mobile"],
      recType: json["recType"],
      filePath: json['filePath']);

  Map<String, dynamic> toJson() => {
        "farmerId": farmerId,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "mobile": mobile,
        "recType": recType,
        'filePath': filePath,
      };
}
