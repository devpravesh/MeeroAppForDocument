import 'dart:convert';

FarmBlockForAdvisory farmBlockForAdvisoryFromJson(String str) =>
    FarmBlockForAdvisory.fromJson(json.decode(str));

String farmBlockForAdvisoryToJson(FarmBlockForAdvisory data) =>
    json.encode(data.toJson());

class FarmBlockForAdvisory {
  String? status;
  List<FarmBlock>? farmBlock;

  FarmBlockForAdvisory({this.status, this.farmBlock});

  FarmBlockForAdvisory.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['farmBlock'] != null) {
      farmBlock = <FarmBlock>[];
      json['farmBlock'].forEach((v) {
        farmBlock!.add(FarmBlock.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (farmBlock != null) {
      data['farmBlock'] = farmBlock!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FarmBlock {
  dynamic farmBlockId;
  String? farmBlockName;
  String? farmBlockExtension;
  List? farmBlockCoordinate;
  List? multispectral;
  FarmBlock(
      {this.farmBlockId,
      this.farmBlockName,
      this.farmBlockExtension,
      this.farmBlockCoordinate,
      this.multispectral});

  FarmBlock.fromJson(Map<String, dynamic> json) {
    farmBlockId = json['farmBlockId'];
    farmBlockName = json['farmBlockName'];
    farmBlockExtension = json['farmBlockExtension'];
    farmBlockCoordinate = json[
        'farmBlockCoordinate']; // Adding this for Offline adivisory Data coming from API
    multispectral = json[
        'multispectral']; // Adding this for Offline adivisory Data coming from API
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['farmBlockId'] = farmBlockId;
    data['farmBlockName'] = farmBlockName;
    data['farmBlockExtension'] = farmBlockExtension;
    data['farmBlockCoordinate'] = farmBlockCoordinate;
    data['multispectral'] = multispectral;
    return data;
  }
}
