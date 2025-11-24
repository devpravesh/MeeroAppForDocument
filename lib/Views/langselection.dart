import 'package:meerolink/Dashboard/controller/dashboardcontroller.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/login/Views/login.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/routes.dart';
import 'package:meerolink/utils/sharedPrefrences/sharedPrefrences.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/Widget/button.dart';

class SelectLang extends StatefulWidget {
  bool isFromMLDrawer;
  SelectLang({super.key, required this.isFromMLDrawer});

  @override
  State<SelectLang> createState() => _SelectLangState();
}

class _SelectLangState extends State<SelectLang> {
  @override
  void initState() {
    checklang();
    // Get.updateLocale(const Locale('en'));
    super.initState();
  }

  // static final SecureStorage secureStorage = SecureStorage();
  checklang() async {
    // await secureStorage.readSecureStorage(key: MLconst.language).then((value) {
    //   selectedlang(value);
    // });
    var lan = await SessionManager().getString(SessionManager.language);
    if (lan == null) {
      selectedlang.value = 'en';
    } else {
      selectedlang.value = lan;
    }
  }

  var selectedlang = "en".obs;
  FocusNode myFocusNode = FocusNode();
  Widget languageIcon(Color color, text) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ClipOval(
          child: Container(
              height: 30,
              width: 30,
              color: color,
              child: Center(
                  child: Text(
                text,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              )))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Padding(
      padding: const EdgeInsets.all(14),
      child: Obx(
        () => Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Image.asset(
              "assets/images/meerolinklogo.png",
              scale: 15,
            ),
            Column(mainAxisAlignment: MainAxisAlignment.start, children: [
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Choose Your Preferred Language",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              SizedBox(
                height: 50,
                child: TextFormField(
                  onTap: () async {
                    selectedlang.value = "mr";
                    Get.updateLocale(const Locale('mr'));
                  },
                  readOnly: true,
                  decoration: InputDecoration(
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                      color: selectedlang.value == "mr"
                          ? MLColors.green
                          : Colors.grey,
                    )),
                    focusColor: selectedlang.value == "mr"
                        ? MLColors.green
                        : Colors.grey,
                    prefixIcon: languageIcon(
                        selectedlang.value == "mr"
                            ? MLColors.green
                            : Colors.grey,
                        "म"),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    suffixIcon: Icon(
                      Icons.check,
                      color: selectedlang.value == "mr"
                          ? MLColors.green
                          : Colors.transparent,
                    ),
                    hintText: "मराठी",
                    hintStyle: TextStyle(
                        color: selectedlang.value == "mr"
                            ? MLColors.green
                            : Colors.black),
                    border: const OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(
                      // width: 0.0 produces a thin "hairline" border
                      borderSide: BorderSide(
                        color: selectedlang.value == "mr"
                            ? MLColors.green
                            : Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              SizedBox(
                height: 50,
                child: TextFormField(
                  onTap: () async {
                    selectedlang.value = "hi";
                    Get.updateLocale(const Locale('hi'));
                  },
                  readOnly: true,
                  decoration: InputDecoration(
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                      color: selectedlang.value == "hi"
                          ? MLColors.green
                          : Colors.grey,
                    )),
                    focusColor: selectedlang.value == "hi"
                        ? MLColors.green
                        : Colors.grey,
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    prefixIcon: languageIcon(
                        selectedlang.value == "hi"
                            ? MLColors.green
                            : Colors.grey,
                        "आ"),
                    suffixIcon: Icon(
                      Icons.check,
                      color: selectedlang.value == "hi"
                          ? MLColors.green
                          : Colors.transparent,
                    ),
                    hintText: "हिंदी",
                    hintStyle: TextStyle(
                        color: selectedlang.value == "hi"
                            ? MLColors.green
                            : Colors.black),
                    border: const OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(
                      // width: 0.0 produces a thin "hairline" border
                      borderSide: BorderSide(
                        color: selectedlang.value == "hi"
                            ? MLColors.green
                            : Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
              SizedBox(
                height: 50,
                child: TextFormField(
                  focusNode: myFocusNode,
                  onTap: () async {
                    selectedlang.value = "en";
                    Get.updateLocale(const Locale('en'));
                  },
                  readOnly: true,
                  decoration: InputDecoration(
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                      color: selectedlang.value == "en"
                          ? MLColors.green
                          : Colors.grey,
                    )),
                    focusColor: selectedlang.value == "en"
                        ? MLColors.green
                        : Colors.grey,
                    // focusedBorder: InputBorder.none,
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    // prefixIcon: ,
                    prefixIcon: languageIcon(
                        selectedlang.value == "en"
                            ? MLColors.green
                            : Colors.grey,
                        "A"),
                    // prefixIcon: Icon(
                    //   Icons.language,
                    //   color: selectedlang.value == "en"
                    //       ? MLColors.green
                    //       : Colors.black,
                    // ),
                    suffixIcon: Icon(
                      Icons.check,
                      color: selectedlang.value == "en"
                          ? MLColors.green
                          : Colors.transparent,
                    ),
                    // labelText: "English",
                    hintText: "English",
                    // alignLabelWithHint: true,
                    hintStyle: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: selectedlang.value == "en"
                          ? MLColors.green
                          : Colors.black,
                    ),
                    labelStyle: TextStyle(
                        color: myFocusNode.hasFocus
                            ? MLColors.green
                            : Colors.black),
                    border: const OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: selectedlang.value == "en"
                            ? MLColors.green
                            : Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(
                height: 10,
              ),
            ]),
            const SizedBox(
              height: 20,
            ),
            Center(
                child: Label(
              label: 'translationNote'.tr,
              textAlign: TextAlign.center,
              fontSize: 12,
            )),
            MLButton(
              onTap: () async {
                if (selectedlang.value == "en") {
                  await (SessionManager()
                      .setString(SessionManager.language, 'en'));
                  if (widget.isFromMLDrawer == true) {
                    Get.delete<DashboardController>(force: true);
                    Get.offAllNamed(Routes.dashboard);
                  } else {
                    Get.toNamed(Routes.login,
                        arguments: {'isEnglishFarmer': true});
                  }
                } else if (selectedlang.value == "hi") {
                  await (SessionManager()
                      .setString(SessionManager.language, 'hi'));
                  if (widget.isFromMLDrawer == true) {
                    Get.delete<DashboardController>(force: true);
                    Get.offAllNamed(Routes.dashboard);
                  } else {
                    Get.toNamed(Routes.login,
                        arguments: {'isEnglishFarmer': false});
                  }
                } else {
                  await (SessionManager()
                      .setString(SessionManager.language, 'mr'));
                  if (widget.isFromMLDrawer == true) {
                    Get.delete<DashboardController>(force: true);
                    Get.offAllNamed(Routes.dashboard);
                  } else {
                    Get.toNamed(Routes.login,
                        arguments: {'isEnglishFarmer': false});
                  }
                }
              },
              text: widget.isFromMLDrawer ? "Save".tr : "Continue".tr,
            )
          ],
        ),
      ),
    ));
  }
}
