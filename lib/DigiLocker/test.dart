import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/DigiLocker/digilocker_controller.dart';

class DigiLockerPage extends StatefulWidget {
  const DigiLockerPage({super.key});

  @override
  State<DigiLockerPage> createState() => _DigiLockerPageState();
}

class _DigiLockerPageState extends State<DigiLockerPage> {
  DigilockerController digilockerController = Get.put(DigilockerController());

  bool _isLoading = false;
  String? _response;

  Future<void> _callDigiLocker() async {
    // digilockerController.initializeDigilocker();
    setState(() {
      _isLoading = true;
      _response = null;
    });

    // Simulate DigiLocker API call
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _isLoading = false;
      _response = "DigiLocker call successful!";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DigiLocker Integration'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _isLoading ? null : _callDigiLocker,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Call DigiLocker'),
            ),
            const SizedBox(height: 24),
            if (_response != null)
              Text(
                _response!,
                style: const TextStyle(fontSize: 16, color: Colors.green),
              ),
          ],
        ),
      ),
    );
  }
}
