// To parse this JSON data, do
//
//     final educationAndFarmerTypeModel = educationAndFarmerTypeModelFromJson(jsonString);

import 'dart:convert';

EducationAndFarmerTypeModel educationAndFarmerTypeModelFromJson(String str) =>
    EducationAndFarmerTypeModel.fromJson(json.decode(str));

String educationAndFarmerTypeModelToJson(EducationAndFarmerTypeModel data) =>
    json.encode(data.toJson());

class EducationAndFarmerTypeModel {
  String status;
  List<EducationLevel> educationLevel;
  List<FarmerType> farmerType;

  EducationAndFarmerTypeModel({
    required this.status,
    required this.educationLevel,
    required this.farmerType,
  });

  factory EducationAndFarmerTypeModel.fromJson(Map<String, dynamic> json) =>
      EducationAndFarmerTypeModel(
        status: json["status"],
        educationLevel: List<EducationLevel>.from(
            json["educationLevel"].map((x) => EducationLevel.fromJson(x))),
        farmerType: List<FarmerType>.from(
            json["farmerType"].map((x) => FarmerType.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "educationLevel":
            List<dynamic>.from(educationLevel.map((x) => x.toJson())),
        "farmerType": List<dynamic>.from(farmerType.map((x) => x.toJson())),
      };
}

class EducationLevel {
  int educationLevelId;
  String educationLevelName;

  EducationLevel({
    required this.educationLevelId,
    required this.educationLevelName,
  });

  factory EducationLevel.fromJson(Map<String, dynamic> json) => EducationLevel(
        educationLevelId: json["educationLevelId"],
        educationLevelName: json["educationLevelName"],
      );

  Map<String, dynamic> toJson() => {
        "educationLevelId": educationLevelId,
        "educationLevelName": educationLevelName,
      };
  // Override the equality operator (==) to compare instances by their educationLevelId
  @override
  bool operator ==(other) {
    return other is EducationLevel &&
        other.educationLevelId == educationLevelId;
  }

  // Override hashCode to use the educationLevelId as a hash code
  @override
  int get hashCode => educationLevelId.hashCode;
}

class FarmerType {
  int farmerTypeId;
  String farmerTypeName;

  FarmerType({
    required this.farmerTypeId,
    required this.farmerTypeName,
  });

  factory FarmerType.fromJson(Map<String, dynamic> json) => FarmerType(
        farmerTypeId: json["farmerTypeId"],
        farmerTypeName: json["farmerTypeName"],
      );

  Map<String, dynamic> toJson() => {
        "farmerTypeId": farmerTypeId,
        "farmerTypeName": farmerTypeName,
      };
  @override
  bool operator ==(other) {
    return other is FarmerType && other.farmerTypeId == farmerTypeId;
  }

  // Override hashCode to use the educationLevelId as a hash code
  @override
  int get hashCode => farmerTypeId.hashCode;
}
