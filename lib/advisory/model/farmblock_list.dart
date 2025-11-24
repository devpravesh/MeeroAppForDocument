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
        farmBlock!.add(new FarmBlock.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.farmBlock != null) {
      data['farmBlock'] = this.farmBlock!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FarmBlock {
  dynamic farmBlockId;
  String? farmBlockName;
  String? farmBlockExtension;

  FarmBlock({this.farmBlockId, this.farmBlockName, this.farmBlockExtension});

  FarmBlock.fromJson(Map<String, dynamic> json) {
    farmBlockId = json['farmBlockId'];
    farmBlockName = json['farmBlockName'];
    farmBlockExtension = json['farmBlockExtension'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['farmBlockId'] = this.farmBlockId;
    data['farmBlockName'] = this.farmBlockName;
    data['farmBlockExtension'] = this.farmBlockExtension;
    return data;
  }
}
