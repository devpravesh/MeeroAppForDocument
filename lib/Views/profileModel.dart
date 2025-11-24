// To parse this JSON data, do
//
//     final profileModel = profileModelFromJson(jsonString);

import 'dart:convert';

ProfileModel profileModelFromJson(String str) =>
    ProfileModel.fromJson(json.decode(str));

String profileModelToJson(ProfileModel data) => json.encode(data.toJson());

class ProfileModel {
  String? status;
  Profile? profile;

  ProfileModel({
    this.status,
    this.profile,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
        status: json["status"],
        profile:
            json["profile"] == null ? null : Profile.fromJson(json["profile"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "profile": profile?.toJson(),
      };
}

class Profile {
  int? farmerId;
  int? companyId;
  String? title;
  String? shortName;
  String? salutation;
  String? firstName;
  dynamic middleName;
  String? lastName;
  String? mobile;
  String? alternateMobile;
  String? emailId;
  String? aadharNo;
  DateTime? birthDate;
  String? gender;
  dynamic totalAcreage;
  dynamic cinNo;
  DateTime? establishmentDate;
  dynamic gstin;
  dynamic pan;
  dynamic bankName;
  dynamic accountHolderName;
  dynamic accountNo;
  dynamic ifscCode;
  dynamic branchName;
  String? idProofFilePath;
  String? rcFilePath;
  String? address;
  String? avatar;
  List<MappedFpo>? mappedFpo;
  List<Farmblock>? farmblocks;
  String? brandingFilePath;
  String? bannerFilePath;
  String? establishmentDateLang;
  String? birthDateLang;

  Profile({
    this.farmerId,
    this.companyId,
    this.title,
    this.shortName,
    this.salutation,
    this.firstName,
    this.middleName,
    this.lastName,
    this.mobile,
    this.alternateMobile,
    this.emailId,
    this.aadharNo,
    this.birthDate,
    this.gender,
    this.totalAcreage,
    this.cinNo,
    this.establishmentDate,
    this.gstin,
    this.pan,
    this.bankName,
    this.accountHolderName,
    this.accountNo,
    this.ifscCode,
    this.branchName,
    this.idProofFilePath,
    this.rcFilePath,
    this.address,
    this.avatar,
    this.bannerFilePath,
    this.mappedFpo,
    this.farmblocks,
    this.brandingFilePath,
    this.establishmentDateLang,
    this.birthDateLang,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        farmerId: json["farmerId"],
        companyId: json["companyId"],
        title: json["title"],
        shortName: json["shortName"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleName: json["middleName"],
        lastName: json["lastName"],
        mobile: json["mobile"],
        alternateMobile: json["alternateMobile"],
        emailId: json["emailId"],
        aadharNo: json["aadharNo"],
        birthDate: json["birthDate"] == null
            ? null
            : DateTime.parse(json["birthDate"]),
        gender: json["gender"],
        totalAcreage: json["totalAcreage"],
        cinNo: json["cinNo"],
        establishmentDate: json["establishmentDate"] == null
            ? null
            : DateTime.parse(json['establishmentDate']),
        gstin: json["gstin"],
        establishmentDateLang: json["establishmentDateLang"],
        pan: json["pan"],
        bankName: json["bankName"],
        accountHolderName: json["accountHolderName"],
        accountNo: json["accountNo"],
        ifscCode: json["ifscCode"],
        branchName: json["branchName"],
        idProofFilePath: json["idProofFilePath"],
        rcFilePath: json["rcFilePath"],
        address: json["address"],
        avatar: json["avatar"],
        bannerFilePath: json["bannerFilePath"],
        birthDateLang: json["birthDateLang"],
        mappedFpo: json["MappedFPO"] == null
            ? []
            : List<MappedFpo>.from(
                json["MappedFPO"]!.map((x) => MappedFpo.fromJson(x))),
        farmblocks: json["farmblocks"] == null
            ? []
            : List<Farmblock>.from(
                json["farmblocks"]!.map((x) => Farmblock.fromJson(x))),
        brandingFilePath: json["brandingFilePath"],
      );

  Map<String, dynamic> toJson() => {
        "farmerId": farmerId,
        "companyId": companyId,
        "title": title,
        "shortName": shortName,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
        "mobile": mobile,
        "alternateMobile": alternateMobile,
        "emailId": emailId,
        "aadharNo": aadharNo,
        "birthDate":
            "${birthDate!.year.toString().padLeft(4, '0')}-${birthDate!.month.toString().padLeft(2, '0')}-${birthDate!.day.toString().padLeft(2, '0')}",
        "gender": gender,
        "totalAcreage": totalAcreage,
        "cinNo": cinNo,
        "establishmentDate": establishmentDate,
        "gstin": gstin,
        "pan": pan,
        "bankName": bankName,
        "accountHolderName": accountHolderName,
        "accountNo": accountNo,
        "ifscCode": ifscCode,
        "branchName": branchName,
        "idProofFilePath": idProofFilePath,
        "rcFilePath": rcFilePath,
        "address": address,
        "avatar": avatar,
        "bannerFilePath": bannerFilePath,
        "MappedFPO": mappedFpo == null
            ? []
            : List<dynamic>.from(mappedFpo!.map((x) => x.toJson())),
        "farmblocks": farmblocks == null
            ? []
            : List<dynamic>.from(farmblocks!.map((x) => x.toJson())),
        "brandingFilePath": brandingFilePath,
        "establishmentDateLang": establishmentDateLang,
        "birthDateLang": birthDateLang,
      };
}

class MappedFpo {
  int? farmerId;
  int? companyId;
  String? companyName;
  int? isFPOManagementUser;

  MappedFpo(
      {this.farmerId,
      this.companyId,
      this.companyName,
      this.isFPOManagementUser});

  factory MappedFpo.fromJson(Map<String, dynamic> json) => MappedFpo(
        farmerId: json["farmerId"],
        companyId: json["companyId"],
        companyName: json["companyName"],
        isFPOManagementUser: json["isFPOManagementUser"],
      );

  Map<String, dynamic> toJson() => {
        "farmerId": farmerId,
        "companyId": companyId,
        "companyName": companyName,
        "isFPOManagementUser": isFPOManagementUser,
      };
}

class Farmblock {
  int? farmBlockId;
  String? farmBlockExtension;
  String? farmBlockSoilType;
  String? acreage;
  String? dripperSpacing;
  String? address;
  List<CroppingPattern>? croppingPattern;

  Farmblock({
    this.farmBlockId,
    this.farmBlockExtension,
    this.farmBlockSoilType,
    this.acreage,
    this.dripperSpacing,
    this.address,
    this.croppingPattern,
  });

  factory Farmblock.fromJson(Map<String, dynamic> json) => Farmblock(
        farmBlockId: json["farmBlockId"],
        farmBlockExtension: json["farmBlockExtension"],
        farmBlockSoilType: json["farmBlockSoilType"],
        acreage: json["Acreage"],
        dripperSpacing: json["DripperSpacing"],
        address: json["address"],
        croppingPattern: json["croppingPattern"] == null
            ? []
            : List<CroppingPattern>.from(json["croppingPattern"]!
                .map((x) => CroppingPattern.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "farmBlockId": farmBlockId,
        "farmBlockExtension": farmBlockExtension,
        "farmBlockSoilType": farmBlockSoilType,
        "Acreage": acreage,
        "DripperSpacing": dripperSpacing,
        "address": address,
        "croppingPattern": croppingPattern == null
            ? []
            : List<dynamic>.from(croppingPattern!.map((x) => x.toJson())),
      };
}

class CroppingPattern {
  String? cropName;
  String? cropVarietyName;

  CroppingPattern({
    this.cropName,
    this.cropVarietyName,
  });

  factory CroppingPattern.fromJson(Map<String, dynamic> json) =>
      CroppingPattern(
        cropName: json["cropName"],
        cropVarietyName: json["cropVarietyName"],
      );

  Map<String, dynamic> toJson() => {
        "cropName": cropName,
        "cropVarietyName": cropVarietyName,
      };
}
