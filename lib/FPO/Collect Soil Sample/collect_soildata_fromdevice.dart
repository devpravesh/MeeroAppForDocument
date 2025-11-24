import 'package:meerolink/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/Drawers/MLDrawer.dart';
import '../../utils/constants.dart';
import 'collect_usb.dart';
import 'collect_bt.dart';

class CollectSoilTestFromDevice extends StatefulWidget {
  const CollectSoilTestFromDevice({Key? key}) : super(key: key);

  @override
  State<CollectSoilTestFromDevice> createState() =>
      _CollectSoilTestFromDeviceState();
}

class _CollectSoilTestFromDeviceState extends State<CollectSoilTestFromDevice>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _tabs = [
    const Tab(text: 'Bluetooth'),
    const Tab(text: 'USB'),
  ];

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    _tabController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: customAppBar(
        "SoilSample".tr,
      ),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      body: ListView(children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            decoration: BoxDecoration(
              color: knewBackgroundColor,
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: TabBar(
              controller: _tabController,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0),
                  color: kSecondaryColor),
              labelColor: Colors.white,
              dividerColor: Colors.transparent,
              unselectedLabelColor: Colors.black,
              tabs: _tabs,
            ),
          ),
        ),
        Container(
          color: Colors.red,
          child: SizedBox(
            height: Get.height - 150,
            child: TabBarView(
                controller: _tabController,
                children: const [CollectSoilSampleFromBT(), USBserial()]),
          ),
        )
      ]),
    );
  }
}
