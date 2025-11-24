import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LanguageDropdown extends StatefulWidget {
  final Function(String) onLanguageChanged; // Callback function

  const LanguageDropdown({super.key, required this.onLanguageChanged});

  @override
  State<LanguageDropdown> createState() => _LanguageDropdownState();
}

class _LanguageDropdownState extends State<LanguageDropdown> {
  String? selectedLanguage = Get.locale != null
      ? Get.locale.toString() == "en"
          ? "en-US"
          : "${Get.locale.toString()}-IN"
      : "en-US";

  @override
  Widget build(BuildContext context) {
    widget.onLanguageChanged(selectedLanguage!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text("PleaseSpeakIn".tr),
            const SizedBox(
              width: 5,
            ),
            DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: false,
                value: selectedLanguage,
                iconEnabledColor: Colors.black,
                style: const TextStyle(color: Colors.black),
                items: const [
                  DropdownMenuItem(
                    value: 'en-US',
                    child: Text('English'),
                  ),
                  DropdownMenuItem(
                    value: 'hi-IN',
                    child: Text('हिंदी'), // Hindi
                  ),
                  DropdownMenuItem(
                    value: 'mr-IN',
                    child: Text('मराठी'), // Marathi
                  ),
                ],
                onChanged: (String? newValue) {
                  setState(() {
                    selectedLanguage = newValue;
                    widget.onLanguageChanged(newValue!); // Trigger callback
                  });
                },
              ),
            ),
          ],
        ),
        if (selectedLanguage == null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              'Please select a language before proceeding.'.tr,
              style: const TextStyle(color: Colors.red),
            ),
          ),
      ],
    );
  }
}
