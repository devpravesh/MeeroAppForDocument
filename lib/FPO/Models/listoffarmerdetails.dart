// To parse this JSON data, do
//
//     final listOfFarmerDetailsModel = listOfFarmerDetailsModelFromJson(jsonString);

import 'dart:convert';

ListOfFarmerDetailsModel listOfFarmerDetailsModelFromJson(String str) =>
    ListOfFarmerDetailsModel.fromJson(json.decode(str));

String listOfFarmerDetailsModelToJson(ListOfFarmerDetailsModel data) =>
    json.encode(data.toJson());

class ListOfFarmerDetailsModel {
  String? status;
  Farmer? farmer;
  List<Fpo>? fpo;
  List<FarmBlock>? farmBlock;
  List<Farmasset>? farmassets;
  List<FarmerProductionDatum>? farmerProductionData;

  ListOfFarmerDetailsModel({
    this.status,
    this.farmer,
    this.fpo,
    this.farmBlock,
    this.farmassets,
    this.farmerProductionData,
  });

  factory ListOfFarmerDetailsModel.fromJson(Map<String, dynamic> json) =>
      ListOfFarmerDetailsModel(
        status: json["status"],
        farmer: json["farmer"] == null ? null : Farmer.fromJson(json["farmer"]),
        fpo: json["fpo"] == null
            ? []
            : List<Fpo>.from(json["fpo"]!.map((x) => Fpo.fromJson(x))),
        farmBlock: json["farmBlock"] == null
            ? []
            : List<FarmBlock>.from(
                json["farmBlock"]!.map((x) => FarmBlock.fromJson(x))),
        farmassets: json["farmassets"] == null
            ? []
            : List<Farmasset>.from(
                json["farmassets"]!.map((x) => Farmasset.fromJson(x))),
        farmerProductionData: json["farmerProductionData"] == null
            ? []
            : List<FarmerProductionDatum>.from(json["farmerProductionData"]!
                .map((x) => FarmerProductionDatum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "farmer": farmer?.toJson(),
        "fpo":
            fpo == null ? [] : List<dynamic>.from(fpo!.map((x) => x.toJson())),
      };
}

class Farmer {
  int? farmerId;
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;
  String? aadharNo;
  String? mobile;
  dynamic alternateMobile;
  String? emailId;
  DateTime? birthDate;
  String? birthDateLang;
  String? gender;
  String? street1;
  String? street2;
  int? countryId;
  String? countryName;
  String? districtName;
  String? blockName;
  String? panchayatName;
  String? villageName;
  int? stateId;
  String? stateName;
  int? cityId;
  String? cityName;
  int? pincodeId;
  String? pincodeName;
  dynamic totalacreage;
  DateTime? createDate;
  String? createDateLang;
  String? filePath;
  int? isManagementUser;

  Farmer({
    this.farmerId,
    this.salutation,
    this.firstName,
    this.middleName,
    this.lastName,
    this.aadharNo,
    this.mobile,
    this.alternateMobile,
    this.emailId,
    this.birthDate,
    this.birthDateLang,
    this.gender,
    this.street1,
    this.street2,
    this.countryId,
    this.countryName,
    this.stateId,
    this.stateName,
    this.cityId,
    this.cityName,
    this.pincodeId,
    this.pincodeName,
     this.districtName,
    this.blockName,
    this.panchayatName,
    this.villageName,
    this.totalacreage,
    this.createDate,
    this.createDateLang,
    this.filePath,
    this.isManagementUser,
  });

  factory Farmer.fromJson(Map<String, dynamic> json) => Farmer(
        farmerId: json["farmerId"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleName: json["middleName"],
        lastName: json["lastName"],
        aadharNo: json["aadharNo"],
        mobile: json["mobile"],
        alternateMobile: json["alternateMobile"],
        emailId: json["emailId"],
        birthDateLang: json["birthDateLang"],
        birthDate: json["birthDate"] == null
            ? null
            : DateTime.parse(json["birthDate"]),
        gender: json["gender"],
        street1: json["street1"],
        street2: json["street2"],
        countryId: json["countryId"],
        countryName: json["countryName"],
        stateId: json["stateId"],
        stateName: json["stateName"],
        cityId: json["cityId"],
        cityName: json["cityName"],
        pincodeId: json["pincodeId"],
        pincodeName: json["pincodeName"],
         districtName: json["districtName"],
        blockName: json["blockName"],
        panchayatName: json["panchayatName"],
        villageName: json["villageName"],
        totalacreage: json["totalAcreage"],
        createDateLang: json["createDateLang"],
        createDate: json["createDate"] == null
            ? null
            : DateTime.parse(json["createDate"]),
        filePath: json["filePath"],
        isManagementUser: json["isManagementUser"],
      );

  Map<String, dynamic> toJson() => {
        "farmerId": farmerId,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "aadharNo": aadharNo,
        "mobile": mobile,
        "alternateMobile": alternateMobile,
        "emailId": emailId,
        "birthDateLang": birthDateLang,
        "birthDate":
            "${birthDate!.year.toString().padLeft(4, '0')}-${birthDate!.month.toString().padLeft(2, '0')}-${birthDate!.day.toString().padLeft(2, '0')}",
        "gender": gender,
        "street1": street1,
        "street2": street2,
        "countryId": countryId,
        "countryName": countryName,
        "stateId": stateId,
        "stateName": stateName,
        "cityId": cityId,
        "cityName": cityName,
        "pincodeId": pincodeId,
        "pincodeName": pincodeName,
         "districtName": districtName,
        "blockName": blockName,
        "panchayatName": panchayatName,
        "villageName": villageName,
        "totalAcreage": totalacreage,
        "createDateLang": createDateLang,
        "createDate":
            "${createDate!.year.toString().padLeft(4, '0')}-${createDate!.month.toString().padLeft(2, '0')}-${createDate!.day.toString().padLeft(2, '0')}",
        "filePath": filePath,
        "isManagementUser": isManagementUser,
      };
}

class FarmBlock {
  int? farmBlockId;
  String? farmBlockExtension;
  String? acerage;
  String? cityName;

  FarmBlock({
    this.farmBlockId,
    this.farmBlockExtension,
    this.acerage,
    this.cityName,
  });

  factory FarmBlock.fromJson(Map<String, dynamic> json) => FarmBlock(
        farmBlockId: json["farmBlockId"],
        farmBlockExtension: json["farmBlockExtension"],
        acerage: json["acerage"],
        cityName: json["cityName"],
      );

  Map<String, dynamic> toJson() => {
        "farmBlockId": farmBlockId,
        "farmBlockExtension": farmBlockExtension,
        "acerage": acerage,
        "cityName": cityName,
      };
}

class Farmasset {
  int? id;
  String? farmAssetsName;
  int? quantity;

  Farmasset({
    this.id,
    this.farmAssetsName,
    this.quantity,
  });

  factory Farmasset.fromJson(Map<String, dynamic> json) => Farmasset(
        id: json["id"],
        farmAssetsName: json["farmAssetsName"],
        quantity: json["quantity"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "farmAssetsName": farmAssetsName,
        "quantity": quantity,
      };
}

class FarmerProductionDatum {
  int? id;
  String? cropName;
  String? cropVarietyName;
  String? seasons;
  int? productionYear;
  String? quantity;

  FarmerProductionDatum({
    this.id,
    this.cropName,
    this.cropVarietyName,
    this.seasons,
    this.productionYear,
    this.quantity,
  });

  factory FarmerProductionDatum.fromJson(Map<String, dynamic> json) =>
      FarmerProductionDatum(
        id: json["id"],
        cropName: json["cropName"],
        cropVarietyName: json["cropVarietyName"],
        seasons: json["seasons"],
        productionYear: json["productionYear"],
        quantity: json["quantity"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "cropName": cropName,
        "cropVarietyName": cropVarietyName,
        "seasons": seasons,
        "productionYear": productionYear,
        "quantity": quantity,
      };
}

class Fpo {
  int? companyId;
  String? companyName;

  Fpo({
    this.companyId,
    this.companyName,
  });

  factory Fpo.fromJson(Map<String, dynamic> json) => Fpo(
        companyId: json["companyId"],
        companyName: json["companyName"],
      );

  Map<String, dynamic> toJson() => {
        "companyId": companyId,
        "companyName": companyName,
      };
}
