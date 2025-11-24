import 'cycle_details_model.dart';

class CompostCycleResponseModel {
  final String status;
  final List<CycleDetailModel> cycleDetails;
  final dynamic latitude;
  final dynamic longitude;

  CompostCycleResponseModel({
    required this.status,
    required this.cycleDetails,
    this.latitude,
    this.longitude,
  });

  factory CompostCycleResponseModel.fromJson(Map<String, dynamic> json) {
    return CompostCycleResponseModel(
      status: json['status'] ?? '',
      cycleDetails: (json['cycleDetail'] as List<dynamic>?)
              ?.map((e) => CycleDetailModel.fromJson(e))
              .toList() ??
          [],
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }
}
