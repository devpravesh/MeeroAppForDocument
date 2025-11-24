import 'package:meerolink/FPO/widgets/formtextfield.dart';
import 'package:meerolink/Farmer/Controller/farmer_controller.dart';
import 'package:meerolink/Farmer/services/farmer_services.dart';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as ext;
import 'package:url_launcher/url_launcher.dart';

import '../../utils/Widget/loading.dart';
import '../../utils/noDataFound.dart';

class ViewReports extends StatefulWidget {
  const ViewReports({super.key});

  @override
  State<ViewReports> createState() => _ViewReportsState();
}

class _ViewReportsState extends State<ViewReports> {
  void addFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'jpg', 'png'],
    );

    // Check if result is not null (i.e., the user selected a file)
    if (result != null && result.files.single.path != null) {
      // Get the file name
      choosedfilename.value = ext.basename(result.files.single.path!);

      // Get the file extension
      extension = ext.extension(result.files.single.path!);

      // Convert file to Base64 string
      base64string = await Get.find<FarmerController>()
          .imageToBase64(result.files.single.path!);
    } else {
      // Handle case when the user cancels file selection
      logger.d("No file selected.");
    }

    // setState(() {});
  }

  var choosedfilename = ''.obs;
  var extension;
  var base64string;
  Future savefile() async {
    if (base64string == null || base64string.isEmpty) {
      // log("Slecet");
      DialogUtils.getwarningsnack("${"Please".tr} ${"choosefile".tr}");
      return;
    }
    await FarmerServices()
        .uploadFarmerReports(extension, base64string, _filename.text);
    clearvalue();
    setState(() {});
  }

  clearvalue() {
    _filename.clear();
    choosedfilename("");
    base64string = '';
  }

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _filename = TextEditingController();
  openBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            color: Colors.white,
          ),
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(12))),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      const SizedBox(
                        height: 10,
                      ),
                      Formtextfield(
                        "filename".tr,
                        _filename,
                        isRequired: true,
                      ),
                      const SizedBox(height: 16),
                      //  addFile();
                      Obx(
                        () => choosedfilename.value.isNotEmpty
                            ? Text(choosedfilename.value)
                            : ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(10))),
                                    backgroundColor: MLColors.blue),
                                onPressed: () {
                                  addFile();
                                },
                                child: Text(
                                  choosedfilename.value.isNotEmpty
                                      ? choosedfilename.value
                                      : 'choosefile'.tr,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: <Widget>[
                          ElevatedButton(
                            onPressed: () {
                              clearvalue();
                              Get.back();
                            },
                            style: ElevatedButton.styleFrom(
                                shape: const RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(10))),
                                backgroundColor: MLColors.blue),
                            child: Text(
                              'Back'.tr,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                shape: const RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(10))),
                                backgroundColor: MLColors.blue),
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                // if (_filename.text.isEmpty) {
                                //   // Fluttertoast.showToast(
                                //   //   msg: "Please enter file name".tr,
                                //   // );
                                // } else {
                                await savefile();
                                // }
                              }
                            },
                            child: Text(
                              'Save'.tr,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              // Obx(() => Visibility(
              //     visible: isUploading.value,
              //     child:
              //         const SizedBox(height: 200, child: LoadingBackgroungBox())))
            ],
          ),
        );
      },
    );
  }

  void deleteFile(int index, String docId) {
    Get.dialog(
      AlertDialog(
        title: Text('Confirmation'.tr),
        content: Text('Are you sure you want to Delete?'.tr),
        actions: [
          TextButton(
            onPressed: () async {
              Get.back();
              await FarmerServices().deleteFarmerReports(docId);
              setState(() {});
            },
            child: Text('Yes'.tr),
          ),
          TextButton(
            onPressed: () {
              // Perform action when "No" is pressed
              Get.back();
            },
            child: Text('No'.tr),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar("report".tr),
      body: FutureBuilder(
          future: FarmerServices().getFarmerReportsList(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingBox();
            } else if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.data.length < 1) {
                return NoDataFound(
                  errormsg: "Data Not Found".tr,
                );
              } else if (snapshot.hasData) {
                var reports = snapshot.data;
                return ListView.builder(
                  itemCount: reports.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ListTile(
                        tileColor: Colors.grey.shade100,
                        //knewBackgroundColor,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        title: Text(
                          reports[index]["fileTitle"] ?? "",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(reports[index]["fileName"] ?? ""),
                            Text("Uploaded on @date".trParams({
                              "date": "${reports[index]["uploadedOnLang"]}"
                            })),
                          ],
                        ),
                        onTap: () {
                          openlink(reports[index]["uploadPath"]);
                        },
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            deleteFile(index, reports[index]["documentId"]);
                          },
                        ),
                      ),
                    );
                  },
                );
              } else {
                return Text("Something Went wrong!!!".tr);
              }
            } else {
              return Text("Something Went wrong!!!".tr);
            }
          }),
      floatingActionButton: FloatingActionButton(
        backgroundColor: MLColors.blue,
        foregroundColor: Colors.white,
        onPressed: () {
          // // Add code to add a file here.
          // Map<String, dynamic> newFile = {
          //   "documentId": "1212134",
          //   "fileName": "New File.docx",
          //   "uploadedOn": "2023-10-25",
          //   "uploadPath": "https://example.com/new-file.docx",
          // };
          // addFile();
          openBottomSheet();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> openlink(var url) async {
    if (!await launchUrl(Uri.parse(url))) {
      throw Exception('Could not launch ');
    }
  }
}
