import 'dart:developer';
import 'dart:io';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:path_provider/path_provider.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

Future download(String url, String filename) async {
  String? savePath;

  if (Platform.isAndroid) {
    savePath = '/storage/emulated/0/Download/$filename';
  } else if (Platform.isIOS) {
    final directory = await getApplicationDocumentsDirectory();
    savePath = '${directory.path}/$filename';
  } else {
    DialogUtils.displayToast('Unsupported platform');
  }
  // var savePath =
  //     '/storage/emulated/0/Android/data/com.meerolink.app/files/$filename';
  var dio = Dio();
  dio.interceptors.add(LogInterceptor());
  try {
    var response = await dio.get(
      url,
      onReceiveProgress: showDownloadProgress,
      //Received data with List<int>
      options: Options(
        responseType: ResponseType.bytes,
        followRedirects: false,
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    var file = File(savePath!);
    var raf = file.openSync(mode: FileMode.write);
    // response.data is List<int> type
    raf.writeFromSync(response.data);
    await raf.close();
  } catch (e) {
    logger.d(e.toString());
  }
}

void showDownloadProgress(received, total) {
  if (total != -1) {
    log((received / total * 100).toStringAsFixed(0) + '%');
    downloadProgressInString((received / total * 100).toStringAsFixed(0) + '%');
  }
}

var downloadProgressInString = ''.obs;

/// eg.  await checkFileExistOrNot("SoilSampleTest${sampleData!['soilSampleDetails']['id']}Report.pdf");
Future<bool> checkFileExistOrNot(filename) async {
  String? savePath;
  if (Platform.isAndroid) {
    savePath = '/storage/emulated/0/Download/$filename';
  } else if (Platform.isIOS) {
    final directory = await getApplicationDocumentsDirectory();
    savePath = '${directory.path}/$filename';
  } else {
    DialogUtils.displayToast('Unsupported platform');
  }

  return await File(savePath!).exists();
}
