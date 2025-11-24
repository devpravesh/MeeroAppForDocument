import '../../../lib copy/Utils/network_service/api_endpoints.dart';
import '../../../lib copy/Utils/network_service/network_client.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';

import '../../utils/constants.dart';

class GlobalController extends GetxController {
  final RxBool isLoading = true.obs;
  final RxString cityname = "".obs;
  final RxString farmblockName = "".obs;
  var weatherData = {}.obs;
  var actualPastWeatherData = [];

  Future getWeatherData(var blockId, var bmcId) async {
    weatherData.clear();
    try {
      isLoading(true);
      var response = await NetworkClient().get(
        isCompanyId: false,
        url: ApiEndPoints.viewDetailedWeatherData,
        params: {
          "farmBlockId": blockId ?? "",
          "bmcId": bmcId ?? "",
        },
      );
      var body = response.data;
      logger.d(body);
      weatherData.addAll(body['data']);
    } on FormatException {
      Fluttertoast.showToast(
          msg: "Data Not Found!!!", gravity: ToastGravity.BOTTOM);
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
      logger.d(e);
    } finally {
      isLoading(false);
    }
  }

  var isPastWeatherLoading = true.obs;
  var actualPastWeatherFromDate;
  var actualPastWeatherToDate;
  Future getPastActualWeatherData(String? lat, String? long) async {
    actualPastWeatherData.clear();
    try {
      isPastWeatherLoading(true);
      var response = await NetworkClient().get(
        isCompanyId: false,
        url: ApiEndPoints.viewPastActualWeatherData,
        params: {
          // "actualWSLatitude": "17.3406978",
          // "actualWSLongitude": "75.1887775",
          "actualWSLatitude": lat ?? "",
          "actualWSLongitude": long ?? "",
        },
      );
      var body = response.data;
      logger.d(body);
      actualPastWeatherData.addAll(body['actualWeatherData']);
      actualPastWeatherFromDate = body['fromDate'] ?? "";
      actualPastWeatherToDate = body['toDate'] ?? "";
    } on FormatException {
      Fluttertoast.showToast(
          msg: "Data Not Found!!!", gravity: ToastGravity.BOTTOM);
    } catch (e) {
      Fluttertoast.showToast(msg: e.toString());
      logger.d(e);
    } finally {
      isPastWeatherLoading(false);
    }
  }
}
