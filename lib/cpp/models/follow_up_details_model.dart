class FollowupDetailModel {
  final String? followupDate;
  final String? followupDateLang;
  final String? followupRemarks;
  final String? filePath;

  FollowupDetailModel({
    this.followupDate,
    this.followupDateLang,
    this.followupRemarks,
    this.filePath,
  });

  factory FollowupDetailModel.fromJson(Map<String, dynamic> json) {
    return FollowupDetailModel(
      followupDate: json['followupDate'],
      followupDateLang: json['followupDateLang'],
      followupRemarks: json['followupRemarks'],
      filePath: json['filePath'],
    );
  }
}
