import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Utils/colors.dart';

import '../utils/Drawers/MLDrawer.dart';
import '../utils/constants.dart';

class CppPage extends StatelessWidget {
  const CppPage({super.key});

  static final RxInt selectedIndex = (-1).obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: MLDrawer(),
      ),
      appBar: customAppBar(
        "CPP".tr,
        action: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListView.builder(
          itemCount: 10,
          itemBuilder: (context, i) {
            return Obx(() {
              final isExpanded = selectedIndex.value == i;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: MLColors.black.withAlpha(50)),
                ),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      title: Text('Pit ${i + 1}'),
                      subtitle: const Text('Crop Stage Name'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(onPressed: () {}, child: Text('View')),
                          Icon(Icons.add
                              // isExpanded ? Icons.expand_less : Icons.expand_more,
                              ),
                        ],
                      ),
                      onTap: () {
                        selectedIndex.value =
                            isExpanded ? -1 : i; // toggle expand/collapse
                      },
                    ),
                    if (isExpanded)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Divider(),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Label(label: 'Start Date\n06/09/2025'),
                                    i == 0
                                        ? TextButton(
                                            onPressed: () {},
                                            child: Text('End Cycle'))
                                        : Label(label: 'End Date\n06/10/2025'),
                                  ],
                                ),
                                Label(label: 'Summary'),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              );
            });
          },
        ),
      ),
    );
  }
}
