import 'package:meerolink/Views/langselection.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class LoadingScreen extends StatelessWidget {
  int currentPage = 0;
  var bottomText = ValueNotifier<String>('Next');

  final PageController controller = PageController();

  LoadingScreen({super.key});

  void changePage() {
    controller.animateToPage(currentPage + 1,
        duration: const Duration(milliseconds: 250), curve: Curves.bounceInOut);
  }

  List<Widget> pages = [
    page(
        image: MLconst.onBoardingImage1,
        title:
            'MeeroLink allows you to remain connected with all members & management of your FPO',
        isMiddlePage: false,
        islastPage: false),
    page(
        image: MLconst.onBoardingImage2,
        title:
            'This app allows you to manage your farm from the palm of your hand with following products and services from Meero Labs:',
        isMiddlePage: true,
        islastPage: false),
    page(
        image: MLconst.onBoardingImage3,
        title:
            'It sends alerts and triggers on important actions which need to be taken on the farm.',
        isMiddlePage: false,
        islastPage: true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.white,
        height: Get.height,
        width: Get.width,
        child: Stack(
          children: [
            Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SizedBox(
                  width: Get.width,
                  height: Get.height,
                  child: PageView(
                    controller: controller,
                    children: pages,
                    onPageChanged: (int i) {
                      currentPage = i;
                      if (currentPage == 2) {
                        bottomText.value = 'Finish';
                      } else {
                        bottomText.value = 'Next';
                      }
                    },
                  ),
                )),
            Positioned(
              bottom: Get.height * 0.10,
              left: 0,
              right: 0,
              child: Align(
                alignment: Alignment.center,
                child: SmoothPageIndicator(
                  controller: controller,
                  count: pages.length,
                  effect: WormEffect(
                      dotColor: Colors.grey,
                      activeDotColor: MLColors.onBoardingTextColor,
                      dotHeight: Get.height * 0.01,
                      dotWidth: Get.width * 0.022,
                      // expansionFactor: 3,
                      spacing: 5),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 10,
              right: 10,
              child: Container(
                  height: Get.height * 0.08,
                  width: Get.width,
                  alignment: Alignment.bottomCenter,
                  child: Container(
                      padding: EdgeInsets.fromLTRB(Get.width * 0.06, 0,
                          Get.width * 0.06, Get.height * 0.03),
                      width: Get.width,
                      child: ValueListenableBuilder(
                        valueListenable: bottomText,
                        builder: (context, value, child) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Visibility(
                                visible: value == 'Finish' ? false : true,
                                child: GestureDetector(
                                    onTap: () {
                                      //Navigation
                                      Get.to(() => SelectLang(
                                            isFromMLDrawer: false,
                                          ));
                                      //  Get.toNamed(Routes.login);
                                    },
                                    child: const Text(
                                      'Skip',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: MLColors.onBoardingTextColor,
                                          fontSize: 20),
                                    )

                                    //  Label(
                                    //   label: 'Skip',
                                    //   color: ColorsClass.primaryColor,
                                    //   fontWeight: FontWeight.w700,
                                    // )
                                    ),
                              ),
                              SizedBox(
                                width: Get.width * 0.3,
                                child: MLButton(
                                    text: value,
                                    onTap: () {
                                      value == 'Finish'
                                          ? Get.to(() => SelectLang(
                                                isFromMLDrawer: false,
                                              ))
                                          // Get.toNamed(Routes.login)
                                          : changePage();
                                    }),
                              )
                            ],
                          );
                        },
                      ))),
            )
          ],
        ),
      ),
    );
  }
}

Widget page(
        {required String image,
        required String title,
        // required String subtitle,
        required bool isMiddlePage,
        required bool islastPage}) =>
    SafeArea(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: islastPage
                ? const EdgeInsets.only(top: 30)
                : const EdgeInsets.all(30),
            child: Image.asset(
              image,
              height: Get.height * 0.4,
              width: Get.width,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.high,
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          Padding(
              padding: const EdgeInsets.only(left: 10, right: 10),
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: MLColors.onBoardingTextColor,
                  fontSize: 18,
                ),
                textAlign: TextAlign.center,
              )),
          const SizedBox(
            height: 20,
          ),
          isMiddlePage
              ? const Padding(
                  padding: EdgeInsets.only(left: 10, right: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 2, right: 5),
                                  child: Icon(
                                    CupertinoIcons.checkmark_seal_fill,
                                    color: Colors.green,
                                    size: 12,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    'Moisture Sensors',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        color: MLColors.onBoardingTextColor,
                                        fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 2, right: 5),
                                  child: Icon(
                                    CupertinoIcons.checkmark_seal_fill,
                                    color: Colors.green,
                                    size: 12,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    'Soil Testing Equipment',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        color: MLColors.onBoardingTextColor,
                                        fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 2, right: 5),
                                  child: Icon(
                                    CupertinoIcons.checkmark_seal_fill,
                                    color: Colors.green,
                                    size: 12,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    'Multispectral Imaging',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        color: MLColors.onBoardingTextColor,
                                        fontSize: 14),
                                  ),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 5.0, right: 5),
                                  child: Icon(
                                    CupertinoIcons.checkmark_seal_fill,
                                    color: Colors.green,
                                    size: 12,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    'Weather Forecasting',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        color: MLColors.onBoardingTextColor,
                                        fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 5.0, right: 5),
                                  child: Icon(
                                    CupertinoIcons.checkmark_seal_fill,
                                    color: Colors.green,
                                    size: 12,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    'Post-Harvest Solutions',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        color: MLColors.onBoardingTextColor,
                                        fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 5.0, right: 5),
                                  child: Icon(
                                    CupertinoIcons.checkmark_seal_fill,
                                    color: Colors.green,
                                    size: 12,
                                  ),
                                ),
                                Text(
                                  'Market Connect',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w400,
                                      color: MLColors.onBoardingTextColor,
                                      fontSize: 14),
                                ),
                              ],
                            )
                          ],
                        ),
                      )
                    ],
                  ))
              : const SizedBox()
        ],
      ),
    );
