import 'dart:convert';

FpoProductionFiltersModel fpoProductionFiltersModelFromJson(String str) =>
    FpoProductionFiltersModel.fromJson(json.decode(str));

String fpoProductionFiltersModelToJson(FpoProductionFiltersModel data) =>
    json.encode(data.toJson());

class FpoProductionFiltersModel {
  String? status;
  List<int>? filterYears;
  List<String>? filterCropsName;
  List<String>? filterSeasons;

  FpoProductionFiltersModel(
      {this.status,
      this.filterYears,
      this.filterCropsName,
      this.filterSeasons});

  FpoProductionFiltersModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    filterYears = json['filterYears'].cast<int>();
    filterCropsName = json['filterCropsName'].cast<String>();
    filterSeasons = json['filterSeasons'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    data['filterYears'] = this.filterYears;
    data['filterCropsName'] = this.filterCropsName;
    data['filterSeasons'] = this.filterSeasons;
    return data;
  }
}
