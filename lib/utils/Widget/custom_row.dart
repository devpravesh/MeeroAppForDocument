import 'package:flutter/material.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/utils/colors.dart';

Widget customeTextRow({required title, required text, bool? isLast}) {
  return text == null || text.toString().isEmpty
      ? const SizedBox()
      : Column(
          children: [
            Row(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '$title',
                    softWrap: true,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Label(label: ': '),
                // SizedBox(
                //   width: 5,
                // ),
                Expanded(
                  flex: 2,
                  //   width: Get.width * .47,
                  child: Text(
                    '$text',
                    // maxLines: 5,
                    textAlign: TextAlign.start,
                  ),
                )
              ],
            ),
            isLast == true
                ? const SizedBox()
                : const Divider(
                    thickness: 0.1,
                    color: knewTextColor,
                  ),
          ],
        );
}
