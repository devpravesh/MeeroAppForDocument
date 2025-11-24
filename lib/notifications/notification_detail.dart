import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_super_html_viewer/flutter_super_html_viewer.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/new_advisory/view/view_image_full_screen.dart';
import 'package:meerolink/new_advisory/widget/language_dropdown.dart';
import 'package:meerolink/notifications/saved_audio.dart';
import 'package:meerolink/utils/Notification/notification_services.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/Widget/youtubePlayer.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';

import '../utils/Widget/loading.dart';
import '../utils/noDataFound.dart';
import 'controller/notification_controller.dart';

class NotificationDetailPage extends StatefulWidget {
  const NotificationDetailPage({super.key, required this.notificationId});
  final dynamic notificationId;

  @override
  State<NotificationDetailPage> createState() => _NotificationDetailPageState();
}

class _NotificationDetailPageState extends State<NotificationDetailPage> {
  @override
  void dispose() {
    _notificationController.clearData();
    super.dispose();
  }

  final NotificationController _notificationController =
      Get.find<NotificationController>();

  @override
  Widget build(BuildContext context) {
    _notificationController.showButton(false);
    return Scaffold(
      // backgroundColor: knewBackgroundColor,
      appBar: customAppBar("Notification Detail".tr, action: [
        IconButton(
          icon: const Icon(CupertinoIcons.delete),
          onPressed: () {
            Get.defaultDialog(
                title: "Delete Notification".tr,
                middleText:
                    "Are you sure you want to delete this notification?".tr,
                confirm: MLButton(
                  color: kErrorColor,
                  onTap: () {
                    _notificationController
                        .deleteNotification(widget.notificationId.toString());
                    Get.back();
                  },
                  text: "Delete".tr,
                ),
                cancel: MLButton(
                  onTap: () {
                    Get.back();
                  },
                  text: "Cancel".tr,
                ),
                barrierDismissible: false);
            // _notificationController
            //     .deleteNotification(notificationId.toString());
            // Get.back();
          },
        ),
      ]),
      bottomNavigationBar: Obx(() => _notificationController.showButton.value
          ? Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  // Existing VIEW button
                  Expanded(
                    child: MLButton(
                      onTap: () {
                        NotificationService().handleNotificationNavigation(
                          RemoteMessage(
                            data: {
                              "relatedPage": _notificationController.relatedPage
                                  .toString(),
                              "relatedId":
                                  _notificationController.relatedId.toString(),
                            },
                          ),
                        );
                      },
                      text: "View".tr,
                    ),
                  ),

                  const SizedBox(width: 10),
                ],
              ),
            )
          : const SizedBox.shrink()),

      body: Column(
        children: [
          Obx(() => _notificationController.pendingUploadCount.value > 0
              ? Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Small rounded button
                        GestureDetector(
                            onTap: () {
                              Get.to(() => PendingUploadsScreen());
                            },
                            child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 10),
                                decoration: BoxDecoration(
                                  color:
                                      kPrimaryColor, // Change based on your theme
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: const [
                                    BoxShadow(
                                      blurRadius: 4,
                                      color: Colors.black26,
                                      offset: Offset(0, 2),
                                    )
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.library_music,
                                        color: Colors.white, size: 18),
                                    const SizedBox(width: 6),
                                    Text(
                                      "${'Saved Recordings'.tr} (${_notificationController.pendingUploadCount.value})",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                )))
                      ]),
                )
              : SizedBox()),
          Expanded(
            child: FutureBuilder(
              future: _notificationController
                  .getFPONotificationDetail(widget.notificationId.toString()),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingBox();
                } else if (snapshot.hasError) {
                  return NoDataFound(
                    errormsg: snapshot.error.toString(),
                  );
                } else if (snapshot.hasData) {
                  if (snapshot.data!.notification != null) {
                    var snap = snapshot.data!.notification!;
                    _notificationController.relatedPage = snap.relatedPage;
                    _notificationController.relatedId = snap.relatedId;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _notificationController.showButton.value =
                          (snap.relatedPage != null &&
                                  snap.relatedPage!.isNotEmpty) &&
                              (snap.relatedId != null &&
                                  snap.relatedId.toString().isNotEmpty);
                    });

                    return SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (snap.company != null &&
                                  snap.company!.isNotEmpty)
                                ListTile(
                                  title: Text(
                                    "From:".tr,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Text(snap.company ?? ""),
                                ),
                              Text(snap.subject ?? "",
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold)),
                              SizedBox(height: 10),
                              if (snap.criticalityId != null)
                                Align(
                                  alignment: Alignment.bottomRight,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 4, horizontal: 8),
                                    decoration: BoxDecoration(
                                      color: snap.criticalityId == 3
                                          ? MLColors.redColor
                                              .withValues(alpha: 0.1)
                                          : snap.criticalityId == 2
                                              ? kWarninngColor.withValues(
                                                  alpha: 0.1)
                                              : kPrimaryColor.withValues(
                                                  alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      snap.criticalityTitle ?? "",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: snap.criticalityId == 3
                                            ? MLColors.redColor
                                            : snap.criticalityId == 2
                                                ? kWarninngColor
                                                : kPrimaryColor,
                                      ),
                                    ),
                                  ),
                                ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        snap.categoryTitle ?? "",
                                        style: const TextStyle(
                                            fontSize: 14, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                  Spacer(),
                                  const Icon(CupertinoIcons.calendar,
                                      size: 20, color: Colors.grey),
                                  SizedBox(width: 2),
                                  Text(
                                    snap.notificationDateLang ??
                                        "Date not available".tr,
                                    style: const TextStyle(
                                        fontSize: 14, color: Colors.grey),
                                  ),
                                ],
                              ),
                              HtmlContentViewer(
                                htmlContent: snap.bodyText ?? "",
                                initialContentHeight:
                                    MediaQuery.of(context).size.height,
                                initialContentWidth:
                                    MediaQuery.of(context).size.width,
                              ),
                              if (snap.imagePath != null &&
                                  snap.imagePath!.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 8),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Stack(
                                          alignment: Alignment.bottomCenter,
                                          children: [
                                            InkWell(
                                              onTap: () {
                                                Get.to(
                                                  () =>
                                                      ViewAndScrollImageInFullScreen(
                                                    tag: "Notification",
                                                    url: snap.imagePath!,
                                                    imageList: [
                                                      snap.imagePath!
                                                    ], // ✅ wrap in list
                                                    imageTitles: snap
                                                                .imageTitle !=
                                                            null
                                                        ? [
                                                            snap.imageTitle!
                                                          ] // ✅ wrap title in list
                                                        : null,
                                                  ),
                                                );
                                              },
                                              child: CachedNetworkImage(
                                                imageUrl: snap.imagePath!,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                                placeholder: (context, url) =>
                                                    const Center(
                                                        child:
                                                            CircularProgressIndicator()),
                                                errorWidget:
                                                    (context, url, error) =>
                                                        const Icon(
                                                  Icons.broken_image,
                                                  size: 50,
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                            // ✅ Overlay Title
                                            if (snap.imageTitle != null &&
                                                snap.imageTitle!.isNotEmpty)
                                              Container(
                                                width: double.infinity,
                                                color: Colors.black54,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 6,
                                                        horizontal: 8),
                                                child: Text(
                                                  snap.imageTitle!,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  maxLines: 1,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (snap.imagePaths != null &&
                                  snap.imagePaths!.isNotEmpty)
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: List.generate(
                                        snap.imagePaths!.length, (index) {
                                      final imagePath = snap.imagePaths![index];
                                      final imageTitle = snap.imageTitles !=
                                                  null &&
                                              index < snap.imageTitles!.length
                                          ? snap.imageTitles![index]
                                          : "";

                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8.0),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Stack(
                                            alignment: Alignment.bottomCenter,
                                            children: [
                                              InkWell(
                                                onTap: () {
                                                  Get.to(
                                                    () =>
                                                        ViewAndScrollImageInFullScreen(
                                                      tag: "Notification",
                                                      url: imagePath.toString(),
                                                      imageList: snap.imagePaths
                                                          ?.cast<String>(),
                                                      imageTitles: snap
                                                          .imageTitles
                                                          ?.cast<
                                                              String>(), // ✅ pass titles
                                                    ),
                                                  );
                                                },
                                                child: CachedNetworkImage(
                                                  imageUrl:
                                                      imagePath.toString(),
                                                  height: Get.height * 0.25,
                                                  width: Get.width * 0.4,
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) =>
                                                      const Center(
                                                          child:
                                                              CircularProgressIndicator()),
                                                  errorWidget:
                                                      (context, url, error) =>
                                                          const Icon(
                                                    Icons.broken_image,
                                                    size: 50,
                                                    color: Colors.red,
                                                  ),
                                                ),
                                              ),
                                              // Title Overlay
                                              if (imageTitle.isNotEmpty)
                                                Container(
                                                  width: Get.width * 0.4,
                                                  color: Colors.black54,
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      vertical: 4,
                                                      horizontal: 6),
                                                  child: Text(
                                                    imageTitle,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    maxLines: 1,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                              SizedBox(height: 10),
                              if (snap.videoUrl != null &&
                                  snap.videoUrl!.isNotEmpty)
                                ClipRRect(
                                  clipBehavior: Clip.hardEdge,
                                  borderRadius: BorderRadius.circular(8),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AspectRatio(
                                        aspectRatio: 16 / 9,
                                        child: Stack(
                                          children: [
                                            YouTubeVideoWidget(
                                              videoUrl: snap.videoUrl!,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              SizedBox(height: 20),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Align(
                                    alignment: Alignment.topLeft,
                                    child: Text(
                                      "Feedback".tr,
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  RepliesList(snap: snap),
                                  SizedBox(height: 10),
                                  if (snap.isReply == 1)
                                    LanguageDropdown(
                                      onLanguageChanged: (value) {
                                        _notificationController
                                            .selectedRecordingLanguage(value);
                                      },
                                    ),
                                  if (snap.isReply == 1)
                                    Obx(() => Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            _notificationController
                                                    .recodingNow.value
                                                ? IconButton(
                                                    icon:
                                                        !(_notificationController
                                                                .isRecording
                                                                .value)
                                                            ? Column(
                                                                children: [
                                                                  Container(
                                                                    padding:
                                                                        const EdgeInsets
                                                                            .all(
                                                                            10),
                                                                    decoration: BoxDecoration(
                                                                        shape: BoxShape
                                                                            .circle,
                                                                        color: Colors
                                                                            .grey
                                                                            .shade200),
                                                                    child:
                                                                        const Icon(
                                                                      Icons
                                                                          .mic_none,
                                                                      color: MLColors
                                                                          .newAppBarColor,
                                                                      size: 40,
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                    height: 10,
                                                                  ),
                                                                  Label(
                                                                      label: 'micInstruction'
                                                                          .tr),
                                                                  _notificationController
                                                                          .isAudioNotPickedError
                                                                          .value
                                                                      ? const SizedBox(
                                                                          height:
                                                                              10,
                                                                        )
                                                                      : const SizedBox(),
                                                                  _notificationController
                                                                          .isAudioNotPickedError
                                                                          .value
                                                                      ? Label(
                                                                          label:
                                                                              'pleaseRecord'.tr,
                                                                          color:
                                                                              Colors.red,
                                                                        )
                                                                      : const SizedBox()
                                                                ],
                                                              )
                                                            : Column(
                                                                children: [
                                                                  Container(
                                                                    padding:
                                                                        const EdgeInsets
                                                                            .all(
                                                                            10),
                                                                    decoration: BoxDecoration(
                                                                        shape: BoxShape
                                                                            .circle,
                                                                        color: Colors
                                                                            .grey
                                                                            .shade200),
                                                                    child: const Icon(
                                                                        Icons
                                                                            .fiber_manual_record,
                                                                        color: Colors
                                                                            .red,
                                                                        size:
                                                                            40),
                                                                  ),
                                                                  const SizedBox(
                                                                    height: 10,
                                                                  ),
                                                                  Label(
                                                                      label:
                                                                          'clickStop'
                                                                              .tr)
                                                                ],
                                                              ),
                                                    onPressed: _notificationController
                                                            .isRecording.value
                                                        ? _notificationController
                                                            .stopRecording
                                                        : _notificationController
                                                            .startRecording,
                                                  )
                                                : Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Label(
                                                          label: 'playRecording'
                                                              .tr),
                                                      //Spacer(),
                                                      Row(
                                                        children: [
                                                          IconButton(
                                                            icon: !(_notificationController
                                                                    .playing
                                                                    .value)
                                                                ? const Icon(
                                                                    Icons
                                                                        .play_circle,
                                                                    color: Colors
                                                                        .green,
                                                                    size: 30)
                                                                : const Icon(
                                                                    Icons
                                                                        .pause_circle,
                                                                    color: Colors
                                                                        .green,
                                                                    size: 30),
                                                            onPressed: !(_notificationController
                                                                    .playing
                                                                    .value)
                                                                ? _notificationController
                                                                    .playRecording
                                                                : _notificationController
                                                                    .pauseRecording,
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(
                                                        width: 20,
                                                      ),
                                                      IconButton(
                                                        icon: const Icon(
                                                            Icons.delete,
                                                            color: Colors.black,
                                                            size: 30),
                                                        onPressed: () {
                                                          _notificationController
                                                              .deleteRecording();
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                          ],
                                        )),
                                  SizedBox(height: 10),
                                  if (snap.isReply == 1)
                                    Obx(() {
                                      return _notificationController
                                              .isPushingOnS3Bucket.value
                                          ? Center(
                                              child:
                                                  CustomCircularProgressIndicator(),
                                            )
                                          : MLButton(
                                              onTap: () {
                                                _notificationController
                                                    .postAudioFiletoS3(
                                                        widget.notificationId,
                                                        snap.notificationDetailId
                                                            .toString());
                                              },
                                              text: "SUBMIT".tr,
                                            );
                                    }),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  } else {
                    return Text("Something Went Wrong!!!".tr);
                  }
                } else {
                  return Text("Something Went Wrong!!!".tr);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class RepliesList extends StatefulWidget {
  final dynamic snap;
  const RepliesList({super.key, required this.snap});

  @override
  State<RepliesList> createState() => _RepliesListState();
}

class _RepliesListState extends State<RepliesList> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentlyPlaying; // Track which file is playing

  @override
  void initState() {
    super.initState();

    // 👇 Listen when playback finishes
    _audioPlayer.onPlayerComplete.listen((event) {
      setState(() {
        _currentlyPlaying = null; // reset so icon goes back to Play
      });
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  void _togglePlay(String url) async {
    if (_currentlyPlaying == url) {
      await _audioPlayer.stop();
      setState(() {
        _currentlyPlaying = null;
      });
    } else {
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(url));
      setState(() {
        _currentlyPlaying = url;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var snap = widget.snap;

    return snap.replies != null && snap.replies!.isNotEmpty
        ? ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: snap.replies!.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              var reply = snap.replies![index];
              var audioUrl = reply['audioFile']; // must be a valid URL
              return ListTile(
                  leading: IconButton(
                    icon: Icon(
                      _currentlyPlaying == audioUrl
                          ? Icons.stop
                          : Icons.play_arrow,
                      color: Colors.green,
                    ),
                    onPressed:
                        audioUrl != null ? () => _togglePlay(audioUrl) : null,
                  ),
                  title: Text(reply['createDateLang'] ?? reply['createDate']));
            },
          )
        : const SizedBox();
  }
}
