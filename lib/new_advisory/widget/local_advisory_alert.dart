import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:meerolink/new_advisory/view/offline_advisory/local_advisory_list.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShowAdvisoryAlert extends StatefulWidget {
  const ShowAdvisoryAlert({super.key});
  @override
  State<ShowAdvisoryAlert> createState() => _ShowAdvisoryAlertState();
}

class _ShowAdvisoryAlertState extends State<ShowAdvisoryAlert> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSavedForms();
    });
    super.initState();
  }

  List<Map<String, dynamic>> savedForms = [];
  Future<void> _loadSavedForms() async {
    final box = await Hive.openBox<String>('pendingForms');
    setState(() {
      savedForms = box.values
          .map((form) => jsonDecode(form) as Map<String, dynamic>)
          .toList();
    });
  }
  // Future<void> _loadSavedForms() async {
  //   final prefs = await SharedPreferences.getInstance();
  //   List<String> storedData = prefs.getStringList('pendingForms') ?? [];
  //   setState(() {
  //     savedForms = storedData
  //         .map((form) => jsonDecode(form) as Map<String, dynamic>)
  //         .toList();
  //   });
  // }

  // Change based on condition
  @override
  Widget build(BuildContext context) {
    return savedForms.isNotEmpty
        ? Padding(
            padding: const EdgeInsets.all(8.0),
            child: GestureDetector(
              onTap: () {
                Get.to(() => const AdvisoryListPage());
              },
              child: Container(
                height: 35,
                decoration: BoxDecoration(
                  color: kWarninngColor,
                  // color: MLColors.inactiveGreenColor,
                  borderRadius: BorderRadius.circular(5),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "localAdvisoryPendingSubmission".tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          "view".tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white,
                          size: 14,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          )
        : const SizedBox.shrink();
  }
}
