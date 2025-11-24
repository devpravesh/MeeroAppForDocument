class StressConditionModel {
  dynamic stressConditionId;
  String? stressConditionName;

  StressConditionModel({this.stressConditionId, this.stressConditionName});

  factory StressConditionModel.fromJson(Map<String, dynamic> json) =>
      StressConditionModel(
        stressConditionId: json["stressConditionId"],
        stressConditionName: json["stressConditionName"],
      );

  Map<String, dynamic> toJson() => {
        "stressConditionId": stressConditionId,
        "stressConditionName": stressConditionName,
      };
}