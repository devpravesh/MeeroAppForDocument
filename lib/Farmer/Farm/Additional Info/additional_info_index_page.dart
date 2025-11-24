import 'package:meerolink/Farmer/Farm/Additional%20Info/updateinfo.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/Widget/loading.dart';
import '../../../utils/noDataFound.dart';
import '../../services/farm_services.dart';

class AdditionalInfoIndexPage extends StatefulWidget {
  const AdditionalInfoIndexPage({super.key, this.farmerId});
  final farmerId;
  @override
  State<AdditionalInfoIndexPage> createState() =>
      _AdditionalInfoIndexPageState();
}

class _AdditionalInfoIndexPageState extends State<AdditionalInfoIndexPage> {
  @override
  void initState() {
    super.initState();
  }

  RxBool isLoading = true.obs;
  var respData;
  // = {
  //   "status": "success",
  //   "data": {
  //     "additionalBusiness": "Add 2",
  //     "typeOfAgricultureId": 2,
  //     "typeOfAgricultureName": "Shifting Cultivation",
  //     "salesOfProduce": "Prod2",
  //     "isProduceExported": 1,
  //     "sourceOfProcurement": "source 2",
  //     "procurementCost": "12 lakhs",
  //     "reference1": "ref 22",
  //     "reference2": "ref44"
  //   }
  // };
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar("additionalInfoDetail".tr, action: [
        if (widget.farmerId == null)
          IconButton(
              onPressed: () {
                Get.to(() => UpdateAdditionalInfoScreen(
                          responseData: respData,
                        ))!
                    .then((value) {
                  setState(() {});
                });
              },
              icon: Image.asset(
                "assets/images/edit.png",
                scale: 10,
                color: Colors.white,
              )),
      ]),
      body: FutureBuilder(
          future: FarmServices().getFarmerAdditionalInfo(widget.farmerId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LoadingBox();
            } else if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.hasError) {
                return NoDataFound(
                  errormsg: snapshot.error.toString(),
                );
              } else if (snapshot.hasData) {
                if (snapshot.data!['status'] != "success") {
                  return NoDataFound(errormsg: snapshot.data!['msg']);
                } else {
                  respData = snapshot.data;
                  var responseData = snapshot.data!;
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ListView(
                      children: <Widget>[
                        InfoCard("additionalBusiness".tr,
                            responseData["data"]["additionalBusiness"] ?? ""),
                        InfoCard(
                            "GI No. : ".tr, responseData["data"]["giNo"] ?? ""),
                        InfoCard(
                            "typeOfAgriculture".tr,
                            responseData["data"]["typeOfAgricultureName"] ??
                                ""),
                        InfoCard("salesOfProduce".tr,
                            responseData["data"]["salesOfProduce"] ?? ""),
                        InfoCard(
                            "isProduceExported".tr,
                            responseData["data"]["isProduceExported"] == 1
                                ? "Yes".tr
                                : "No".tr),
                        InfoCard("sourceOfProcurement".tr,
                            responseData["data"]["sourceOfProcurement"] ?? ""),
                        InfoCard("procurementCost".tr,
                            responseData["data"]["procurementCost"] ?? ""),
                        InfoCard("reference1".tr,
                            responseData["data"]["reference1"] ?? ""),
                        InfoCard("reference2".tr,
                            responseData["data"]["reference2"] ?? ""),
                      ],
                    ),
                  );
                }
              } else {
                return Text("Something Went Wrong!!!".tr);
              }
            } else {
              return Text("Something Went Wrong!!!".tr);
            }
          }),
    );
  }
}

class InfoCard extends StatelessWidget {
  final String title;
  final String value;

  const InfoCard(this.title, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      // elevation: 4.0,
      color: Colors.grey.shade100,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: const TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
