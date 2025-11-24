// ignore_for_file: public_member_api_docs, sort_constructors_first, must_be_immutable
import 'dart:developer';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';

import '../../../lib copy/Advisory/view/Widgets/conversation.dart';
import '../../../lib copy/Advisory/view/Widgets/image_selection.dart';
import '../../../lib/FPO/widgets/label.dart';
import '../../../lib copy/Utils/Widget/button.dart';
import '../../../lib copy/Utils/Widget/loading.dart';
import '../../../lib copy/Utils/colors.dart';
import '../../../lib copy/Utils/noDataFound.dart';
import '../../../lib/new_advisory/view/view_image_full_screen.dart';
import '../../../lib/utils/constants.dart';
import '../../../lib/utils/network_service/network_client.dart';
import '../controller/advisory_controller.dart';

class AdvisoryDetailsScreen extends StatefulWidget {
  bool updateStatus;
  AdvisoryDetailsScreen(
      {super.key, required this.id, required this.updateStatus});
  var id;

  @override
  State<AdvisoryDetailsScreen> createState() => _AdvisoryDetailsScreenState();
}

class _AdvisoryDetailsScreenState extends State<AdvisoryDetailsScreen> {
  final _controller = Get.find<AllAdvisoryController>();
  bool playing = false;
  bool playingAudio = false;
  late AudioPlayer audioPlayer;
  Future<void> updateStatus() async {
    if (widget.updateStatus) {
      await _controller.updateStatus(advisoryId: widget.id.toString());
    }
  }

  @override
  void initState() {
    if (widget.updateStatus) {
      updateStatus();
    }
    audioPlayer = AudioPlayer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.loadAdvisoryDetailData(widget.id);
    });
    super.initState();
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
  }

  int? _currentlyPlayingIndex;
  Future<void> playRecording1(url, {index}) async {
    try {
      playingAudio = true;
      _currentlyPlayingIndex = index;
      setState(() {});
      Source urlSource = UrlSource(url);
      await audioPlayer.play(urlSource);
      // Add an event listener to be notified when the audio playback completes
      audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
        if (state == PlayerState.completed) {
          playingAudio = false;

          print(
              "AUDIO PLAYING ENDED+++++++++++++++++++++++++++++++++++++++++++++++++");
          _currentlyPlayingIndex = null;
          setState(() {});
        } else if (state == PlayerState.paused) {
          playingAudio = false;

          print(
              "AUDIO PLAYING Paused+++++++++++++++++++++++++++++++++++++++++++++++++");
          _currentlyPlayingIndex = null;
          setState(() {});
        }
      });
    } catch (e) {
      playingAudio = false;
      _currentlyPlayingIndex = null;
      setState(() {});
      print("AUDIO PLAYING++++++++++++++++++++++++$e+++++++++++++++++++++++++");

      Fluttertoast.showToast(msg: 'InvalidAudiofile'.tr);
    }
  }

  Future<void> pauseRecording1() async {
    try {
      playingAudio = false;
      _currentlyPlayingIndex = null;
      print("AUDIO PAUSED+++++++++++++++++++++++++++++++++++++++++++++++++");

      await audioPlayer.pause();

      setState(() {});
      //print('Hive Playing Recording ${voiceRecordingsBox.values.cast<String>().toList().toString()}');
    } catch (e) {
      print("AUDIO PAUSED++++++++++++++++++++++++$e+++++++++++++++++++++++++");
    }
  }

  Future<void> playRecording() async {
    try {
      playing = true;
      setState(() {});
      Source urlSource =
          UrlSource(_controller.advisoryDetailsList[0].audioFileName);
      await audioPlayer.play(urlSource);
      // Add an event listener to be notified when the audio playback completes
      audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
        if (state == PlayerState.completed) {
          playing = false;

          print(
              "AUDIO PLAYING ENDED+++++++++++++++++++++++++++++++++++++++++++++++++");
          setState(() {});
        } else if (state == PlayerState.paused) {
          playing = false;

          print(
              "AUDIO PLAYING Paused+++++++++++++++++++++++++++++++++++++++++++++++++");
          setState(() {});
        }
      });
    } catch (e) {
      playing = false;
      setState(() {});
      print("AUDIO PLAYING++++++++++++++++++++++++$e+++++++++++++++++++++++++");

      Fluttertoast.showToast(msg: 'InvalidAudiofile'.tr);
    }
  }

  Future<void> pauseRecording() async {
    try {
      playing = false;

      print("AUDIO PAUSED+++++++++++++++++++++++++++++++++++++++++++++++++");

      await audioPlayer.pause();

      setState(() {});
      //print('Hive Playing Recording ${voiceRecordingsBox.values.cast<String>().toList().toString()}');
    } catch (e) {
      print("AUDIO PAUSED++++++++++++++++++++++++$e+++++++++++++++++++++++++");
    }
  }

  Debouncer debouncer = Debouncer(milliseconds: 500);
  List<XFile> images = [];

  final bool _isDetailsVisible = false;
  @override
  Widget build(BuildContext context) {
    // print(_controller.responseList[0]!.responsePhotos
    //     .map((photo) => photo.photoFileName!.toString())
    //     .toList());
    return Scaffold(
        appBar: customAppBar('advisoryDetails'.tr),
        body: Obx(
          () => _controller.isAdvisoryDetailsLoading.value
              ? const Center(
                  child: LoadingBox(),
                )
              : _controller.isAdvisoryDetailsLoadingError.value
                  ? const NoDataFound()
                  : Container(
                      padding: const EdgeInsets.all(10),
                      height: Get.height,
                      width: Get.width,
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            // const SizedBox(
                            //   height: 20,
                            // ),
                            ListTile(
                              title: Text(
                                _controller.advisoryDetailsList[0].farmerName,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                              subtitle: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _controller
                                        .advisoryDetailsList[0].farmBlockName,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                  const Text(
                                    " / ",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                  Text(
                                    "${_controller.advisoryDetailsList[0].cropName ?? ""} - ${_controller.advisoryDetailsList[0].cropVarietyName ?? ""} ",
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                              // Text(
                              //   _controller
                              //       .advisoryDetailsList[0].farmBlockName,
                              //   textAlign: TextAlign.center,
                              //   style: const TextStyle(
                              //       fontWeight: FontWeight.w600),
                              // ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            customeTextRow(
                                title: 'ticketNo'.tr,
                                text: _controller
                                    .advisoryDetailsList[0].ticketNo),
                            const SizedBox(
                              height: 10,
                            ),
                            // customeTextRow(
                            //     title: 'Farmer Name'.tr,
                            //     text: _controller
                            //         .advisoryDetailsList[0].farmerName),
                            // const SizedBox(
                            //   height: 10,
                            // ),
                            // customeTextRow(
                            //     title: 'Farmblock'.tr,
                            //     text: _controller
                            //         .advisoryDetailsList[0].farmBlockName),
                            // const SizedBox(
                            //   height: 10,
                            // ),
                            // customeTextRow(
                            //     title: 'Crop And Variety'.tr,
                            //     text:
                            //         "${_controller.advisoryDetailsList[0].cropName ?? ""} - ${_controller.advisoryDetailsList[0].cropVarietyName ?? ""} "),
                            // const SizedBox(
                            //   height: 10,
                            // ),
                            customeTextRow(
                                title: 'advisoryDate'.tr,
                                text: _controller
                                    .advisoryDetailsList[0].advisoryDateLang),
                            const SizedBox(
                              height: 10,
                            ),
                            // if (_isDetailsVisible) ...[
                            customeTextRow(
                                title: 'cropStage'.tr,
                                text: _controller
                                    .advisoryDetailsList[0].cropStage),
                            // const SizedBox(
                            //   height: 10,
                            // ),
                            customeTextRow(
                                title: 'plantationDate'.tr,
                                text: _controller
                                    .advisoryDetailsList[0].dateOfPlantation),
                            // const SizedBox(
                            //   height: 10,
                            // ),
                            customeTextRow(
                                title: 'plantationDistances'.tr,
                                text: _controller
                                    .advisoryDetailsList[0].plantingDistance),
                            // const SizedBox(
                            //   height: 10,
                            // ),
                            customeTextRow(
                                title: 'noOFPlantsAcre'.tr,
                                text: _controller
                                    .advisoryDetailsList[0].noOfPlantsPerAcre),
                            customeTextRow(
                                title: 'canopyLevel'.tr,
                                text: _controller
                                    .advisoryDetailsList[0].canopyLevel),
                            customeTextRow(
                                title: 'averagePlantHeight'.tr,
                                text: _controller
                                    .advisoryDetailsList[0].averagePlantHeight),
                            customeTextRow(
                                title: 'averagePlantDiameter'.tr,
                                text: _controller.advisoryDetailsList[0]
                                    .averagePlantDiameter),
                            // const SizedBox(
                            //   height: 10,
                            // ),
                            customeTextRow(
                                title: 'colorOfLeaves'.tr,
                                text: _controller
                                    .advisoryDetailsList[0].leafColor),
                            // const SizedBox(
                            //   height: 10,
                            // ),
                            customeTextRow(
                                title: 'noOfFruitesFromPlant'.tr,
                                text: _controller
                                    .advisoryDetailsList[0].noOfFruitsPerPlant),
                            // const SizedBox(
                            //   height: 10,
                            // ),
                            customeTextRow(
                                title: 'stressCondition'.tr,
                                text: _controller
                                    .advisoryDetailsList[0].stressCondition),
                            // const SizedBox(
                            //   height: 10,
                            // ),
                            customeTextRow(
                                title: 'stressLevel'.tr,
                                text: _controller
                                    .advisoryDetailsList[0].stressLevel),
                            // const SizedBox(
                            //   height: 10,
                            // ),
                            customeTextRow(
                                title: 'fruitQuality'.tr,
                                text: _controller.advisoryDetailsList[0]
                                            .fruitQuality ==
                                        '0'
                                    ? 'na'.tr
                                    : _controller
                                        .advisoryDetailsList[0].fruitQuality),
                            // const SizedBox(height: 10),
                            customeTextRow(
                                title: 'overAllPlantHealth'.tr,
                                text: _controller
                                    .advisoryDetailsList[0].overallPlantHealth),
                            // customeTextRow(
                            //     title: 'Status'.tr,
                            //     text:
                            //         _controller.advisoryDetailsList[0].status),
                            const SizedBox(height: 10),
                            if (_controller.diseasList.isEmpty)
                              customeTextRow(
                                  title: 'diseaseList'.tr,
                                  text: 'noDisease'.tr),

                            if (_controller.diseasList.isNotEmpty) ...[
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Label(
                                  label: 'diseaseList'.tr,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _controller.diseasList.isEmpty
                                  ? Label(
                                      label: 'noDisease'.tr,
                                    )
                                  : SizedBox(
                                      width: double.infinity,
                                      child: DataTable(
                                        headingRowHeight: 40,
                                        dataRowMaxHeight: 30,
                                        dataRowMinHeight: 30,
                                        columnSpacing: 20, // Adjust spacing
                                        headingRowColor:
                                            WidgetStateColor.resolveWith(
                                                (states) =>
                                                    Colors.grey.shade300),
                                        border: TableBorder.all(
                                            color: Colors
                                                .black26), // Optional: Adds border to table
                                        columns: [
                                          DataColumn(
                                            label: Text(
                                              'diseaseName'.tr,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Text(
                                              'level'.tr,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                        rows: _controller.diseasList.isNotEmpty
                                            ? _controller.diseasList
                                                .map((disease) {
                                                return DataRow(cells: [
                                                  DataCell(Text(
                                                      disease.diseaseName ??
                                                          '')),
                                                  DataCell(Text(
                                                      disease.diseaseLevel ??
                                                          '')),
                                                ]);
                                              }).toList()
                                            : [
                                                DataRow(cells: [
                                                  DataCell(
                                                      Text('noDisease'.tr)),
                                                  const DataCell(Text('')),
                                                ])
                                              ],
                                      ),
                                    ),
                            ],

                            // const SizedBox(
                            //   height: 20,
                            // ),

                            if (_controller.pestList.isEmpty)
                              customeTextRow(
                                  title: 'pestList'.tr, text: 'noPest'.tr),
                            // Pest List
                            if (_controller.pestList.isNotEmpty) ...[
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Label(
                                  label: 'pestList'.tr,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              _controller.pestList.isEmpty
                                  ? Label(
                                      label: 'noPest'.tr,
                                    )
                                  : SizedBox(
                                      width: double.infinity,
                                      child: DataTable(
                                        headingRowHeight: 40,
                                        dataRowMaxHeight: 30,
                                        dataRowMinHeight: 30,

                                        columnSpacing: 20, // Adjust spacing
                                        headingRowColor:
                                            WidgetStateColor.resolveWith(
                                                (states) =>
                                                    Colors.grey.shade300),
                                        border: TableBorder.all(
                                            color: Colors
                                                .black26), // Optional: Adds border to table
                                        columns: [
                                          DataColumn(
                                            label: Text(
                                              'pestName'.tr,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Text(
                                              'level'.tr,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                        rows: _controller.pestList.isNotEmpty
                                            ? _controller.pestList.map((pest) {
                                                return DataRow(cells: [
                                                  DataCell(Text(
                                                      pest.pestName ?? '')),
                                                  DataCell(Text(
                                                      pest.pestLevel ?? '')),
                                                ]);
                                              }).toList()
                                            : [
                                                DataRow(cells: [
                                                  DataCell(Text('noPest'.tr)),
                                                  const DataCell(Text('')),
                                                ])
                                              ],
                                      ),
                                    ),
                            ],

                            // ],
                            // Row(
                            //   mainAxisAlignment: MainAxisAlignment.end,
                            //   children: [
                            //     TextButton(
                            //       onPressed: () {
                            //         setState(() {
                            //           _isDetailsVisible = !_isDetailsVisible;
                            //         });
                            //       },
                            //       child: Text(_isDetailsVisible
                            //           ? 'viewLess'.tr
                            //           : 'viewMore'.tr),
                            //     ),
                            //   ],
                            // ),
                            if (_controller
                                    .advisoryDetailsList[0].clusterName !=
                                null)
                              const SizedBox(
                                height: 10,
                              ),
                            customeTextRow(
                                title: 'clusterName'.tr,
                                text: _controller
                                    .advisoryDetailsList[0].clusterName),

                            _controller.advisoryDetailsList[0].remarks == null
                                ? Row(
                                    children: [
                                      Label(label: 'playRecording'.tr),
                                      Label(label: ' : '),
                                      IconButton(
                                        icon: playing == false
                                            ? const Icon(Icons.play_circle,
                                                color: Colors.green, size: 30)
                                            : const Icon(Icons.pause_circle,
                                                color: Colors.green, size: 30),
                                        onPressed: playing == false
                                            ? playRecording
                                            : pauseRecording,
                                      ),
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(
                                        height: 20,
                                      ),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: RichText(
                                            text: TextSpan(children: [
                                          TextSpan(
                                              text: '${'remarks'.tr} : ',
                                              style: const TextStyle(
                                                  color: Colors.black,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16)),
                                          TextSpan(
                                              text:
                                                  '${_controller.advisoryDetailsList[0].remarks}',
                                              style: const TextStyle(
                                                  color: Colors.black))
                                        ])),
                                      ),
                                      // customeTextRow(
                                      //     title: 'remarks'.tr,
                                      //     text: _controller
                                      //         .advisoryDetailsList[0].remarks)
                                    ],
                                  ),
                            const SizedBox(
                              height: 10,
                            ),
                            GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3, // Adjust number of columns
                                crossAxisSpacing: 5,
                                mainAxisSpacing: 5,
                              ),
                              itemCount: _controller.imagesList.length,
                              itemBuilder: (BuildContext context, int index) {
                                return Stack(
                                  children: [
                                    Container(
                                      height: Get.height * 0.15,
                                      width: Get.width * 0.5,
                                      padding: const EdgeInsets.all(20),
                                      child: GestureDetector(
                                        onTap: () => Get.to(
                                          ViewImageFullScreen(
                                            tag: 'advisoryDetailsImage',
                                            url: _controller.imagesList[index]
                                                .photoFileName,
                                            imageList: _controller.imagesList,
                                          ),
                                        ),
                                        child: Image.network(
                                          _controller
                                              .imagesList[index].photoFileName,
                                          fit: BoxFit.cover, // Adjust as needed
                                          loadingBuilder: (BuildContext context,
                                              Widget child,
                                              ImageChunkEvent?
                                                  loadingProgress) {
                                            if (loadingProgress == null) {
                                              return child; // Image loaded successfully
                                            }
                                            return Center(
                                              child: CircularProgressIndicator(
                                                value: loadingProgress
                                                            .expectedTotalBytes !=
                                                        null
                                                    ? loadingProgress
                                                            .cumulativeBytesLoaded /
                                                        loadingProgress
                                                            .expectedTotalBytes!
                                                    : null,
                                              ),
                                            );
                                          },
                                          errorBuilder: (BuildContext context,
                                              Object error,
                                              StackTrace? stackTrace) {
                                            return const Center(
                                              child: Icon(
                                                Icons.error,
                                                color: Colors.red,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    // if (widget.updateStatus)
                                    Positioned(
                                      bottom: 8,
                                      right: 8,
                                      child: IconButton(
                                        color: Colors.grey,
                                        icon: const Icon(
                                          Icons.download, // Download icon
                                          color: knewTextColor,
                                          size: 24,
                                        ),
                                        onPressed: () async {
                                          // Handle image download here
                                          // You can use a package like `flutter_downloader` or `dio` for downloading the image
                                          final imageUrl = _controller
                                              .imagesList[index].photoFileName;
                                          // Example download function
                                          await NetworkClient()
                                              .downloadImage(imageUrl);
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            if (_controller.responseList.isNotEmpty)
                              Column(children: [
                                ListView.builder(
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  itemCount: _controller.responseList.length,
                                  itemBuilder: (context, index) {
                                    var response =
                                        _controller.responseList[index];
                                    List<String>? urls = response!
                                        .responsePhotos
                                        .map<String>((photo) =>
                                            photo.photoFileName as String)
                                        .toList();
                                    if (response.audioFileName != null &&
                                        response.audioFileName!.isNotEmpty) {
                                      return AudioMessageBubble(
                                        senderType: response.responseType,
                                        playingAudio:
                                            _currentlyPlayingIndex == index,
                                        playRecording: () => playRecording1(
                                            _controller.responseList[index]
                                                .audioFileName,
                                            index: index),
                                        pauseRecording: pauseRecording1,
                                        imageUrls: urls,
                                        date: response.responseDateLang,
                                        imageDownloadable:
                                            widget.updateStatus &&
                                                response.responseType !=
                                                    "Response By Agronomist",
                                      );
                                    } else {
                                      return MessageBubble(
                                        senderType: response!.responseType,
                                        message: response.response ?? '',
                                        imageUrls: urls,
                                        date: response.responseDateLang,
                                        imageDownloadable:
                                            widget.updateStatus &&
                                                response.responseType !=
                                                    "Response By Agronomist",
                                      );
                                    }
                                  },
                                ),
                              ]),
                            const SizedBox(
                              height: 20,
                            ),
                            if (widget.updateStatus)
                              Form(
                                key: _controller.key,
                                child: TextFormField(
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'PleaseEnterText'.tr;
                                    } else if (value.length > 5000) {
                                      return 'above5KAlert'.tr;
                                    }
                                    return null;
                                  },
                                  maxLines: 3,
                                  maxLength: 5000,
                                  controller: _controller.remarkController,
                                  decoration: InputDecoration(
                                    hintText: 'typingHint'.tr,
                                    hintStyle: const TextStyle(fontSize: 14),
                                    labelText:
                                        // Get.find<DashboardController>().role ==
                                        //         '7'
                                        //     ? 'EnterText'.tr
                                        //     :
                                        'EnterResponse'.tr,
                                    floatingLabelBehavior:
                                        FloatingLabelBehavior.always,
                                    border: blueOutlineinputborder(),
                                    errorBorder: blueOutlineinputborder(),
                                    enabledBorder: blueOutlineinputborder(),
                                    focusedBorder: blueOutlineinputborder(),
                                    disabledBorder: blueOutlineinputborder(),
                                    focusedErrorBorder:
                                        blueOutlineinputborder(),
                                    counterText: '',
                                  ),
                                ),
                              ),
                            const SizedBox(
                              height: 10,
                            ),
                            if (widget.updateStatus)
                              ImageUploadWidget(
                                onFileSelected: (value) {
                                  log(value.toString());
                                  images = value;

                                  log(images.toString(),
                                      name: "ImageLocalVariable");
                                },
                              ),
                            const SizedBox(
                              height: 30,
                            ),
                            if (widget.updateStatus)
                              SizedBox(
                                width: Get.width,
                                child: _controller.storingResponse.value
                                    ? const Center(
                                        child: CircularProgressIndicator())
                                    : MLButton(
                                        onTap: () async {
                                          debouncer.run(() async {
                                            String createDate = _controller
                                                .advisoryDetailsList[0]
                                                .createDate;
                                            List<String> dateParts =
                                                createDate.split('-');
                                            String year = dateParts[0];
                                            String month =
                                                int.parse(dateParts[1])
                                                    .toString();

                                            if (_controller.key.currentState!
                                                .validate()) {
                                              try {
                                                _controller
                                                    .storingResponse(true);
                                                await _controller.upLoadFile(
                                                  images,
                                                  id: widget.id.toString(),
                                                  s3BucketYear: year,
                                                  s3BucketMonth: month,
                                                  s3BucketId: _controller
                                                      .advisoryDetailsList[0]
                                                      .id,
                                                );
                                              } finally {
                                                _controller
                                                    .storingResponse(false);
                                              }
                                            }
                                          });
                                        },
                                        text: 'Submit'.tr,
                                      ),
                              ),
                          ],
                        ),
                      ),
                    ),
        ));
  }
}

class ViewImageInFullScreen extends StatelessWidget {
  String url;
  String tag;
  ViewImageInFullScreen({
    super.key,
    required this.url,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(''),
      body: Container(
        height: Get.height,
        width: Get.width,
        color: Colors.black,
        child: Center(
            child: GestureDetector(
          onTap: () => Get.back(),
          child: Image.network(
            url,
            width: Get.width,
            fit: BoxFit.fitWidth,
            errorBuilder:
                (BuildContext context, Object error, StackTrace? stackTrace) {
              return const Center(
                child: Icon(
                  Icons.error,
                  color: Colors.red,
                ),
              );
            },
          ),
        )),
      ),
    );
  }
}
