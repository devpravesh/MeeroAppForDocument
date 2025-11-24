import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:meerolink/notifications/controller/notification_controller.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/constants.dart';

class PendingUploadsScreen extends StatelessWidget {
  final controller = Get.find<NotificationController>();

  // audio player
  final AudioPlayer player = AudioPlayer();
  final RxInt playingIndex = (-1).obs; // -1 = none

  @override
  Widget build(BuildContext context) {
    controller.getPendingUploadList();

    return Scaffold(
      appBar: customAppBar(
        "Pending Audio Uploads".tr,
      ),
      body: Obx(() {
        final pendingList = controller.pendingUploads;

        if (pendingList.isEmpty) {
          return Center(child: Text("No pending recordings".tr));
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: pendingList.length,
                itemBuilder: (context, index) {
                  final item = pendingList[index];

                  return Obx(() {
                    final isPlaying = playingIndex.value == index;

                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: Icon(Icons.audiotrack, color: Colors.blue),
                        title: Text("Notification: ${item['notificationId']}"),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("${"Language".tr}: ${item['audioLanguage']}"),
                            Text(
                                "${'file'.tr}: ${item['localAudioPath'].split('/').last}"),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // ▶ Play or ■ Stop
                            IconButton(
                              icon: Icon(
                                isPlaying ? Icons.stop : Icons.play_arrow,
                                color: Colors.green,
                              ),
                              onPressed: () async {
                                if (isPlaying) {
                                  await player.stop();
                                  playingIndex.value = -1;
                                } else {
                                  await player.stop(); // stop previous audio
                                  await player.play(
                                      DeviceFileSource(item['localAudioPath']));
                                  playingIndex.value = index;

                                  // auto reset when done
                                  player.onPlayerComplete.listen((event) {
                                    playingIndex.value = -1;
                                  });
                                }
                              },
                            ),

                            // 🗑 Delete
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                Hive.box('pendingAudioUploads').deleteAt(index);
                                controller.getPendingUploadList();
                                DialogUtils.getsuccesssnack(
                                    "Deleted successfully.".tr);

                                // Stop if deleted file was playing
                                if (playingIndex.value == index) {
                                  await player.stop();
                                  playingIndex.value = -1;
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  });
                },
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: MLButton(
                  onTap: () async {
                    await controller.uploadPendingFiles();
                    controller.getPendingUploadList();
                  },
                  text: "Upload All Pending Files".tr,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
