import 'dart:convert';

GradeModel gradeModelFromJson(String str) =>
    GradeModel.fromJson(json.decode(str));

String gradeModelToJson(GradeModel data) => json.encode(data.toJson());

class GradeModel {
  String? status;
  List<Grade>? grade;

  GradeModel({this.status, this.grade});

  GradeModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['grade'] != null) {
      grade = <Grade>[];
      json['grade'].forEach((v) {
        grade!.add(Grade.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = this.status;
    if (this.grade != null) {
      data['grade'] = this.grade!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Grade {
  String? grade;
  int? gradeId;

  Grade({this.grade, this.gradeId});

  Grade.fromJson(Map<String, dynamic> json) {
    grade = json['grade'];
    gradeId = json['gradeId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['grade'] = this.grade;
    data['gradeId'] = this.gradeId;
    return data;
  }
}
