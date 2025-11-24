import 'follow_up_details_model.dart';

class CycleDetailModel {
  final int id;
  final String? startDate;
  final String? startDateLang;
  final String? endDate;
  final String? endDateLang;
  final String? usedDate;
  final String? usedDateLang;
  final String? usedFarmBlock;
  final String? usedCrop;
  final String? usedRemarks;
  
  final List<FollowupDetailModel>? followupDetails;

  CycleDetailModel({
    required this.id,
    this.startDate,
    this.startDateLang,
    this.endDate,
    this.endDateLang,
    this.usedDate,
    this.usedDateLang,
    this.usedFarmBlock,
    this.usedCrop,
    this.usedRemarks,
    // this.latitude,
    // this.longitude,
    required this.followupDetails,
  });

  factory CycleDetailModel.fromJson(Map<String, dynamic> json) {
    return CycleDetailModel(
      id: json['id'] ?? 0,
      startDate: json['startDate'],
      startDateLang: json['startDateLang'],
      endDate: json['endDate'],
      endDateLang: json['endDateLang'],
      usedDate: json['usedDate'],
      usedDateLang: json['usedDateLang'],
      usedFarmBlock: json['usedFarmBlock'],
      usedCrop: json['usedCrop'],
      usedRemarks: json['usedRemarks'],
      // latitude: json['latitude'],
      // longitude: json['longitude'],
      followupDetails: (json['FollowupDetails'] as List<dynamic>?)
              ?.map((e) => FollowupDetailModel.fromJson(e))
              .toList() ??
          [],
    );
  }
}
