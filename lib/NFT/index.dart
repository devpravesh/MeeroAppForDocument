import 'package:meerolink/NFT/nftmodel.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Dashboard/controller/dashboardcontroller.dart';
import '../utils/Widget/button.dart';
import 'widget/certificate.dart';

class NFT extends StatefulWidget {
  const NFT({super.key});

  @override
  State<NFT> createState() => _NFTState();
}

class _NFTState extends State<NFT> {
  Dio dio = Dio();
  final DashboardController _controller = Get.find<DashboardController>();

  @override
  void initState() {
    getNFTdata();
    super.initState();
  }

  RxList<NftModel> nftresp = <NftModel>[].obs;
  final RxBool _isloading = true.obs;
  void getNFTdata() async {
    try {
      _isloading(true);
      final response = await dio.get(_controller.refreshResp[0].cidHash!);
      print(response.data.toString());
      var resp = NftModel.fromJson(response.data);
      nftresp.assign(resp);
    } finally {
      _isloading(false);
    }
  }

  var walletAddress;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: MLColors.newAppBarColor,
        title: Text("NFT".tr, style: const TextStyle(color: Colors.white)),
      ),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      bottomNavigationBar: Obx(
        () => nftresp.isEmpty
            ? const SizedBox()
            : SafeArea(
                child: SizedBox(
                  height: 65,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: MLButton(
                      text: "View on Explorer".tr,
                      onTap: () async {
                        if (!await launchUrl(Uri.parse(
                          /// Live Link of Polygon
                          MLconst.apiUrl == "https://devapi.meerolink.com"
                              ? "https://mumbai.polygonscan.com/address/${_controller.refreshResp[0].walletAddress}#tokentxnsErc721"
                              : "https://polygonscan.com/address/${_controller.refreshResp[0].walletAddress}#tokentxnsErc721",

                          /// Dev Link of Polygon
                        ))) {
                          throw Exception('Could not launch ');
                        }

                        // log(Get.parameters["farmerid"].toString());
                      },
                    ),
                  ),
                ),
              ),
      ),
      body: Obx(() => _isloading.value
          ? const LoadingBox()
          : nftresp.isEmpty
              ? Center(
                  child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "NFT Approval Pending".tr,
                    textAlign: TextAlign.center,
                  ),
                ))
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(
                        height: 10,
                      ),
                      NFTCertificate(
                        imageUrl: nftresp[0].image,
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                                nftresp[0].description ?? "Not Available".tr),
                          ),
                        ],
                      )
                    ],
                  ),
                )),
    );
  }
}
