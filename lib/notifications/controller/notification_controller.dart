import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:hive/hive.dart';
import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/FPO/Models/notificationdetail.dart';
import 'package:meerolink/FPO/Models/viewNotifications.dart';
import 'package:meerolink/notifications/model/store_locally.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/api_params.dart';
import 'package:meerolink/utils/network_service/network_client.dart';
import 'package:flutter/cupertino.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:meerolink/utils/utils.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:path/path.dart' as pathh;

class NotificationController extends NetworkClient {
  var showFilter = false.obs;
  var isNotificationLoading = false.obs;
  var isError = false;
  var notificationList = List<dynamic>.empty(growable: true).obs;
  var listOfNotification = List<dynamic>.empty(growable: true).obs;
  var listOfNotificationCategories = List<dynamic>.empty(growable: true).obs;
  RxString selectedCategory = ''.obs;
  RxString selectedReadStatus = ''.obs;
  RxBool showButton = false.obs;
  var relatedPage;
  var relatedId;
  // String fromDate = '';
  // String toDate = '';
  late ViewNotifications viewNotifications;
  TextEditingController fromDate = TextEditingController();
  TextEditingController toDate = TextEditingController();
  @override
  onInit() async {
    await Hive.openBox('pendingAudioUploads');
    getPendingUploadList();
    clearData();
    audioPlayer = AudioPlayer();
    audioRecord = AudioRecorder();
    super.onInit();
  }

  void clearData() {
    audioFile = null;
    isRecording = false.obs;
    audioFileName = '';
    audioPath = "";
    playing = false.obs;
    recodingNow = true.obs;
    isAudioNotPickedError.value = false;
  }

  Future<void> getNotificationList() async {
    isNotificationLoading(true);
    Map<String, dynamic> data = {};
    data[ApiParams.fromDate] = fromDate.text;
    data[ApiParams.toDate] = toDate.text;

    await get(
            url: ApiEndPoints.getFPONotificationList,
            params: data,
            isCompanyId: false,
            shouldCache: true,
            id: null)
        .then((value) {
      viewNotifications = viewNotificationsFromJson(value.toString());
      if (viewNotifications.status == "success") {
        notificationList.clear();
        notificationList.addAll(viewNotifications.notification as Iterable);
        lastPage.value = value.data['last_page'];
        isNotificationLoading.value = false;
        isError = false;
      } else {
        Fluttertoast.showToast(msg: viewNotifications.status ?? 'Error');
        isNotificationLoading.value = false;
        isError = false;
      }
    }).catchError((error) {
      isError = true;
      debugPrint('Error in getStateAndCommodity is $error');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
      isNotificationLoading.value = false;
    });
  }

  Future<void> getMoreFPONotificationList({required int page}) async {
    isMoreNotificationLoading.value = true;
    await get(
            url: ApiEndPoints.getFPONotificationList,
            params: {
              ApiParams.fromDate: fromDate.text,
              ApiParams.toDate: toDate.text,
              'page': page.toString(),
            },
            isCompanyId: false,
            id: null)
        .then((value) {
      viewNotifications = viewNotificationsFromJson(value.toString());
      if (viewNotifications.status == "success") {
        notificationList.addAll(viewNotifications.notification as Iterable);
        isMoreNotificationLoading.value = false;
        lastPage.value = value.data['last_page'];
        isError = false;
      } else {
        Fluttertoast.showToast(msg: viewNotifications.status ?? 'Error');
        isMoreNotificationLoading.value = false;
        isError = false;
      }
    }).catchError((error) {
      isError = true;
      debugPrint('Error in FPONotification is $error');
      if (error == 'No Internet.') {
        Fluttertoast.showToast(msg: error.toString());
      }
      isMoreNotificationLoading.value = false;
    });
  }

  Future getMyNotificationList() async {
    isNotificationLoading.value = true;
    listOfNotification.clear();
    try {
      await get(
        url: ApiEndPoints.getMyNotificationList,
        params: {
          ApiParams.fromDate: fromDate.text,
          ApiParams.toDate: toDate.text,
          "categoryId": selectedCategory.value,
          "isRead": selectedReadStatus.value,
        },
        shouldCache: true,
        isCompanyId: false,
      ).then((value) {
        if (value.data["status"] == "success") {
          logger.d(value.data);
          listOfNotification.addAll(value.data['notification'] as Iterable);
          listOfNotificationCategories
              .assign(value.data['notificationCategories'] as Iterable);
          lastPage.value = value.data['last_page'];
          isNotificationLoading.value = false;
          isError = false;
        } else {
          Fluttertoast.showToast(msg: value.data['status'] ?? 'Error');
          isNotificationLoading.value = false;
          isError = false;
        }
      });
      return listOfNotification;
    } catch (e) {
      isError = true;
      debugPrint('Error in getMyNotification is $e');
      Fluttertoast.showToast(msg: e.toString());
    } finally {
      isNotificationLoading.value = false;
    }
  }

  var isMoreNotificationLoading = false.obs;
  var lastPage = false.obs;
  Future getMoreNotification({required int page}) async {
    isMoreNotificationLoading.value = true;
    try {
      await get(
        url: ApiEndPoints.getMyNotificationList,
        params: {
          ApiParams.fromDate: fromDate.text,
          ApiParams.toDate: toDate.text,
          'page': page.toString(),
        },
        isCompanyId: false,
      ).then((value) {
        if (value.data["status"] == "success") {
          logger.d(value.data);
          listOfNotification.addAll(value.data['notification'] as Iterable);
          isMoreNotificationLoading.value = false;
          lastPage.value = value.data['last_page'];
          isError = false;
        } else {
          Fluttertoast.showToast(msg: value.data['status'] ?? 'Error');
          isMoreNotificationLoading.value = false;
          isError = false;
        }
      });
      return listOfNotification;
    } catch (e) {
      isError = true;
      debugPrint('Error in getMoreNotification is $e');
      Fluttertoast.showToast(msg: e.toString());
    } finally {
      isMoreNotificationLoading.value = false;
    }
  }

  Future<NotificationDetailModel> getFPONotificationDetail(
      dynamic notificationId) async {
    bool hasInternet = await Utils.hasInternetConnection();
    if (!hasInternet) {
      DialogUtils.getwarningsnack("No Internet.".tr);
    }
    var url = ApiEndPoints.getFPONotificationDetail;
    final response = await get(
      id: notificationId.toString(),
      url: url,
      isCompanyId: true,
      shouldCache: true,
      params: {},
    );
    try {
      if (response.statusCode == 200) {
        logger.d(response.data);
        final jsonResponse = response.data;
        if (jsonResponse['status'] == "success") {
          return NotificationDetailModel.fromJson(jsonResponse);
        } else {
          throw Exception(jsonResponse['status']);
        }
      } else {
        throw Exception("Something went wrong!!!".tr);
      }
    } catch (e) {
      rethrow;
    }
  }

  var cropList = [].obs;
  var cropListLoading = false.obs;
  var cropListError = false.obs;
  Future<void> getMapCompanyCropList() async {
    try {
      cropListLoading.value = true;
      cropList.clear();
      await get(
        url: ApiEndPoints.getMapCompanyCropList,
        params: {},
        isCompanyId: true,
      ).then((value) {
        if (value.data["status"] == "success") {
          cropList.addAll(value.data['crops'] as Iterable);
          logger.d(value.data);
        } else {
          Fluttertoast.showToast(msg: value.data['status'] ?? 'Error');
        }
      });
    } catch (e) {
      cropListError.value = true;
      debugPrint('Error in getMapCompanyCropList is $e');
      Fluttertoast.showToast(msg: e.toString());
    }
  }

  Future sendNotification(
      {required subject, required bodymsg, img, imgext, cropId}) async {
    final response = await NetworkClient().post(
      url: "/sendFPONotification",
      params: {
        "cropId": cropId,
        "subject": subject,
        "bodyText": bodymsg,
        "notificationFileName": img,
        "notificationFileExtension": imgext,
        "createIP": Get.find<DashboardController>().deviceimei,
        "createBy": Get.find<DashboardController>().userId,
      },
      isCompanyId: true,
    );
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = response.data;
      if (jsonResponse['status'] == 'success') {
        DialogUtils.getsuccesssnack(jsonResponse['msg']);
        return jsonResponse['status'];
      } else {
        DialogUtils.getwarningsnack(jsonResponse['msg']);
        return jsonResponse['msg'];
      }
    } else {
      DialogUtils.getwarningsnack(
          '${'Something went wrong'.tr} \nStatus Code ${response.statusCode}');
    }
  }

  // ignore: strict_top_level_inference
  Future<String> imageToBase64(var imagepath) async {
    try {
      File imagefile = File(imagepath ?? ""); //convert Path to File
      Uint8List imagebytes = await imagefile.readAsBytes();
//convert to bytes
      String base64string = base64.encode(imagebytes);
      return base64string;
    } on Exception catch (e) {
      logger.d(e.toString());
      return e.toString();
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      await get(
        url: ApiEndPoints.deleteMyNotification,
        id: notificationId,
        params: {},
        isCompanyId: false,
      ).then((value) {
        logger.d(value.data);
        if (value.statusCode == 200) {
          final jsonResponse = value.data;
          if (jsonResponse['status'] == 'success') {
            Get.back();
            DialogUtils.getsuccesssnack(jsonResponse['msg']);
          } else {
            DialogUtils.getwarningsnack(jsonResponse['msg']);
          }
        } else {
          DialogUtils.getwarningsnack(
              '${'Something went wrong'.tr} \nStatus Code ${value.statusCode}');
        }
      });
    } catch (e) {
      logger.e('Error deleting notification: $e');
      DialogUtils.getwarningsnack('Error deleting notification: $e');
    }
  }

  Future<void> postAudioFiletoS3(
      dynamic notificationId, String notificationDetailId) async {
    try {
      if (audioFile == null) {
        isAudioNotPickedError.value = true;
        return;
      }
      if (selectedRecordingLanguage.isEmpty) {
        DialogUtils.getwarningsnack("Please select recording language".tr);
        return;
      }
      isPushingOnS3Bucket(true);
      bool hasInternet = await Utils.hasInternetConnection();
      if (!hasInternet) {
        isPushingOnS3Bucket.value = false;
        isPushingOnS3Bucket.value = false;
        final box = Hive.box('pendingAudioUploads');
        // 🔥 Prevent duplicate save
        bool alreadySaved = box.values.any((item) {
          return item['filePath'] == audioFile!.path;
        });

        if (alreadySaved) {
          Fluttertoast.showToast(msg: 'Already saved offline.'.tr);
          return;
        }
        await saveOfflineUpload(
          notificationId.toString(),
          notificationDetailId.toString(),
          audioFile!.path,
          selectedRecordingLanguage.value,
        );
        getPendingUploadList();

        Fluttertoast.showToast(msg: 'No Internet. Saved offline.'.tr);
        return;
      } else {
        await postS3(
                url:
                    "Uploads/Attachments/fpo.notification/$notificationId/replies/$audioFileName.wav",
                file: audioFile!,
                isAudio: true)
            .then((value) {
          if (value.statusCode == 200) {
            isPushingOnS3Bucket.value = false;
            isS3DataSuccessfullyLoaded = true;
            addNotificationReply(
                notificationId: notificationId.toString(),
                notificationDetailId: notificationDetailId..toString(),
                audioFilePath:
                    "Uploads/Attachments/fpo.notification/$notificationId/replies/$audioFileName.wav",
                audioLanguage: selectedRecordingLanguage.value);
          } else {
            isPushingOnS3Bucket.value = true;
            debugPrint('s3 bucket audio file error');
            isS3DataSuccessfullyLoaded = false;
          }
        }).catchError((err) {
          isPushingOnS3Bucket.value = true;
          isS3DataSuccessfullyLoaded = false;
          Fluttertoast.showToast(msg: 'S3 Bucket Error');
          debugPrint('Server Error on loading s3 bucket audio file is $err');
          saveOfflineUpload(
            notificationId.toString(),
            notificationDetailId.toString(),
            audioFile!.path,
            selectedRecordingLanguage.value,
          );
          getPendingUploadList();
        });
      }
    } catch (e) {
      logger.d(e);
    }
  }

  Future<void> addNotificationReply(
      {required String notificationId,
      required String notificationDetailId,
      required String audioFilePath,
      required String audioLanguage}) async {
    try {
      await post(
        url: ApiEndPoints.addNotificationReply,
        // id: notificationId,
        params: {
          "notificationId": notificationId,
          "notificationDetailId": notificationDetailId,
          "audioFile": audioFilePath,
          "audioLanguage": audioLanguage,
          "farmerId": Get.find<DashboardController>().farmerId.toString(),
        },
        isCompanyId: false,
      ).then((value) {
        logger.d(value.data);
        if (value.statusCode == 200) {
          final jsonResponse = value.data;
          if (jsonResponse['status'] == 'success') {
            Get.back();
            DialogUtils.getsuccesssnack(jsonResponse['msg']);
          } else {
            DialogUtils.getwarningsnack(jsonResponse['msg']);
          }
        } else {
          DialogUtils.getwarningsnack(
              '${'Something went wrong'.tr} \nStatus Code ${value.statusCode}');
        }
      });
    } catch (e) {
      logger.e('Error in adding reply in notification: $e');
      DialogUtils.getwarningsnack('Something Went Wrong!!!'.tr);
    }
  }

  late AudioRecorder audioRecord;
  late AudioPlayer audioPlayer;
  String audioFileName = '';
  File? audioFile;
  var isAudioNotPickedError = false.obs;
  var isPushingOnS3Bucket = false.obs;
  bool isS3DataSuccessfullyLoaded = false;

  var isRecording = false.obs;
  String audioPath = "";
  var playing = false.obs;
  var recodingNow = true.obs;
  var selectedRecordingLanguage = "".obs;

  //Start Recording
  Future<void> startRecording() async {
    try {
      if (await audioRecord.hasPermission()) {
        final Directory appDirectory = await getApplicationDocumentsDirectory();
        final String filePath = pathh.join(appDirectory.path,
            DateTime.now().microsecondsSinceEpoch.toString());
        await audioRecord.start(const RecordConfig(encoder: AudioEncoder.wav),
            path: filePath);
        isRecording.value = true;
      }
    } catch (e) {
      debugPrint("Error in START RECODING  is $e");
    }
  }

  //Stop/Save Recording
  Future<void> stopRecording() async {
    try {
      String? path = await audioRecord.stop();
      debugPrint('path is $path');
      recodingNow.value = false;
      isRecording.value = false;
      audioPath = path!;
      audioFile = File(audioPath);
      audioFileName =
          '${DateTime.now().microsecondsSinceEpoch}${pathh.extension(audioFile!.path)}';
      isAudioNotPickedError.value = false;
    } catch (e) {
      debugPrint("Error in STOP RECODING $e");
      isAudioNotPickedError.value = true;
    }
  }

  //Play Recording
  Future<void> playRecording() async {
    try {
      playing.value = true;
      Source urlSource = UrlSource(audioPath);
      debugPrint('audioPathplaying is $audioPath');
      await audioPlayer.play(urlSource);
      // Add an event listener to be notified when the audio playback completes
      audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
        if (state == PlayerState.completed) {
          playing.value = false;
        }
      });
    } catch (e) {
      debugPrint("AUDIO PLAYING error $e");
    }
  }

  //Pause Recording
  Future<void> pauseRecording() async {
    try {
      playing.value = false;

      await audioPlayer.pause();

      //print('Hive Playing Recording ${voiceRecordingsBox.values.cast<String>().toList().toString()}');
    } catch (e) {
      debugPrint("Error in AUDIO PAUSED $e");
    }
  }

  //Delete Recording
  Future<void> deleteRecording() async {
    if (audioPath.isNotEmpty) {
      try {
        recodingNow.value = true;
        File file = File(audioPath);
        if (file.existsSync()) {
          file.deleteSync();
          // var snackBar = SnackBar(
          //   content: Text('recordingDeleted'.tr),
          // );
          isAudioNotPickedError.value = true;
        }
      } catch (e) {
        debugPrint(
            "FILE NOT DELETED++++++++++++++++$e+++++++++++++++++++++++++++++++++");
        isAudioNotPickedError.value = false;
      }
      audioPath = "";
      audioFile = null;
      audioFileName = '';
    }
  }

  Future<void> uploadPendingFiles() async {
    Box box = Hive.box('pendingAudioUploads');
    bool hasInternet = await Utils.hasInternetConnection();

    if (!hasInternet) {
      DialogUtils.getwarningsnack(
          "No Internet. Cannot upload pending files.".tr);
      return;
    }

    if (box.isEmpty) {
      DialogUtils.getwarningsnack("No pending recordings".tr);
      return;
    }

    DialogUtils.getsuccesssnack("Uploading pending files...".tr);

    for (int i = 0; i < box.length; i++) {
      final item = box.getAt(i);
      if (item == null) continue;

      File file = File(item['localAudioPath']);

      if (!file.existsSync()) {
        DialogUtils.getwarningsnack("Audio file missing. Skipping upload.".tr);
        continue;
      }

      try {
        final retryFileName =
            "retry_${DateTime.now().millisecondsSinceEpoch}.wav";

        final response = await postS3(
          url:
              "Uploads/Attachments/fpo.notification/${item['notificationId']}/replies/$retryFileName",
          file: file,
          isAudio: true,
        );

        if (response.statusCode == 200) {
          await addNotificationReply(
            notificationId: item['notificationId'],
            notificationDetailId: item['notificationDetailId'],
            audioFilePath:
                "Uploads/Attachments/fpo.notification/${item['notificationId']}/replies/$retryFileName",
            audioLanguage: item['audioLanguage'],
          );

          DialogUtils.getsuccesssnack(
              "${'Uploaded pending audio for notification'.tr} ${item['notificationId']}");

          box.deleteAt(i); // remove uploaded item
          i--; // adjust index after deletion
        } else {
          DialogUtils.getwarningsnack(
              "${'Failed to upload pending file. Status:'.tr} ${response.statusCode}");
        }
      } catch (e) {
        DialogUtils.getwarningsnack("Upload failed. Error: $e");
      }
    }

    DialogUtils.getsuccesssnack("All pending uploads processed.".tr);
  }

  RxList<Map> pendingUploads = <Map>[].obs;

  RxInt pendingUploadCount = 0.obs;
  void getPendingUploadList() {
    Box box = Hive.box('pendingAudioUploads');
    pendingUploadCount.value = box.length;
    pendingUploads.value = List.generate(box.length, (index) {
      return Map<String, dynamic>.from(box.getAt(index));
    });
  }
}
