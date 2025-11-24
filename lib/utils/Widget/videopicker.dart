import 'dart:io';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/Controller/farmer_controller.dart';
import 'package:meerolink/Farmer/services/farm_services.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/commonVideoPlayer.dart';
import 'package:meerolink/utils/Widget/youtubePlayer.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../colors.dart';
import '../constants.dart';

class VideoPickerWidget extends StatefulWidget {
  VideoPickerWidget({
    Key? key,
    required this.title,
    required this.image,
    required this.onImagePicked,
    required this.farmblockId,
    this.maxImageSize = 10 * 1024 * 1024, // Default max size is 20MB
  }) : super(key: key);

  final String title;
  final Function(File?) onImagePicked;
  final int maxImageSize;
  final farmblockId;
  File? image;

  @override
  State<VideoPickerWidget> createState() => _VideoPickerWidgetState();
}

class _VideoPickerWidgetState extends State<VideoPickerWidget> {
  final FarmerController _controller = Get.find<FarmerController>();
  @override
  void initState() {
    _controller.farmblockId = widget.farmblockId;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(fontWeight: formlabelfontweight),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ElevatedButton(
                onPressed: () {
                  showSheet();
                },
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: MLColors.blue,
                  elevation: 3,
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'uploadVideo'.tr,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickVideo() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowCompression: false,
      allowedExtensions: ['mp4'],
      type: FileType.custom,
    );

    if (result != null) {
      _controller.fileData = result.files.first;

      if (_controller.fileData.extension == 'mp4') {
        if (_controller.fileData.size <= widget.maxImageSize) {
          File file = File(result.files.single.path!);
          _controller.file = file;
          _controller.fileController.text = file.path;
          // FarmServices()
          //     .uploadFarmBlockVideo(widget.farmblockId, file, fileData.name);
        } else {
          Fluttertoast.showToast(msg: "VideoSizeExceedsLimit".tr);
        }
      } else {
        Fluttertoast.showToast(
            msg: "Invalid_video_format_Please_select_an_MP4_file".tr);
      }
    } else {
      Fluttertoast.showToast(msg: "Please_choose_a_video".tr);
    }
  }

  showSheet() {
    showModalBottomSheet(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(15.0),
          ),
        ),
        isScrollControlled: true,
        context: context,
        builder: (context) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Wrap(
                children: [
                  StatefulBuilder(builder: (context, setState) {
                    return SingleChildScrollView(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        width: Get.width,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Row(
                                children: [
                                  Label(
                                    label: 'selectVideo'.tr,
                                    fontSize: 14,
                                  ),
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  _controller.switchValue
                                                      .value = false;
                                                  _controller.linkController
                                                      .clear();
                                                });
                                              },
                                              child: Label(
                                                  label: 'file'.tr,
                                                  fontSize: 14)),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          CupertinoSwitch(
                                            thumbColor: knewTextColor,
                                            trackColor: const Color.fromRGBO(
                                                214, 227, 255, 1),
                                            activeColor: const Color.fromRGBO(
                                                214, 227, 255, 1),
                                            value:
                                                _controller.switchValue.value,
                                            onChanged: (value) {
                                              setState(() {
                                                _controller.switchValue.value =
                                                    value;
                                              });
                                            },
                                          ),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  _controller
                                                      .switchValue.value = true;
                                                  _controller.file = null;
                                                  _controller.fileController
                                                      .clear();
                                                });
                                              },
                                              child: Label(
                                                  label: 'youtubeLink'.tr,
                                                  fontSize: 14)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            _controller.switchValue.value == false
                                ? GestureDetector(
                                    onTap: () async {
                                      await _pickVideo();
                                      setState(() {});
                                      // file = await ImagePicker()
                                      //     .pickVideo(source: ImageSource.gallery);
                                      // if (file != null) {
                                      //   setState(() {
                                      //     fileController.text = file.path;
                                      //     _file = File(file.path);
                                      //   }
                                      //       //_file = File(file.path)

                                      //       );
                                      // }
                                    },
                                    child: SizedBox(
                                      width: Get.width * 4,
                                      child: TextFormField(
                                        enabled: false,
                                        controller: _controller.fileController,
                                        readOnly: true,
                                        decoration: InputDecoration(
                                          suffixIcon: const Icon(
                                            Icons.arrow_forward,
                                            color: Colors.black,
                                          ),
                                          contentPadding:
                                              const EdgeInsets.all(10),
                                          // floatingLabelBehavior:
                                          //     FloatingLabelBehavior.always,
                                          border: blueOutlineinputborder(),
                                          errorBorder: blueOutlineinputborder(),
                                          enabledBorder:
                                              blueOutlineinputborder(),
                                          focusedBorder:
                                              blueOutlineinputborder(),
                                          disabledBorder:
                                              blueOutlineinputborder(),
                                          focusedErrorBorder:
                                              blueOutlineinputborder(),
                                          label: Label(
                                            label: 'selectVideoFile'.tr,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : Column(
                                    children: [
                                      TextFormField(
                                        controller: _controller.linkController,
                                        onChanged: (value) {
                                          if (value.isEmpty) {
                                            setState(() {});
                                          }
                                        },
                                        decoration: InputDecoration(
                                          isDense: true,
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          border: blueOutlineinputborder(),
                                          errorBorder: blueOutlineinputborder(),
                                          enabledBorder:
                                              blueOutlineinputborder(),
                                          focusedBorder:
                                              blueOutlineinputborder(),
                                          disabledBorder:
                                              blueOutlineinputborder(),
                                          focusedErrorBorder:
                                              blueOutlineinputborder(),
                                          label: Label(
                                              label: 'enterYoutubeLink'.tr),
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      SizedBox(
                                        width: Get.width,
                                        child: MLButton(
                                          onTap: () {
                                            if (_controller
                                                .linkController.text.isEmpty) {
                                              Fluttertoast.showToast(
                                                  msg: 'enterlink'.tr);
                                            } else {
                                              Get.to(YoutubePlayerWidget(
                                                youtubeLink: _controller
                                                    .linkController.text
                                                    .trim(),
                                                isForSubmit: true,
                                                type: 'Farmer',
                                              ));
                                            }
                                          },
                                          text: 'validate'.tr,
                                        ),
                                      )
                                    ],
                                  ),
                            if (_controller.file != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  GestureDetector(
                                      onTap: () {
                                        Get.to(VideoPlayerView(
                                          dataSourceType: DataSourceType.file,
                                          url: _controller.file!.path,
                                        ));
                                      },
                                      child: Label(
                                        label: 'preview'.tr,
                                        fontWeight: FontWeight.w600,
                                        color: MLColors.blue,
                                      )),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  SizedBox(
                                      width: Get.width,
                                      child: Obx(
                                        () {
                                          return _controller
                                                  .isButtonLoading.value
                                              ? const Center(
                                                  child:
                                                      CircularProgressIndicator())
                                              : MLButton(
                                                  onTap: () {
                                                    _controller.isButtonLoading
                                                        .value = true;
                                                    FarmServices()
                                                        .uploadFarmBlockVideo(
                                                            widget.farmblockId,
                                                            _controller.file,
                                                            _controller
                                                                .fileData.name,
                                                            "VideoUpload",
                                                            "");
                                                  },
                                                  text: 'submit'.tr,
                                                );
                                        },
                                      ))
                                ],
                              ),
                          ],
                        ),
                      ),
                    );
                  })
                ],
              ),
            ),
          );
        });
  }
}
