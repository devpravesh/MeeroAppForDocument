import 'dart:developer';
import 'package:meerolink/utils/Widget/dialog_utils.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../utils/Widget/loading.dart';
import '../../utils/noDataFound.dart';
import 'services.dart';

class CollectSoilSampleFromBT extends StatefulWidget {
  const CollectSoilSampleFromBT({super.key});

  @override
  State<CollectSoilSampleFromBT> createState() =>
      _CollectSoilSampleFromBTState();
}

class _CollectSoilSampleFromBTState extends State<CollectSoilSampleFromBT> {
  BluetoothState _bluetoothState = BluetoothState.UNKNOWN;
  // Initializing a global key, as it would help us in showing a SnackBar later
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  // Get the instance of the Bluetooth
  final FlutterBluetoothSerial _bluetooth = FlutterBluetoothSerial.instance;
  // Track the Bluetooth connection with the remote device
  BluetoothConnection? connection;

  int? _deviceState;

  bool isDisconnecting = false;

  // To track whether the device is still connected to Bluetooth
  bool get isConnected => connection != null && connection!.isConnected;

  // Define some variables, which will be required later
  List<BluetoothDevice> _devicesList = [];
  BluetoothDevice? _device;
  bool _connected = false;
  bool _isButtonUnavailable = false;

  @override
  void initState() {
    Permission.bluetooth.request();
    super.initState();

    // Get current state
    FlutterBluetoothSerial.instance.state.then((state) {
      setState(() {
        _bluetoothState = state;
      });
    });

    _deviceState = 0; // neutral

    // If the bluetooth of the device is not enabled,
    // then request permission to turn on bluetooth
    // as the app starts up
    enableBluetooth();

    // Listen for further state changes
    FlutterBluetoothSerial.instance
        .onStateChanged()
        .listen((BluetoothState state) {
      setState(() {
        _bluetoothState = state;
        if (_bluetoothState == BluetoothState.STATE_OFF) {
          _isButtonUnavailable = true;
        }
        getPairedDevices();
      });
    });
  }

  @override
  void dispose() {
    // Avoid memory leak and disconnect
    if (isConnected) {
      isDisconnecting = true;
      connection!.dispose();
      connection = null;
    }

    super.dispose();
  }

  // Request Bluetooth permission from the user
  Future enableBluetooth() async {
    var status = await Permission.bluetoothConnect.request();
    await Permission.bluetoothScan.request();
    if (status != PermissionStatus.granted) {
      Get.dialog(const BluetoothPermissionDialog());
      _isButtonUnavailable = true;
      return false;
    }
    // Retrieving the current Bluetooth state
    _bluetoothState = await FlutterBluetoothSerial.instance.state;
    log(_bluetoothState.toString());
    // If the bluetooth is off, then turn it on first
    // and then retrieve the devices that are paired.
    if (_bluetoothState == BluetoothState.STATE_OFF) {
      await FlutterBluetoothSerial.instance.requestEnable();
      await getPairedDevices();
      return true;
    } else {
      // Fluttertoast.showToast(msg: "Please Give the Permission Of Bluetooth");
      await getPairedDevices();
    }
    return false;
  }

  Future<void> getPairedDevices() async {
    List<BluetoothDevice> devices = [];
    try {
      devices = await _bluetooth.getBondedDevices();
    } catch (e) {
      log("Error $e");
      DialogUtils.displayToast("Plateform Exception Issue Occure");
    }

    // It is an error to call [setState] unless [mounted] is true.
    if (!mounted) {
      return;
    }

    // Store the [devices] list in the [_devicesList] for accessing
    // the list outside this class
    setState(() {
      _devicesList = devices;
    });
  }

  RxList<String> receivedData = [""].obs;
  String multilineString = """
""";
//   RxList<String> fakeData = [
//     """
//   SOIL HEALTH CARD by PUSA STFR METER

// Name of Farmer:

// Soil Health Card No.:   Validity:

// Address:Village:  Sub District:   District:   PIN:

// Aadhar No.:
//       Soil Sample Details:

// ,
// Sample collected on:  Survey No.: Khasra No./Drag No.: Farm Size:

// Geo Position(GPS):Latitude:   Longitude:  Irrigated/Rainfed:

// SL.No.,

// , 0001.

// , Parameter       Value   Category    Remark
// , pH    , 07.32,    Moderately alkaline,
// EC(mS/cm)   , 00.12   , (Non saline)  ,
// Macronutrients
// OC(%)   , .6964   (MED)
// Av N(kg/ha)   , 0500.   (MED) ,
// Phos(kg/ha)   , 096.3   (V HIGH)
// Pot(kg/ha)    , 600.0   (V HIGH)
// Sulph(mg/kg)  , 022.5   (suffic.)    Add no  Gypsm,
// Micronutrients
// ZINC(mg/kg)       , 004.3   (suffic.)    Add no  Zincsulphat,
// BORON(mg/kg)      , 000.3   (deffic.)   Add4kg/acre Borax,
// Iron(mg/kg)       , 001.2   (deffic.)   Add 40kg/acre Ironsulph,
// Mangan(mg/kg)     , 000.4   (deffic.)   Add50kg/acre MangSulph),
// Copper(mg/kg      , 000.0   (deffic.)   Add4kg/acre HCl-Cu(mg/kg)

//   """
//   ].obs;

  RxBool isloading = false.obs;
  @override
  Widget build(BuildContext context) {
    // sendSoilSampleToServer();
    return Scaffold(
      bottomNavigationBar: Obx(() => isloading.value
          ? Container(
              color: Colors.grey[100],
              height: 150,
              child: const Center(child: CircularProgressIndicator()))
          : const SizedBox()),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: <Widget>[
              Visibility(
                visible: _isButtonUnavailable &&
                    _bluetoothState == BluetoothState.STATE_ON,
                child: const LinearProgressIndicator(
                  backgroundColor: MLColors.newBlueColor,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(MLColors.activeGreenColor),
                ),
              ),
              Card(
                color: MLColors.lightBlueColor,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                getPairedDevices();
                              },
                              child: const Text(
                                'Enable Bluetooth',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          Switch(
                            value: _bluetoothState.isEnabled,
                            activeColor: MLColors.activeGreenColor,
                            activeTrackColor: MLColors.newBlueColor,
                            onChanged: (bool value) {
                              future() async {
                                if (value) {
                                  await FlutterBluetoothSerial.instance
                                      .requestEnable();
                                } else {
                                  await FlutterBluetoothSerial.instance
                                      .requestDisable();
                                }

                                await getPairedDevices();
                                _isButtonUnavailable = false;

                                if (_connected) {
                                  _disconnect();
                                }
                              }

                              future().then((_) {
                                setState(() {});
                              });
                            },
                          )
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                const Text(
                                  "Devices",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(
                                  width: 20,
                                ),
                                Flexible(
                                  child: DropdownButton(
                                    isExpanded: true,
                                    items: _getDeviceItems(),
                                    onChanged: (value) =>
                                        setState(() => _device = value!),
                                    value: _devicesList.isNotEmpty
                                        ? _device
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              OutlinedButton.icon(
                                icon: const Icon(
                                  Icons.refresh,
                                ),
                                style: OutlinedButton.styleFrom(
                                    side:
                                        const BorderSide(color: MLColors.blue),
                                    foregroundColor: MLColors.blue),
                                label: const Text(
                                  "Refresh",
                                  style: TextStyle(),
                                ),
                                onPressed: () async {
                                  await getPairedDevices().then((_) {
                                    show('Device list refreshed');
                                  });
                                },
                              ),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                    foregroundColor: knewTextColor,
                                    side: BorderSide(
                                        color: _isButtonUnavailable
                                            ? Colors.grey
                                            : knewTextColor)),
                                onPressed: _isButtonUnavailable
                                    ? null
                                    : _connected
                                        ? _disconnect
                                        : _connect,
                                child:
                                    Text(_connected ? 'Disconnect' : 'Connect'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              if (!_connected)
                Column(
                  children: [
                    const SizedBox(
                      height: 30,
                    ),
                    InkWell(
                        onTap: () {
                          if (kDebugMode) {
                            // sendFakeSoilSampleToServer();
                          }
                        },
                        child: const Text("Please Connect Bluetooth")),
                  ],
                ),

              Obx(() => Text(receivedData.last.toString())),

              // if (_connected)
              FutureBuilder(
                future: SoilSampleServices.getPendingSoilSample(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const LoadingBox();
                  } else if (snapshot.connectionState == ConnectionState.done) {
                    if (snapshot.hasError) {
                      return NoDataFound(
                        errormsg: snapshot.error.toString(),
                      );
                    } else if (snapshot.hasData) {
                      var snaps = snapshot.data!.soilSample!.obs;

                      return SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          children: [
                            ...snaps.map((soil) => Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: ListTile(
                                    leading: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                          (snaps.indexOf(soil) + 1).toString()),
                                    ),
                                    minLeadingWidth: 5,
                                    shape: OutlineInputBorder(
                                        borderSide: BorderSide.none,
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                    tileColor: MLColors.lightBlueColor,
                                    title: Text(
                                        "${soil.salutation ?? ""} ${soil.firstName ?? ""} ${soil.middleName ?? ""} ${soil.lastName ?? ""}"),
                                    subtitle: Text(
                                        "Kit Sample No. - ${soil.kitSampleNo.toString()}"),
                                  ),
                                )),
                          ],
                        ),
                      );
                    } else {
                      return Text("Something Went Wrong!!!".tr);
                    }
                  } else {
                    return Text("Something Went Wrong!!!".tr);
                  }
                },
              )
            ],
          ),
        ),
      ),
    );
  }

  List<DropdownMenuItem<BluetoothDevice>> _getDeviceItems() {
    List<DropdownMenuItem<BluetoothDevice>> items = [];
    if (_devicesList.isEmpty) {
      items.add(const DropdownMenuItem(
        child: Text('NONE'),
      ));
    } else {
      for (var device in _devicesList) {
        items.add(DropdownMenuItem(
          value: device,
          child: Text(device.name!),
        ));
      }
    }
    return items;
  }

  // Method to connect to bluetooth
  void _connect() async {
    //  DialogUtils.getsuccesssnack("tapesd");
    // show('Tapped');
    setState(() {
      _isButtonUnavailable = true;
    });
    if (_device == null) {
      show('No device selected');
      DialogUtils.displayToast("No device selected");
      _isButtonUnavailable = false;
    } else {
      // DialogUtils.getsuccesssnack("Device Selected");
      try {
        log(isConnected.toString(), name: "Status");
        if (!isConnected) {
          await BluetoothConnection.toAddress(_device!.address).then((conn) {
            log(conn.toString(), name: "Connection");
            DialogUtils.getsuccesssnack('Connected to the device');
            connection = conn;
            setState(() {
              _connected = true;
            });
            connection!.input!.listen((data) {
              // print(data);
              var stringData = String.fromCharCodes(data);

              if (stringData.trim().startsWith("SOIL HEALTH CARD")) {
                receivedData.clear();
                multilineString = "";
              }
              print(stringData);
              // if (receivedData.length == 25) {
              //   sendSoilSampleToServer();
              // }
              if (stringData.trim().startsWith("izer/Manu") ||
                  stringData.trim().startsWith("lizer/Manu") ||
                  stringData.trim().startsWith("tilizer/Manu") ||
                  stringData.trim().startsWith("Fertilizer/Manure")) {
                sendSoilSampleToServer();
              }
              //  else {
              receivedData.add(stringData);
              multilineString += stringData;
              log(multilineString, name: "MultiLine");
              // }
              log('Received data: ${receivedData}');
              // var temp1 = receivedData
              //     .map((string) => string.trim().replaceAll("\n", ""))
              //     .toList();
              // if (temp1.indexOf("MOP") == (receivedData.length - 2)) {
              //   sendSoilSampleToServer();
              // }
              // setState(() {});
            });
            connection!.input!.listen(null).onDone(() {
              if (isDisconnecting) {
                log('Disconnecting locally!');
              } else {
                log('Disconnected remotely!');
              }
              if (mounted) {
                setState(() {});
              }
            });
          }).catchError((error) {
            log('Cannot connect, exception occurred');
            log(error.toString());
            DialogUtils.displayToast("socket might closed or timeout");
          });
          // show('Device connected');

          setState(() => _isButtonUnavailable = false);
        }
      } on Exception catch (e) {
        DialogUtils.getsuccesssnack(e.toString());
      }
    }
  }

  void sendSoilSampleToServer() async {
    isloading(true);
    await SoilSampleServices.storeSampleData(multilineString).then((value) {
      DialogUtils.getsuccesssnack(value['msg']);
      setState(() {});
    });
    isloading(false);
  }

  // void sendFakeSoilSampleToServer() {
  //   SoilSampleServices.storeSampleData('Received data: $fakeData')
  //       .then((value) {
  //     DialogUtils.getsuccesssnack(value['msg']);
  //     setState(() {});
  //   });
  // }

  // Method to disconnect bluetooth
  void _disconnect() async {
    setState(() {
      _isButtonUnavailable = true;
      _deviceState = 0;
    });

    await connection!.close();
    show('Device disconnected');
    if (!connection!.isConnected) {
      setState(() {
        _connected = false;
        _isButtonUnavailable = false;
      });
    }
  }

  Future show(
    String message, {
    Duration duration: const Duration(seconds: 3),
  }) async {
    Future.delayed(const Duration(milliseconds: 100));
    await DialogUtils.displayToast(message);
    log(message);
    // ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    //   content: Text(
    //     message,
    //   ),
    //   duration: duration,
    // ));
  }
}

class BluetoothPermissionDialog extends StatelessWidget {
  const BluetoothPermissionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Bluetooth Permission Required'),
      content:
          const Text('Please grant Bluetooth permission to use this feature.'),
      actions: <Widget>[
        TextButton(
          child: const Text('OK'),
          onPressed: () {
            Get.back(); // Close the dialog
          },
        ),
        TextButton(
          child: const Text('Request Again'),
          onPressed: () async {
            await Permission.bluetoothConnect.request();
            Get.back(); // Close the dialog
          },
        ),
      ],
    );
  }
}
