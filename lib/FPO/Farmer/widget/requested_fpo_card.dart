import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../utils/colors.dart';
import '../../Models/pendingfporequestforfarmer.dart';
import '../requested_fpo_details.dart';

class RequestedFPOCard extends StatelessWidget {
  const RequestedFPOCard({
    super.key,
    required this.snap,
  });

  final Farmer snap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: Colors.grey.shade100,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      onTap: () {
        Get.to(
          () => RequestedFPODetailPage(
            companyId: snap.companyId!,
            id: snap.id!,
          ),
        );
      },
      textColor: Colors.black,
      title: Text(
        snap.companyName ?? "",
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: kSecondaryColor,
              ),
              const SizedBox(width: 5),
              Text(
                snap.cityName ?? "",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          Tooltip(
            message: "Created On".tr,
            child: Row(
              children: [
                const Icon(
                  CupertinoIcons.calendar,
                  color: Colors.black,
                ),
                const SizedBox(width: 5),
                Text(
                  DateFormat("dd-MMM-yy").format(snap.createDate!),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
