class OthwerFileModel {
  String? filePath;

  OthwerFileModel({
    this.filePath,
  });

  factory OthwerFileModel.fromJson(Map<String, dynamic> json) =>
      OthwerFileModel(
        filePath: json["filePath"],
      );

  Map<String, dynamic> toJson() => {
        "filePath": filePath,
      };
}