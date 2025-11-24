import 'other_file_model.dart';

class DiseaseModel {
  dynamic id;
  dynamic diseaseProductId;
  String? title;
  String? filePath;
  String? productName;
  String? dosage;
  String? productFilePath;
  List<OthwerFileModel>? otherFile;

  DiseaseModel(
      {this.id,
      this.diseaseProductId,
      this.title,
      this.filePath,
      this.productName,
      this.dosage,
      this.productFilePath,
      this.otherFile});

  factory DiseaseModel.fromJson(Map<String, dynamic> json) => DiseaseModel(
        id: json["id"],
        diseaseProductId: json["diseaseProductId"],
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
        'diseaseProductId': diseaseProductId,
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