class CPPCompositPitModel {
  final int? id;
  final String? title;
  final int? isAddAllowed;
  String? minStartDate;
  String? minEndDate;
  String? filePath;

  CPPCompositPitModel({
    this.id,
    this.title,
    this.isAddAllowed,
    this.minStartDate,
    this.minEndDate,
    this.filePath,
  });

  factory CPPCompositPitModel.fromJson(Map<String, dynamic> json) {
    return CPPCompositPitModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? ''),
      title: json['title']?.toString(),
      isAddAllowed: json['isAddAllowed'] is int
          ? json['isAddAllowed']
          : int.tryParse(json['isAddAllowed']?.toString() ?? ''),
      minStartDate: json['minStartDate'],
      minEndDate: json['minEndDate'],
      filePath: json['filePath'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isAddAllowed': isAddAllowed,
      'minStartDate': minStartDate,
      'minEndDate': minEndDate,
      'filePath': filePath,
    };
  }
}
