import 'package:meerolink/MoistureSensor/Model/moisture_sensor_model.dart';
import 'package:dio/dio.dart';
import 'dart:convert';
import 'dart:developer';
import 'package:fluttertoast/fluttertoast.dart';

import '../../utils/network_service/network_client.dart';
import '../Model/farmerlist_model.dart';

class MoistureSensorServices {
  getMoistureSensors(
    var pageNo,
  ) async {
    final response = await NetworkClient().get(
        url: "/viewFarmBlockGatewayMappingList",
        params: ({
          "page": pageNo,
        }),
        isCompanyId: false);
    // log(response.toString(), name: "Moisture Sensors");
    if (response.statusCode == 200) {
      if (response.data['status'] == "success") {
        return MoistureSensorModel.fromJson(response.data);
      } else {
        log(response.data['msg'].toString(), name: "Status");
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      }
    }
  }

  getfarmer(var search) async {
    final response = await NetworkClient().get(
        url: "/fgmfarmerslist",
        params: ({
          "search": search,
        }),
        isCompanyId: true);
    // log(response.toString(), name: "farmerlist");
    if (response.statusCode == 200) {
      if (response.data['status'] == "success") {
        return FarmerListModel.fromJson(response.data);
      } else {
        log(response.data['msg'].toString(), name: "Status");
        Fluttertoast.showToast(
          msg: response.data['msg'].toString(),
        );
      }
    }
  }
}

class BackendService {
  static final dio = Dio();

  static Future<List<Map<String, String>>> getSuggestions(String query) async {
    if (query.isEmpty && query.length < 3) {
      print('Query needs to be at least 3 chars');
      return Future.value([]);
    }
    final response = await NetworkClient().get(
        url: "/fgmfarmerslist",
        params: ({
          "search": query,
        }),
        isCompanyId: true);
    List<Suggestion> suggestions = [];
    if (response.statusCode == 200) {
      Iterable json = response.data["farmer"];
      suggestions = List<Suggestion>.from(
          json.map((model) => Suggestion.fromJson(model)));
      print(suggestions.toString());
      print('Number of suggestion: ${suggestions.length}.');
    } else {
      print('Request failed with status: ${response.statusCode}.');
    }

    return Future.value(suggestions
        .map((e) => {
              'name': "${e.salutation!} ${e.firstName!} ${e.lastName!}",
              'farmerid': e.farmerId.toString(),
              'companyId': e.companyId.toString(),
              'cityName': e.cityName!,
              'farmblock': jsonEncode(e.farmblocks!)
            })
        .toList());
  }
}

class Suggestion {
  int? farmerId;
  int? companyId;
  String? salutation;
  String? firstName;
  String? middleName;
  String? lastName;
  String? mobile;
  String? cityName;
  List<Farmblock>? farmblocks;

  Suggestion({
    this.farmerId,
    this.companyId,
    this.salutation,
    this.firstName,
    this.middleName,
    this.lastName,
    this.mobile,
    this.cityName,
    this.farmblocks,
  });

  factory Suggestion.fromJson(Map<String, dynamic> json) {
    return Suggestion(
      farmerId: json["farmerId"],
      companyId: json["companyId"] ?? 0,
      salutation: json["salutation"]!,
      firstName: json["firstName"],
      middleName: json["middleName"],
      lastName: json["lastName"],
      mobile: json["mobile"],
      cityName: json["cityName"],
      farmblocks: json["farmblocks"] == null
          ? []
          : List<Farmblock>.from(
              json["farmblocks"]!.map((x) => Farmblock.fromJson(x))),
    );
  }
}

class Farmblock {
  int? farmBlockId;
  String? farmBlockExtension;

  Farmblock({
    this.farmBlockId,
    this.farmBlockExtension,
  });

  factory Farmblock.fromJson(Map<String, dynamic> json) => Farmblock(
        farmBlockId: json["farmBlockId"],
        farmBlockExtension: json["farmBlockExtension"],
      );

  Map<String, dynamic> toJson() => {
        "farmBlockId": farmBlockId,
        "farmBlockExtension": farmBlockExtension,
      };
}
