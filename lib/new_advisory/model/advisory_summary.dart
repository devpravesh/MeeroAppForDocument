import 'dart:convert';

import 'package:flutter/foundation.dart';

AdvisorySummary advisorySummaryFromJson(String str) =>
    AdvisorySummary.fromJson(json.decode(str));

String advisorySummaryToJson(AdvisorySummary data) =>
    json.encode(data.toJson());

class AdvisorySummary {
  String? status;
  List<FarmBlockCoordinate>? farmBlockCoordinate;
  List<Advisory>? advisory;
  List<Multispectral>? multispectral;

  AdvisorySummary(
      {this.status,
      this.farmBlockCoordinate,
      this.advisory,
      this.multispectral});

  AdvisorySummary.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['farmBlockCoordinate'] != null) {
      farmBlockCoordinate = <FarmBlockCoordinate>[];
      json['farmBlockCoordinate'].forEach((v) {
        farmBlockCoordinate!.add(FarmBlockCoordinate.fromJson(v));
      });
    }
    if (json['advisory'] != null) {
      advisory = <Advisory>[];
      json['advisory'].forEach((v) {
        advisory!.add(Advisory.fromJson(v));
      });
    }
    if (json['multispectral'] != null) {
      multispectral = <Multispectral>[];
      json['multispectral'].forEach((v) {
        multispectral!.add(Multispectral.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (farmBlockCoordinate != null) {
      data['farmBlockCoordinate'] =
          farmBlockCoordinate!.map((v) => v.toJson()).toList();
    }
    if (advisory != null) {
      data['advisory'] = advisory!.map((v) => v.toJson()).toList();
    }
    if (multispectral != null) {
      data['multispectral'] = multispectral!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FarmBlockCoordinate {
  String? latitude;
  String? longitude;

  FarmBlockCoordinate({this.latitude, this.longitude});

  FarmBlockCoordinate.fromJson(Map<String, dynamic> json) {
    latitude = json['latitude'];
    longitude = json['longitude'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    return data;
  }
}

class Advisory {
  int? id;
  String? latitude;
  String? longitude;
  String? advisoryDate;
  String? advisoryDateLang;
  String? status;
  String? ticketNo;

  // String? cropStage;
  // String? dateOfPlantation;
  // String? plantingDistance;
  // String? noOfPlantsPerAcre;
  // String? canopyLevel;
  // String? averagePlantHeight;
  // String? averagePlantDiameter;
  // String? noOfFruitsPerPlant;
  // String? leafColor;
  // String? stressCondition;
  // String? stressLevel;
  // String? overallPlantHealth;
  // String? fruitQuality;

  Advisory({
    this.id,
    this.latitude,
    this.longitude,
    this.advisoryDate,
    this.advisoryDateLang,
    this.status,
    this.ticketNo,
    // this.cropStage,
    // this.dateOfPlantation,
    // this.plantingDistance,
    // this.noOfPlantsPerAcre,
    // this.canopyLevel,
    // this.averagePlantHeight,
    // this.averagePlantDiameter,
    // this.noOfFruitsPerPlant,
    // this.leafColor,
    // this.stressCondition,
    // this.stressLevel,
    // this.overallPlantHealth,
    // this.fruitQuality,
  });

  Advisory.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    advisoryDate = json['advisoryDate'];
    advisoryDateLang = json['advisoryDateLang'];
    status = json['status'];
    ticketNo = json['ticketNo'];

    // cropStage = json['cropStage'];
    // dateOfPlantation = json['dateOfPlantation'];
    // plantingDistance = json['plantingDistance'];
    // noOfPlantsPerAcre = json['noOfPlantsPerAcre'];
    // canopyLevel = json['canopyLevel'];
    // averagePlantHeight = json['averagePlantHeight'];
    // averagePlantDiameter = json['averagePlantDiameter'];
    // noOfFruitsPerPlant = json['noOfFruitsPerPlant'];
    // leafColor = json['leafColor'];
    // stressCondition = json['stressCondition'];
    // stressLevel = json['stressLevel'];
    // overallPlantHealth = json['overallPlantHealth'];
    // fruitQuality = json['fruitQuality'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['advisoryDate'] = advisoryDate;
    data['advisoryDateLang'] = advisoryDateLang;
    data['status'] = status;
    data['ticketNo'] = ticketNo;

    // data['cropStage'] = cropStage;
    // data['dateOfPlantation'] = dateOfPlantation;
    // data['plantingDistance'] = plantingDistance;
    // data['noOfPlantsPerAcre'] = noOfPlantsPerAcre;
    // data['canopyLevel'] = canopyLevel;
    // data['averagePlantHeight'] = averagePlantHeight;
    // data['averagePlantDiameter'] = averagePlantDiameter;
    // data['noOfFruitsPerPlant'] = noOfFruitsPerPlant;
    // data['leafColor'] = leafColor;
    // data['stressCondition'] = stressCondition;
    // data['stressLevel'] = stressLevel;
    // data['overallPlantHealth'] = overallPlantHealth;
    // data['fruitQuality'] = fruitQuality;

    return data;
  }
}

class Multispectral {
  dynamic msiMasterId;
  String? scanDate;
  String? scanDateLang;
  String? type;
  String? url;
  String? urlScale;
  List? cluster;
  dynamic totalAdvisoryCount;
  dynamic mappedAdvisoryCount;

  Multispectral({
    this.msiMasterId,
    this.scanDate,
    this.scanDateLang,
    this.type,
    this.url,
    this.urlScale,
    this.cluster,
    this.totalAdvisoryCount,
    this.mappedAdvisoryCount,
  });

  Multispectral.fromJson(Map<String, dynamic> json) {
    msiMasterId = json['msiMasterId'];
    scanDate = json['scanDate'];
    scanDateLang = json['scanDateLang'];
    type = json['type'];
    url = json['url'];
    urlScale = json['urlScale'];
    cluster = json['cluster'];
    totalAdvisoryCount = json['totalAdvisoryCount'];
    mappedAdvisoryCount = json['mappedAdvisoryCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['msiMasterId'] = msiMasterId;
    data['scanDate'] = scanDate;
    data['scanDateLang'] = scanDateLang;
    data['type'] = type;
    data['url'] = url;
    data['urlScale'] = urlScale;
    data['cluster'] = cluster;
    data['totalAdvisoryCount'] = totalAdvisoryCount;
    data['mappedAdvisoryCount'] = mappedAdvisoryCount;
    return data;
  }

  // Override == for equality check
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Multispectral &&
          runtimeType == other.runtimeType &&
          msiMasterId == other.msiMasterId &&
          scanDate == other.scanDate &&
          scanDateLang == other.scanDateLang &&
          type == other.type &&
          url == other.url &&
          urlScale == other.urlScale &&
          listEquals(cluster, other.cluster) &&
          totalAdvisoryCount == other.totalAdvisoryCount &&
          mappedAdvisoryCount == other.mappedAdvisoryCount;

  // Override hashCode for using in collections like Set
  @override
  int get hashCode => Object.hash(msiMasterId, scanDate, type, url, urlScale,
      cluster, totalAdvisoryCount, mappedAdvisoryCount);
}
