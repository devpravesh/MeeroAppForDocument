import 'other_file_model.dart';

class PestModel {
  dynamic id;
  dynamic pestProductId;
  String? title;
  String? filePath;
  String? productName;
  String? dosage;
  String? productFilePath;
  List<OthwerFileModel>? otherFile;

  PestModel(
      {this.id,
      this.pestProductId,
      this.title,
      this.filePath,
      this.productName,
      this.dosage,
      this.productFilePath,
      this.otherFile});

  factory PestModel.fromJson(Map<String, dynamic> json) => PestModel(
        id: json["id"],
        pestProductId: json["pestProductId"],
        title: json["title"],
        filePath: json["filePath"],
        productName: json["productName"],
        dosage: json["dosage"],
        productFilePath: json["productFilePath"],
        otherFile: json["otherFile"] == null
            ? []
            : List<OthwerFileModel>.from(
                json["otherFile"]!.map((x) => OthwerFileModel.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        'pestProductId': pestProductId,
        "title": title,
        "filePath": filePath,
        "productName": productName,
        "dosage": dosage,
        "productFilePath": productFilePath,
        "otherFile": otherFile == null
            ? []
            : List<dynamic>.from(otherFile!.map((x) => x.toJson())),
      };
}