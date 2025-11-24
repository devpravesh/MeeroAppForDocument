class MappedFPOFarmerModel {
  int? companyId;
  String? title;
  String? location;
  String? avatar;

  MappedFPOFarmerModel({
    this.companyId,
    this.title,
    this.location,this.avatar,
  });

  factory MappedFPOFarmerModel.fromJson(Map<String, dynamic> json) =>
      MappedFPOFarmerModel(
        companyId: json["companyId"],
        title: json["title"],
        location: json['location'],
        avatar:json['avatar']

      );

  Map<String, dynamic> toJson() => {
        "companyId": companyId,
        "title": title,
        "location":avatar,
        "avatar":avatar,
      };
}
