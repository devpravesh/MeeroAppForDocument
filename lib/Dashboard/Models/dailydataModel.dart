// To parse this JSON data, do
//
//     final dailydataModel = dailydataModelFromJson(jsonString);

import 'dart:convert';

DailydataModel dailydataModelFromJson(String str) =>
    DailydataModel.fromJson(json.decode(str));

String dailydataModelToJson(DailydataModel data) => json.encode(data.toJson());

class DailydataModel {
  String? status;
  dynamic isTopSensorAvailable;
  dynamic isMiddleSensorAvailable;
  dynamic isBottomSensorAvailable;
  bool? isATRHSensorAvailable;
  bool? isLeafSensorAvailable;
  List<Datum>? data;
  List<Irrigation>? irrigation;
  List<IrrigationObservation>? irrigationObservation;

  DailydataModel(
      {this.status,
      this.isTopSensorAvailable,
      this.isMiddleSensorAvailable,
      this.isBottomSensorAvailable,
      this.isATRHSensorAvailable,
      this.isLeafSensorAvailable,
      this.data,
      this.irrigation,
      this.irrigationObservation});

  factory DailydataModel.fromJson(Map<String, dynamic> json) => DailydataModel(
      status: json["status"],
      isTopSensorAvailable: json["isTopSensorAvailable"],
      isMiddleSensorAvailable: json["isMiddleSensorAvailable"],
      isBottomSensorAvailable: json["isBottomSensorAvailable"],
      isATRHSensorAvailable: json["IsATRHSensorAvailable"],
      isLeafSensorAvailable: json["IsLeafSensorAvailable"],
      data: json["data"] == null
          ? []
          : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
      irrigation: json["irrigation"] == null
          ? []
          : List<Irrigation>.from(
              json["irrigation"]!.map((x) => Irrigation.fromJson(x))),
      irrigationObservation: json['irrigationObservation'] == null
          ? []
          : List<IrrigationObservation>.from(json["irrigationObservation"]!
              .map((x) => IrrigationObservation.fromJson(x))));
  Map<String, dynamic> toJson() => {
        "status": status,
        "isTopSensorAvailable": isTopSensorAvailable,
        "isMiddleSensorAvailable": isMiddleSensorAvailable,
        "isBottomSensorAvailable": isBottomSensorAvailable,
        "IsATRHSensorAvailable": isATRHSensorAvailable,
        "IsLeafSensorAvailable": isLeafSensorAvailable,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "irrigation": irrigation == null
            ? []
            : List<dynamic>.from(irrigation!.map((x) => x.toJson())),
        "irrigationObservation": irrigationObservation == null
            ? []
            : List<dynamic>.from(irrigationObservation!.map((x) => x.toJson())),
      };
}

class Datum {
  DateTime? recordDateTime;
  String? sensorId;
  var topsensor;
  dynamic middlesensor;
  dynamic bottomsensor;
  dynamic tempraturesensor;
  dynamic humiditysensor;
  dynamic leafwetnesssensor;

  Datum(
      {this.recordDateTime,
      this.sensorId,
      this.topsensor,
      this.middlesensor,
      this.bottomsensor,
      this.tempraturesensor,
      this.humiditysensor,
      this.leafwetnesssensor});

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        recordDateTime: json["recordDateTime"] == null
            ? null
            : DateTime.parse(json["recordDateTime"]),
        sensorId: json["sensorId"],
        topsensor: json["topsensor"],
        middlesensor: json["middlesensor"],
        bottomsensor: json["bottomsensor"],
        tempraturesensor: json["tempraturesensor"],
        humiditysensor: json["humiditysensor"],
        leafwetnesssensor: json["leafwetnesssensor"],
      );

  Map<String, dynamic> toJson() => {
        "recordDateTime": recordDateTime?.toIso8601String(),
        "sensorId": sensorId,
        "topsensor": topsensor,
        "middlesensor": middlesensor,
        "bottomsensor": bottomsensor,
        "tempraturesensor": tempraturesensor,
        "humiditysensor": humiditysensor,
        "leafwetnesssensor": leafwetnesssensor,
      };
}

class Irrigation {
  int? id;
  DateTime? irrigationDate;
  DateTime? fromTime;
  DateTime? toTime;
  dynamic toTimeActual;
  dynamic quantity;
  String? type;

  Irrigation(
      {this.id,
      this.irrigationDate,
      this.fromTime,
      this.toTime,
      this.toTimeActual,
      this.quantity,
      this.type});

  factory Irrigation.fromJson(Map<String, dynamic> json) => Irrigation(
      id: json["id"],
      irrigationDate: json["irrigationDate"] == null
          ? null
          : DateTime.parse(json["irrigationDate"]),
      fromTime:
          json["fromTime"] == null ? null : DateTime.parse(json["fromTime"]),
      toTime: json["toTime"] == null ? null : DateTime.parse(json["toTime"]),
      quantity: json["quantity"],
      toTimeActual: json["toTimeActual"],
      type: json["type"]);

  Map<String, dynamic> toJson() => {
        "id": id,
        "irrigationDate":
            "${irrigationDate!.year.toString().padLeft(4, '0')}-${irrigationDate!.month.toString().padLeft(2, '0')}-${irrigationDate!.day.toString().padLeft(2, '0')}",
        "fromTime": fromTime?.toIso8601String(),
        "toTime": toTime?.toIso8601String(),
        "toTimeActual": toTimeActual,
        "quantity": quantity,
        "type": type
      };
}

class IrrigationObservation {
  String? recordType;
  int? id;
  String? irrigationObservationDate;
  String? irrigationDateLang;
  String? type;
  String? irrigationSystemName;
  String? fromTime;
  String? toTime;
  dynamic toTimeActual;
  dynamic quantity;
  String? observationDateLang;
  String? topSensorStatus;
  String? middleSensorStatus;
  String? bottomSensorStatus;
  String? observation;
  String? conversationDate;
  String? conversationDateLang;
  String? conversation;

  IrrigationObservation(
      {this.recordType,
      this.id,
      this.irrigationObservationDate,
      this.irrigationDateLang,
      this.type,
      this.irrigationSystemName,
      this.fromTime,
      this.toTime,
      this.toTimeActual,
      this.quantity,
      this.observationDateLang,
      this.topSensorStatus,
      this.middleSensorStatus,
      this.bottomSensorStatus,
      this.observation,
      this.conversationDate,
      this.conversationDateLang,
      this.conversation});

  IrrigationObservation.fromJson(Map<String, dynamic> json) {
    recordType = json['recordType'];
    id = json['id'];
    irrigationObservationDate = json['irrigationObservationDate'];
    irrigationDateLang = json['irrigationDateLang'];
    type = json['type'];
    irrigationSystemName = json['irrigationSystemName'];
    fromTime = json['fromTime'];
    toTime = json['toTime'];
    toTimeActual = json['toTimeActual'];
    quantity = json['quantity'];
    observationDateLang = json['observationDateLang'];
    topSensorStatus = json['topSensorStatus'];
    middleSensorStatus = json['middleSensorStatus'];
    bottomSensorStatus = json['bottomSensorStatus'];
    observation = json['observation'];
    conversationDate = json['conversationDate'];
    conversationDateLang = json['conversationDateLang'];
    conversation = json['conversation'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['recordType'] = recordType;
    data['id'] = id;
    data['irrigationObservationDate'] = irrigationObservationDate;
    data['irrigationDateLang'] = irrigationDateLang;
    data['type'] = type;
    data['irrigationSystemName'] = irrigationSystemName;
    data['fromTime'] = fromTime;
    data['toTime'] = toTime;
    data['toTimeActual'] = toTimeActual;
    data['quantity'] = quantity;
    data['observationDateLang'] = observationDateLang;
    data['topSensorStatus'] = topSensorStatus;
    data['middleSensorStatus'] = middleSensorStatus;
    data['bottomSensorStatus'] = bottomSensorStatus;
    data['observation'] = observation;
    data['conversationDate'] = conversationDate;
    data['conversationDateLang'] = conversationDateLang;
    data['conversation'] = conversation;
    return data;
  }
}
