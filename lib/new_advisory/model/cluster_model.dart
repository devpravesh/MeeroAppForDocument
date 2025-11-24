class ClusterModel {
  dynamic id;
  String? clusterName;

  ClusterModel({this.id, this.clusterName});

  factory ClusterModel.fromJson(Map<String, dynamic> json) => ClusterModel(
        id: json["id"],
        clusterName: json["clusterName"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "clusterName": clusterName,
      };
}
