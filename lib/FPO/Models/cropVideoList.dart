import 'dart:convert';

CropWiseBrandVideoListResponse cropWiseBrandVideoListResponseFromJson(
        String str) =>
    CropWiseBrandVideoListResponse.fromJson(json.decode(str));

String cropWiseBrandVideoListResponseToJson(
        CropWiseBrandVideoListResponse data) =>
    json.encode(data.toJson());

class CropWiseBrandVideoListResponse {
  String? status;
  List<CropBrandVideoList>? cropBrandVideoList;

  CropWiseBrandVideoListResponse({this.status, this.cropBrandVideoList});

  CropWiseBrandVideoListResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['cropBrandVideoList'] != null) {
      cropBrandVideoList = <CropBrandVideoList>[];
      json['cropBrandVideoList'].forEach((v) {
        cropBrandVideoList!.add(CropBrandVideoList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.cropBrandVideoList != null) {
      data['cropBrandVideoList'] =
          this.cropBrandVideoList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CropBrandVideoList {
  int? cropId;
  String? cropName;
  int? isUploaded;

  CropBrandVideoList({this.cropId, this.cropName, this.isUploaded});

  CropBrandVideoList.fromJson(Map<String, dynamic> json) {
    cropId = json['cropId'];
    cropName = json['cropName'];
    isUploaded = json['isUploaded'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['cropId'] = this.cropId;
    data['cropName'] = this.cropName;
    data['isUploaded'] = this.isUploaded;
    return data;
  }
}
