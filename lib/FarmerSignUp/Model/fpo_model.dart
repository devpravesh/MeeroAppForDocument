class FpoModel {
  int? companyId;
  String? title;

  FpoModel({
    this.companyId,
    this.title,
  });

  factory FpoModel.fromJson(Map<String, dynamic> json) => FpoModel(
        companyId: json["companyId"],
        title: json["title"],
      );

  Map<String, dynamic> toJson() => {
        "companyId": companyId,
        "title": title,
      };
}
