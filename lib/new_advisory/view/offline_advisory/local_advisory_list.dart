import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:meerolink/new_advisory/controller/advisory_controller_farmer.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utils/constants.dart';
import 'local_advisory_details.dart';

class AdvisoryListPage extends StatefulWidget {
  const AdvisoryListPage({super.key, this.backButton});
  final bool? backButton;

  @override
  State<AdvisoryListPage> createState() => _AdvisoryListPageState();
}

class _AdvisoryListPageState extends State<AdvisoryListPage> {
  // ignore: unused_field
  final AdvisoryController _controller = Get.isRegistered<AdvisoryController>()
      ? Get.find<AdvisoryController>()
      : Get.put(AdvisoryController());
  List<Map<String, dynamic>> savedForms = [];

  @override
  void initState() {
    super.initState();
    _loadSavedForms();
  }

  RxBool isLoading = true.obs;
  Future<void> _loadSavedForms() async {
    isLoading.value = true;
    try {
      final box = await Hive.openBox<String>('pendingForms');
      setState(() {
        savedForms = box.values
            .map((form) => jsonDecode(form) as Map<String, dynamic>)
            .toList();
      });
    } finally {
      isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(
        'listOfSavedAdvisory'.tr,
      ),
      drawer: widget.backButton != true ? Drawer(child: MLDrawer()) : null,
      body: Obx(() => isLoading.value
          ? const Center(child: CircularProgressIndicator())
          : savedForms.isEmpty
              ? Center(child: NoDataFound(errormsg: 'noSavedAdvisory'.tr))
              : ListView.builder(
                  itemCount: savedForms.length,
                  itemBuilder: (context, index) {
                    final form = savedForms[index];
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                          title: Text(
                            '${form['farmerName'] ?? ''} - ${form['farmBlockName'] ?? ''}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${"${'advisory'.tr}: "}${form['remarks']?.isNotEmpty == true ? form['remarks'] : 'audio'.tr}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios),
                          onTap: () {
                            Get.to(
                              () => AdvisoryDetailPage(
                                  formData: form, index: index),
                            )!
                                .then((value) async {
                              await _loadSavedForms();
                            });
                          }),
                    );
                  },
                )),
    );
  }
}
