import 'dart:convert';

BMCDataModel bMCDataModelFromJson(String str) =>
    BMCDataModel.fromJson(json.decode(str));

String bMCDataModelToJson(BMCDataModel data) => json.encode(data.toJson());

class BMCDataModel {
  String? status;
  List<GridCompressor>? gridCompressor;
  List<BmcData>? bmcData;

  BMCDataModel({this.status, this.gridCompressor, this.bmcData});

  BMCDataModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['gridCompressor'] != null) {
      gridCompressor = <GridCompressor>[];
      json['gridCompressor'].forEach((v) {
        gridCompressor!.add(GridCompressor.fromJson(v));
      });
    }
    if (json['bmcData'] != null) {
      bmcData = <BmcData>[];
      json['bmcData'].forEach((v) {
        bmcData!.add(BmcData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (gridCompressor != null) {
      data['gridCompressor'] = gridCompressor!.map((v) => v.toJson()).toList();
    }
    if (bmcData != null) {
      data['bmcData'] = bmcData!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GridCompressor {
  String? gridOnPerc;
  String? gridOffPerc;
  String? compressorOnPerc;
  String? compressorOffPerc;
  int? gridAvailable;
  String? on;
  String? off;

  GridCompressor(
      {this.gridOnPerc,
      this.gridOffPerc,
      this.compressorOnPerc,
      this.compressorOffPerc,
      this.gridAvailable,
      this.on,
      this.off});

  GridCompressor.fromJson(Map<String, dynamic> json) {
    gridOnPerc = json['gridOnPerc'];
    gridOffPerc = json['gridOffPerc'];
    compressorOnPerc = json['compressorOnPerc'];
    compressorOffPerc = json['compressorOffPerc'];
    gridAvailable = json['gridAvailable'];
    on = 'ON';
    off = 'OFF';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['gridOnPerc'] = gridOnPerc;
    data['gridOffPerc'] = gridOffPerc;
    data['compressorOnPerc'] = compressorOnPerc;
    data['compressorOffPerc'] = compressorOffPerc;
    data['gridAvailable'] = gridAvailable;
    data['on'] = 'ON';
    data['off'] = 'OFF';
    return data;
  }
}

class BmcData {
  String? recordDate;
  String? recordTime;
  String? iceTemperature;
  String? panelVoltage;
  String? compressorSpeed;
  String? panelTemperature;
  String? batteryVoltage;

  BmcData(
      {this.recordDate,
      this.recordTime,
      this.iceTemperature,
      this.panelVoltage,
      this.compressorSpeed,
      this.panelTemperature,
      this.batteryVoltage});

  BmcData.fromJson(Map<String, dynamic> json) {
    recordDate = json['recordDate'];
    recordTime = json['recordTime'];
    iceTemperature = json['iceTemperature'];
    panelVoltage = json['panelVoltage'];
    compressorSpeed = json['compressorSpeed'];
    panelTemperature = json['panelTemperature'];
    batteryVoltage = json['batteryVoltage'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['recordDate'] = recordDate;
    data['recordTime'] = recordTime;
    data['iceTemperature'] = iceTemperature;
    data['panelVoltage'] = panelVoltage;
    data['compressorSpeed'] = compressorSpeed;
    data['panelTemperature'] = panelTemperature;
    data['batteryVoltage'] = batteryVoltage;
    return data;
  }
}
