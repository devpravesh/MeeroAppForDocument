// To parse this JSON data, do
//
//     final farmBlockDetailModel = farmBlockDetailModelFromJson(jsonString);

import 'dart:convert';

FarmBlockDetailModel farmBlockDetailModelFromJson(String str) =>
    FarmBlockDetailModel.fromJson(json.decode(str));

String farmBlockDetailModelToJson(FarmBlockDetailModel data) =>
    json.encode(data.toJson());

class FarmBlockDetailModel {
  String? status;
  FarmBlock? farmBlock;
  List<FarmBlockCoordinate>? farmBlockCoordinates;
  List<Plantation>? plantation;
  List<AllFBCoordinates>? allFBCoordinates;

  FarmBlockDetailModel({
    this.status,
    this.farmBlock,
    this.farmBlockCoordinates,
    this.plantation,
    this.allFBCoordinates,
  });

  factory FarmBlockDetailModel.fromJson(Map<String, dynamic> json) =>
      FarmBlockDetailModel(
        status: json["status"],
        farmBlock: json["farmBlock"] == null
            ? null
            : FarmBlock.fromJson(json["farmBlock"]),
        farmBlockCoordinates: json["farmBlockCoordinates"] == null
            ? []
            : List<FarmBlockCoordinate>.from(json["farmBlockCoordinates"]!
                .map((x) => FarmBlockCoordinate.fromJson(x))),
        plantation: json["plantation"] == null
            ? []
            : List<Plantation>.from(
                json["plantation"]!.map((x) => Plantation.fromJson(x))),
        allFBCoordinates: json["allFBCoordinates"] == null
            ? []
            : List<AllFBCoordinates>.from(json["allFBCoordinates"]!
                .map((x) => AllFBCoordinates.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "farmBlock": farmBlock?.toJson(),
        "farmBlockCoordinates": farmBlockCoordinates == null
            ? []
            : List<dynamic>.from(farmBlockCoordinates!.map((x) => x.toJson())),
        "plantation": plantation == null
            ? []
            : List<dynamic>.from(plantation!.map((x) => x.toJson())),
        "allFBCoordinates": allFBCoordinates == null
            ? []
            : List<dynamic>.from(allFBCoordinates!.map((x) => x.toJson())),
      };
}

class FarmBlock {
  int? farmBlockId;
  String? farmBlockName;
  String? farmBlockExtension;
  int? farmerId;
  String? salutation;
  String? firstName;
  dynamic middleName;
  String? lastName;
  String? street1;
  String? street2;
  int? countryId;
  String? countryName;
  int? stateId;
  String? stateName;
  int? cityId;
  String? cityName;
  int? pincodeId;
  String? pincodeName;
  int? soilClassificationId;
  String? soilClassificationName;
  String? acerage;
  String? areaAsPerGps;
  int? irrigationId;
  String? irrigationSystemName;
  int? sourceWaterId;
  String? sourceWaterName;
  String? dripperSpacing;
  String? areaUnderIrrigation;
  String? sevenByTwelveNo;
  String? videoFilePath;
  String? videoURL;
  String? remarks;
  FarmBlock(
      {this.farmBlockId,
      this.farmBlockName,
      this.farmBlockExtension,
      this.farmerId,
      this.salutation,
      this.firstName,
      this.middleName,
      this.lastName,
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
      this.soilClassificationId,
      this.soilClassificationName,
      this.acerage,
      this.areaAsPerGps,
      this.irrigationId,
      this.irrigationSystemName,
      this.sourceWaterId,
      this.sourceWaterName,
      this.dripperSpacing,
      this.areaUnderIrrigation,
      this.sevenByTwelveNo,
      this.videoFilePath,
      this.remarks,
      this.videoURL});

  factory FarmBlock.fromJson(Map<String, dynamic> json) => FarmBlock(
        farmBlockId: json["farmBlockId"],
        farmBlockName: json["farmBlockName"],
        farmBlockExtension: json["farmBlockExtension"],
        farmerId: json["farmerId"],
        salutation: json["salutation"],
        firstName: json["firstName"],
        middleName: json["middleName"],
        lastName: json["lastName"],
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
        soilClassificationId: json["soilClassificationId"],
        soilClassificationName: json["soilClassificationName"],
        acerage: json["acerage"],
        areaAsPerGps: json["areaAsPerGPS"],
        irrigationId: json["irrigationId"],
        irrigationSystemName: json["irrigationSystemName"],
        sourceWaterId: json["sourceWaterId"],
        sourceWaterName: json["sourceWaterName"],
        dripperSpacing: json["dripperSpacing"],
        areaUnderIrrigation: json["areaUnderIrrigation"],
        sevenByTwelveNo: json["sevenByTwelveNo"],
        videoFilePath: json["videoFilePath"],
        videoURL: json["videoURL"],
        remarks: json["remarks"],
      );

  Map<String, dynamic> toJson() => {
        "farmBlockId": farmBlockId,
        "farmBlockName": farmBlockName,
        "farmBlockExtension": farmBlockExtension,
        "farmerId": farmerId,
        "salutation": salutation,
        "firstName": firstName,
        "middleName": middleName,
        "lastName": lastName,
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
        "soilClassificationId": soilClassificationId,
        "soilClassificationName": soilClassificationName,
        "acerage": acerage,
        "areaAsPerGPS": areaAsPerGps,
        "irrigationId": irrigationId,
        "irrigationSystemName": irrigationSystemName,
        "sourceWaterId": sourceWaterId,
        "sourceWaterName": sourceWaterName,
        "dripperSpacing": dripperSpacing,
        "areaUnderIrrigation": areaUnderIrrigation,
        "sevenByTwelveNo": sevenByTwelveNo,
        "videoFilePath": videoFilePath,
        "videoURL": videoURL,
        "remarks": remarks,
      };
}

class FarmBlockCoordinate {
  String? lat;
  String? long;

  FarmBlockCoordinate({
    this.lat,
    this.long,
  });

  factory FarmBlockCoordinate.fromJson(Map<String, dynamic> json) =>
      FarmBlockCoordinate(
        lat: json["lat"],
        long: json["long"],
      );

  Map<String, dynamic> toJson() => {
        "lat": lat,
        "long": long,
      };
}

class Plantation {
  int? id;
  String? cropName;
  String? cropVareityName;
  int? noOfPlants;
  String? plantationArea;
  String? plantationDateLang;
  String? plantationDate;
  //DateTime? plantationDate;
  int? isActive;

  Plantation({
    this.id,
    this.cropName,
    this.cropVareityName,
    this.noOfPlants,
    this.plantationArea,
    this.plantationDate,
    this.isActive,
    this.plantationDateLang,
  });

  factory Plantation.fromJson(Map<String, dynamic> json) => Plantation(
        id: json["id"],
        cropName: json["cropName"],
        cropVareityName: json["cropVareityName"],
        noOfPlants: json["noOfPlants"],
        plantationArea: json["plantationArea"],
        plantationDateLang: json["plantationDateLang"],
        plantationDate: json["plantationDate"],
        // plantationDate: json["plantationDate"] == null
        //     ? null
        //     : DateTime.parse(json["plantationDate"]),
        isActive: json["isActive"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "cropName": cropName,
        "cropVareityName": cropVareityName,
        "noOfPlants": noOfPlants,
        "plantationArea": plantationArea,
        "plantationDateLang": plantationDateLang,
        "plantationDate": plantationDate,
        // "plantationDate":
        //     "${plantationDate!.year.toString().padLeft(4, '0')}-${plantationDate!.month.toString().padLeft(2, '0')}-${plantationDate!.day.toString().padLeft(2, '0')}",

        "isActive": isActive,
      };
}

class AllFBCoordinates {
  int? farmBlockId;
  String? farmBlockName;
  String? acerage;
  String? areaAsPerGPS;
  String? soilType;
  List<FarmBlockCoordinate>? fbCoordinate;
  List<CropsModel>? crops;

  AllFBCoordinates(
      {this.farmBlockId,
      this.farmBlockName,
      this.acerage,
      this.areaAsPerGPS,
      this.soilType,
      this.fbCoordinate,
      this.crops});

  factory AllFBCoordinates.fromJson(Map<String, dynamic> json) =>
      AllFBCoordinates(
        farmBlockId: json["farmBlockId"],
        farmBlockName: json['farmBlockName'],
        acerage: json['acerage'],
        areaAsPerGPS: json['areaAsPerGPS'],
        soilType: json['soilType'],
        fbCoordinate: json["fbCoordinate"] == null
            ? []
            : List<FarmBlockCoordinate>.from(json["fbCoordinate"]!
                .map((x) => FarmBlockCoordinate.fromJson(x))),
        crops: json["crops"] == null
            ? []
            : List<CropsModel>.from(
                json["crops"]!.map((x) => CropsModel.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "farmBlockId": farmBlockId,
        'farmBlockName': farmBlockName,
        'acerage': acerage,
        'areaAsPerGPS': areaAsPerGPS,
        'soilType': soilType,
        "fbCoordinate": fbCoordinate == null
            ? []
            : List<dynamic>.from(fbCoordinate!.map((x) => x.toJson())),
        "crops": crops == null
            ? []
            : List<dynamic>.from(crops!.map((x) => x.toJson())),
      };
}

class CropsModel {
  String? cropName;

  CropsModel({
    this.cropName,
  });

  factory CropsModel.fromJson(Map<String, dynamic> json) => CropsModel(
        cropName: json["cropName"],
      );

  Map<String, dynamic> toJson() => {
        "cropName": cropName,
      };
}
