class LeafColorModel {
  dynamic leafColorId;
  String? leafColorName;

  LeafColorModel({this.leafColorId, this.leafColorName});

  factory LeafColorModel.fromJson(Map<String, dynamic> json) => LeafColorModel(
        leafColorId: json["leafColorId"],
        leafColorName: json["leafColorName"],
      );

  Map<String, dynamic> toJson() => {
        "leafColorId": leafColorId,
        "leafColorName": leafColorName,
      };
}