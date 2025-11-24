import 'package:meerolink/Irrigation/add_irrigation.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:flutter/Material.dart';
import 'package:get/get.dart';
import '../../../lib/Dashboard/dashboard.dart';
import '../../../lib/Views/contactus.dart';

class MyNavigationBar extends StatefulWidget {
  const MyNavigationBar({Key? key}) : super(key: key);

  @override
  _MyNavigationBarState createState() => _MyNavigationBarState();
}

class _MyNavigationBarState extends State<MyNavigationBar> {
  final _selectedIndex = 0.obs;
  static final List<Widget> _widgetOptions = <Widget>[
    const Dashboard(),
    const AddIrrigation(),
    ContactUS(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex.value = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex.value),
      ),
      bottomNavigationBar: BottomNavigationBar(
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
                icon: const Icon(Icons.house),
                label: "Home".tr,
                backgroundColor: Colors.green),
            BottomNavigationBarItem(
              icon: const Icon(Icons.add_box_outlined),
              label: "Irrigation".tr,
              backgroundColor: Colors.blue,
            ),
            BottomNavigationBarItem(
                icon: const Icon(Icons.person_3_outlined),
                label: "Profile".tr,
                backgroundColor: Colors.yellow),
          ],
          // type: BottomNavigationBarType.shifting,
          currentIndex: _selectedIndex.value,
          selectedItemColor: MLColors.green,
          // iconSize: 40,
          onTap: _onItemTapped,
          elevation: 5),
    );
  }
}
