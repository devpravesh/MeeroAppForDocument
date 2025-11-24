class LevelModel {
  dynamic levelId;
  String? levelName;

  LevelModel({this.levelId, this.levelName});

  factory LevelModel.fromJson(Map<String, dynamic> json) => LevelModel(
        levelId: json["levelId"],
        levelName: json["levelName"],
      );

  Map<String, dynamic> toJson() => {
        "levelId": levelId,
        "levelName": levelName,
      };
}