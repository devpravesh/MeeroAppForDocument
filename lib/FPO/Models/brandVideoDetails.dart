import 'dart:convert';

BrandVideoDetailsResponse brandVideoDetailsResponseFromJson(String str) =>
    BrandVideoDetailsResponse.fromJson(json.decode(str));

String brandVideoDetailsResponseToJson(BrandVideoDetailsResponse data) =>
    json.encode(data.toJson());

class BrandVideoDetailsResponse {
  String? status;
  BrandVideo? brandVideo;

  BrandVideoDetailsResponse({this.status, this.brandVideo});

  BrandVideoDetailsResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    brandVideo = json['brandVideo'] != null
        ? BrandVideo.fromJson(json['brandVideo'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.brandVideo != null) {
      data['brandVideo'] = this.brandVideo!.toJson();
    }
    return data;
  }
}

class BrandVideo {
  String? brandFilePath;
  String? videoFilePath;
  String? videoURL;

  BrandVideo({this.brandFilePath, this.videoFilePath, this.videoURL});

  BrandVideo.fromJson(Map<String, dynamic> json) {
    brandFilePath = json['brandFilePath'];
    videoFilePath = json['videoFilePath'];
    videoURL = json['videoURL'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['brandFilePath'] = this.brandFilePath;
    data['videoFilePath'] = this.videoFilePath;
    data['videoURL'] = this.videoURL;
    return data;
  }
}
