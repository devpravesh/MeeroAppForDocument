import 'dart:async';
import 'dart:developer';
import 'dart:typed_data';

import 'package:meerolink/FPO/Collect%20Soil%20Sample/services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usb_serial/transaction.dart';
import 'package:usb_serial/usb_serial.dart';

import '../../utils/Widget/dialog_utils.dart';

class USBserial extends StatefulWidget {
  const USBserial({super.key});

  @override
  State<USBserial> createState() => _USBserialState();
}

class _USBserialState extends State<USBserial> {
  UsbPort? _port;
  String _status = "Idle";
  List<Widget> _ports = [];
  List<String> receivedData = [];
  final List<Widget> _serialData = [];

  StreamSubscription<String>? _subscription;
  Transaction<String>? _transaction;
  UsbDevice? _device;

  // final TextEditingController _textController = TextEditingController();
  String multilineString = """
""";
  RxBool isloading = false.obs;
  Future<bool> _connectTo(device) async {
    // log(device.toString());
    _serialData.clear();

    if (_subscription != null) {
      _subscription!.cancel();
      _subscription = null;
    }

    if (_transaction != null) {
      _transaction!.dispose();
      _transaction = null;
    }

    if (_port != null) {
      _port!.close();
      _port = null;
    }

    if (device == null) {
      _device = null;
      setState(() {
        _status = "Disconnected";
      });
      return true;
    }

    _port = await device.create();
    if (await (_port!.open()) != true) {
      setState(() {
        _status = "Failed to open port";
      });
      return false;
    }
    _device = device;

    await _port!.setDTR(true);
    await _port!.setRTS(true);
    await _port!.setPortParameters(
        9600, UsbPort.DATABITS_8, UsbPort.STOPBITS_1, UsbPort.PARITY_NONE);

    _transaction = Transaction.stringTerminated(
        _port!.inputStream as Stream<Uint8List>, Uint8List.fromList([13, 10]));

    _subscription = _transaction!.stream.listen((String line) {
      if (line.trim().startsWith("SOIL HEALTH CARD")) {
        receivedData.clear();
        multilineString = "";
      }

      if (line.trim().startsWith("Fertilizer/Manure")) {
        sendSoilSampleToServer();
      }
      //  else {
      receivedData.add(line);
      multilineString += "$line\n";
      log(multilineString, name: "MultiLine");
      // }
      log('Received data: $receivedData');
      setState(() {
        _serialData.add(Text(line));
        if (_serialData.length > 20) {
          _serialData.removeAt(0);
        }
      });
    });

    setState(() {
      _status = "Connected";
    });
    return true;
  }

  void _getPorts() async {
    _ports = [];
    List<UsbDevice> devices = await UsbSerial.listDevices();
    if (!devices.contains(_device)) {
      _connectTo(null);
    }
    // print(devices);

    for (var device in devices) {
      _ports.add(ListTile(
          leading: const Icon(Icons.usb),
          title: Text(device.productName ?? ""),
          subtitle: Text(device.manufacturerName ?? ""),
          trailing: ElevatedButton(
            child: Text(_device == device ? "Disconnect" : "Connect"),
            onPressed: () {
              _connectTo(_device == device ? null : device).then((res) {
                _getPorts();
              });
            },
          )));
    }

    setState(() {
      print(_ports);
    });
  }

  @override
  void initState() {
    super.initState();

    UsbSerial.usbEventStream!.listen((UsbEvent event) {
      _getPorts();
    });

    _getPorts();
  }

  @override
  void dispose() {
    super.dispose();
    _connectTo(null);
  }

  void sendSoilSampleToServer() async {
    isloading(true);
    await SoilSampleServices.storeSampleData(multilineString).then((value) {
      DialogUtils.getsuccesssnack(value['msg']);
      setState(() {});
    });
    isloading(false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: Obx(() => isloading.value
          ? Container(
              color: Colors.grey[100],
              height: 150,
              child: const Center(child: CircularProgressIndicator()))
          : const SizedBox()),
      body: SingleChildScrollView(
        child: Center(
            child: Column(children: <Widget>[
          Text(
              _ports.isNotEmpty
                  ? "Available Serial Ports"
                  : "No serial devices available",
              style: Theme.of(context).textTheme.titleLarge),
          ..._ports,
          Text('Status: $_status\n'),
          Text("Result Data", style: Theme.of(context).textTheme.titleLarge),
          ..._serialData,
        ])),
      ),
    );
  }
}
