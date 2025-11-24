import 'dart:convert';

ProfilePhotoUpdateResponse profilePhotoUpdateResponseFromJson(String str) =>
    ProfilePhotoUpdateResponse.fromJson(json.decode(str));

String profilePhotoUpdateResponseToJson(ProfilePhotoUpdateResponse data) =>
    json.encode(data.toJson());

class ProfilePhotoUpdateResponse {
  String? status;

  ProfilePhotoUpdateResponse({this.status});

  ProfilePhotoUpdateResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    return data;
  }
}
