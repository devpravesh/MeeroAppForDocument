// To parse this JSON data, do
//
//     final countryModel = countryModelFromJson(jsonString);

import 'dart:convert';

CountryModel countryModelFromJson(String str) =>
    CountryModel.fromJson(json.decode(str));

String countryModelToJson(CountryModel data) => json.encode(data.toJson());

class CountryModel {
  String status;
  Country country;

  CountryModel({
    required this.status,
    required this.country,
  });

  factory CountryModel.fromJson(Map<String, dynamic> json) => CountryModel(
        status: json["status"],
        country: Country.fromJson(json["country"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "country": country.toJson(),
      };
  @override
  bool operator ==(other) {
    return other is CountryModel && other.country == country;
  }

  @override
  int get hashCode => country.hashCode;
}

class Country {
  int countryId;
  String countryName;

  Country({
    required this.countryId,
    required this.countryName,
  });

  factory Country.fromJson(Map<String, dynamic> json) => Country(
        countryId: json["countryId"],
        countryName: json["countryName"],
      );

  Map<String, dynamic> toJson() => {
        "countryId": countryId,
        "countryName": countryName,
      };
  @override
  bool operator ==(other) {
    return other is Country && other.countryId == countryId;
  }

  @override
  int get hashCode => countryId.hashCode;
}

//

//

//

// To parse this JSON data, do
//
//     final stateModel = stateModelFromJson(jsonString);

StateModel stateModelFromJson(String str) =>
    StateModel.fromJson(json.decode(str));

String stateModelToJson(StateModel data) => json.encode(data.toJson());

class StateModel {
  String? status;
  List<State>? state;

  StateModel({
    this.status,
    this.state,
  });

  factory StateModel.fromJson(Map<String, dynamic> json) => StateModel(
        status: json["status"],
        state: List<State>.from(json["state"].map((x) => State.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "state": List<dynamic>.from(state!.map((x) => x.toJson())),
      };
}

class State {
  int stateId;
  String stateName;

  State({
    required this.stateId,
    required this.stateName,
  });

  factory State.fromJson(Map<String, dynamic> json) => State(
        stateId: json["stateId"],
        stateName: json["stateName"],
      );

  Map<String, dynamic> toJson() => {
        "stateId": stateId,
        "stateName": stateName,
      };

  @override
  bool operator ==(other) {
    return other is State && other.stateId == stateId;
  }

  @override
  int get hashCode => stateId.hashCode;
}

//

//

//

//
// To parse this JSON data, do
//
//     final cityPincodeModel = cityPincodeModelFromJson(jsonString);

CityPincodeModel cityPincodeModelFromJson(String str) =>
    CityPincodeModel.fromJson(json.decode(str));

String cityPincodeModelToJson(CityPincodeModel data) =>
    json.encode(data.toJson());

class CityPincodeModel {
  String status;
  List<City> city;
  List<Pincode> pincode;

  CityPincodeModel({
    required this.status,
    required this.city,
    required this.pincode,
  });

  factory CityPincodeModel.fromJson(Map<String, dynamic> json) =>
      CityPincodeModel(
        status: json["status"],
        city: List<City>.from(json["city"].map((x) => City.fromJson(x))),
        pincode:
            List<Pincode>.from(json["pincode"].map((x) => Pincode.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "city": List<dynamic>.from(city.map((x) => x.toJson())),
        "pincode": List<dynamic>.from(pincode.map((x) => x.toJson())),
      };
}

class City {
  int cityId;
  String cityName;

  City({
    required this.cityId,
    required this.cityName,
  });

  factory City.fromJson(Map<String, dynamic> json) => City(
        cityId: json["cityId"],
        cityName: json["cityName"],
      );

  Map<String, dynamic> toJson() => {
        "cityId": cityId,
        "cityName": cityName,
      };

  @override
  bool operator ==(other) {
    return other is City && other.cityId == cityId;
  }

  @override
  int get hashCode => cityId.hashCode;
}

class Pincode {
  int pincodeId;
  String pincodeName;

  Pincode({
    required this.pincodeId,
    required this.pincodeName,
  });

  factory Pincode.fromJson(Map<String, dynamic> json) => Pincode(
        pincodeId: json["pincodeId"],
        pincodeName: json["pincodeName"],
      );

  Map<String, dynamic> toJson() => {
        "pincodeId": pincodeId,
        "pincodeName": pincodeName,
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Pincode && other.pincodeId == pincodeId;
  }

  @override
  int get hashCode => pincodeId.hashCode;
}
