// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:meerolink/utils/Widget/primary_button.dart';
import 'package:meerolink/utils/colors.dart';

import '../../../lib/FPO/Controller/fpoController.dart';
import 'blockchainLoader.dart';

class GeneralBottomSheet extends StatefulWidget {
  final String title;
  final Widget? content;
  final Widget subTitle;
  final String acceptButtonTitle;
  final String rejectButtonTitle;
  final Function acceptButtonClick;
  final Function rejectButtonClick;

  const GeneralBottomSheet({
    Key? key,
    required this.title,
    this.content,
    required this.subTitle,
    required this.acceptButtonTitle,
    required this.rejectButtonTitle,
    required this.acceptButtonClick,
    required this.rejectButtonClick,
  }) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _GeneralBottomSheetState createState() => _GeneralBottomSheetState();
}

class _GeneralBottomSheetState extends State<GeneralBottomSheet>
    with TickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return FPOController().initialized
        ? Obx(() => Stack(children: [
              SingleChildScrollView(
                primary: true,
                padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom, top: 20),
                child: BottomSheet(
                  onClosing: () => null,
                  enableDrag: false,
                  builder: (BuildContext context) => Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        height: 3,
                        width: 48,
                        decoration: BoxDecoration(
                          color: MLColors.blue,
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Hero(
                        tag: "title",
                        transitionOnUserGestures: true,
                        child: Material(
                          color: Colors.transparent,
                          type: MaterialType.transparency,
                          child: Text(
                            widget.title.toString().trim(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w700,
                                fontSize: 16),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: widget.content,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 30),
                        child: widget.subTitle,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: PrimaryButton(
                                customWidth: true,
                                onClick: () => widget.rejectButtonClick.call(),
                                paddingRight: 8,
                                paddingLeft: 24,
                                paddingTop: 5,
                                paddingBottom: 20,
                                text:
                                    widget.rejectButtonTitle.toString().trim(),
                                isPrimary: false),
                          ),
                          Expanded(
                            child: Hero(
                              tag: "LinkAccount",
                              transitionOnUserGestures: true,
                              child: Material(
                                color: Colors.transparent,
                                type: MaterialType.transparency,
                                child: PrimaryButton(
                                    customWidth: true,
                                    onClick: () =>
                                        widget.acceptButtonClick.call(),
                                    paddingRight: 24,
                                    paddingLeft: 8,
                                    paddingTop: 5,
                                    paddingBottom: 20,
                                    text: widget.acceptButtonTitle
                                        .toString()
                                        .trim()),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (FPOController().initialized)
                if (Get.find<FPOController>().isNFTcreating.value)
                  const SizedBox(height: 500, child: BlockchainLoader())
            ]))
        : SingleChildScrollView(
            primary: true,
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom, top: 20),
            child: BottomSheet(
              onClosing: () => null,
              enableDrag: false,
              builder: (BuildContext context) => Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    height: 3,
                    width: 48,
                    decoration: BoxDecoration(
                      color: MLColors.blue,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Hero(
                    tag: "title",
                    transitionOnUserGestures: true,
                    child: Material(
                      color: Colors.transparent,
                      type: MaterialType.transparency,
                      child: Text(
                        widget.title.toString().trim(),
                        style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w700,
                            fontSize: 16),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: widget.content,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 30),
                    child: widget.subTitle,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: PrimaryButton(
                            customWidth: true,
                            onClick: () => widget.rejectButtonClick.call(),
                            paddingRight: 8,
                            paddingLeft: 24,
                            paddingTop: 5,
                            paddingBottom: 20,
                            text: widget.rejectButtonTitle.toString().trim(),
                            isPrimary: false),
                      ),
                      Expanded(
                        child: Hero(
                          tag: "LinkAccount",
                          transitionOnUserGestures: true,
                          child: Material(
                            color: Colors.transparent,
                            type: MaterialType.transparency,
                            child: PrimaryButton(
                                customWidth: true,
                                onClick: () => widget.acceptButtonClick.call(),
                                paddingRight: 24,
                                paddingLeft: 8,
                                paddingTop: 5,
                                paddingBottom: 20,
                                text:
                                    widget.acceptButtonTitle.toString().trim()),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
  }
}
