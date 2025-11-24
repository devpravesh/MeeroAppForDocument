import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/network_service/api_endpoints.dart';
import 'package:meerolink/utils/network_service/network_client.dart';

class HealthCardController extends NetworkClient {
  // This controller can be used to manage the health card data and operations
  // related to horticulture health cards.

  var farmerList = List<dynamic>.empty(growable: true).obs;
  var healthCardDetails = List<dynamic>.empty(growable: true).obs;
  var isLoading = true.obs;
  var farmerId = ''.obs;
  var farmBlockId = ''.obs;
  // Example method to fetch health card data
  Future<void> getListToViewHorticultureHealthCard() async {
    try {
      isLoading.value = true;
      await get(
          url: ApiEndPoints.getListToViewHorticultureHealthCard,
          isCompanyId: false,
          params: {}).then((response) {
        logger.d(response.data);
        if (response.statusCode == 200) {
          var data = response.data;
          if (response.data["status"] == "success") {
            farmerList.value = data['farmBlockDetail'] ?? [];
          } else {
            Fluttertoast.showToast(
                msg: response.data["msg"] ?? "Failed to fetch data");
          }
        } else {
          logger.d("Failed to fetch health card data: ${response.statusCode}");
        }
      });
      // Logic to fetch data from an API or database
    } catch (e) {
      logger.d("Error fetching health card data: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getDetailsToViewHorticultureHealthCard(
      {required String farmerId, required String farmblockId}) async {
    healthCardDetails.clear();
    try {
      isLoading.value = true;
      await get(
          url: ApiEndPoints.getDetailsToViewHorticultureHealthCard,
          isCompanyId: false,
          params: {
            'farmerId': farmerId,
            "farmBlockId": farmblockId,
          }).then((response) {
        logger.d(response.data);
        if (response.statusCode == 200) {
          var data = response.data;
          if (response.data["status"] == "success") {
            healthCardDetails.addAll([data['details']]);
          } else {
            Fluttertoast.showToast(
                msg: response.data["msg"] ?? "Failed to fetch data");
          }
        } else {
          logger.d("Failed to fetch health card data: ${response.statusCode}");
        }
      });
      // Logic to fetch data from an API or database
    } catch (e) {
      logger.d("Error fetching health card data: $e");
    } finally {
      isLoading.value = false;
      getsoilSampleDetail(healthCardDetails[0]["soilSampleId"]);
    }
  }

  var soilSampleDetails = List<dynamic>.empty(growable: true).obs;
  RxBool isSoilTestsLoading = true.obs;
  Future getsoilSampleDetail(dynamic sampleId) async {
    isSoilTestsLoading.value = true;
    try {
      if (sampleId == null || sampleId.toString().isEmpty) {
        return;
      }
      var response = await get(
          url: "/soilsampledetailById/$sampleId",
          params: {},
          isCompanyId: false);
      if (response.statusCode == 200) {
        logger.d(response.data);
        soilSampleDetails.assign(response.data);
      }
    } catch (e) {
      logger.d(e);
    } finally {
      isSoilTestsLoading.value = false;
    }
  }
}
