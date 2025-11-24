import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Models/pendingfarmerrequestforfpo.dart';
import 'requested_farmer_detailspage.dart';

class RequestedFarmerCard extends StatefulWidget {
  const RequestedFarmerCard({
    super.key,
    required this.snap,
  });

  final Farmer snap;

  @override
  State<RequestedFarmerCard> createState() => _RequestedFarmerCardState();
}

class _RequestedFarmerCardState extends State<RequestedFarmerCard> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: const BorderRadius.all(Radius.circular(12))),
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: ListTile(
            onTap: () {
              Get.to(
                () => RequestedFarmerDetailPage(
                  farmerId: widget.snap.farmerId!,
                  id: widget.snap.id,
                ),
              )!
                  .then((value) {
                setState(() {});
              });
            },
            //textColor: Colors.black,
            shape: RoundedRectangleBorder(
              side: const BorderSide(color: Colors.transparent, width: 1),
              borderRadius: BorderRadius.circular(5),
            ),
            title: Text(
              widget.snap.farmerName ?? "",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: Colors.black,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      widget.snap.cityName ?? "",
                      style: const TextStyle(fontWeight: FontWeight.bold),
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
                        widget.snap.createDateLang!,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
        // customDivider()
      ],
    );
  }
}
