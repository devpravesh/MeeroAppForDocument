import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DeleteAccountDialog extends StatelessWidget {
  final String? message;
  const DeleteAccountDialog({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(message != null
          ? "ACCOUNT_DELETION_REQUEST_PENDING".tr
          : 'CONFIRM_ACCOUNT_DELETION'.tr),
      content: Text(message ?? 'ACCOUNT_DELET_REQUEST_TO_ADMIN_MSG'.tr),
      actions: [
        TextButton(
          onPressed: () {
            Get.back(result: false);
          },
          child: Text(message != null ? 'OK'.tr : 'Cancel'.tr),
        ),
        if (message == null)
          TextButton(
            onPressed: () {
              Get.back(result: true);
            },
            child: Text('Yes'.tr),
          ),
      ],
    );
  }
}

// Usage
void showDeleteAccountConfirmationDialog() async {
  bool? confirmDelete = await Get.dialog<bool>(
    const DeleteAccountDialog(),
    barrierDismissible: false,
  );

  if (confirmDelete != null && confirmDelete) {
    // User confirmed account deletion, perform deletion logic here
    // Example: deleteAccount();
    print('Account deleted!');
  } else {
    // User canceled account deletion
    print('Account deletion canceled.');
  }
}
