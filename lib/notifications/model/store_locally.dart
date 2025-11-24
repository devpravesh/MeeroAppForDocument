import 'package:hive/hive.dart';

Future<void> saveOfflineUpload(
  String notificationId,
  String notificationDetailId,
  String localAudioPath,
  String audioLanguage,
) async {
  Box box = Hive.box('pendingAudioUploads');

  final Map<String, dynamic> data = {
    "notificationId": notificationId,
    "notificationDetailId": notificationDetailId,
    "localAudioPath": localAudioPath,
    "audioLanguage": audioLanguage,
    "createdAt": DateTime.now().toIso8601String(),
  };

  await box.add(data);

  print("🔥 Saved offline upload: $data");
}
