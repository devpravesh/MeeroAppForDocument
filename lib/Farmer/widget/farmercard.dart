import 'package:meerolink/utils/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/farmer_controller.dart';

class farmerCard extends StatefulWidget {
  const farmerCard({
    super.key,
    required FarmerController controller,
  }) : _controller = controller;

  final FarmerController _controller;

  @override
  State<farmerCard> createState() => _farmerCardState();
}

class _farmerCardState extends State<farmerCard> {
  @override
  Widget build(BuildContext context) {
    return Obx(() => ListView.builder(
          // shrinkWrap: true,
          itemCount: widget._controller.farmerlist[0].farmer!.length + 1,
          itemBuilder: (context, index) {
            if (index >= widget._controller.farmerlist[0].farmer!.length) {
              if (widget._controller.isFarmersNextLoading.value) {
                return const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return const SizedBox();
            } else {
              return Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.green.shade200,
                      width: 0.2,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ListTile(
                    onTap: () {
                      Get.toNamed(Routes.farmerdetail,
                          parameters: ({
                            "farmerId": widget._controller.farmerlist[0]
                                .farmer![index].farmerId
                                .toString()
                          }));
                    },
                    leading: ClipOval(
                      child: CircleAvatar(
                        backgroundColor: Colors.transparent,
                        radius: 30,
                        child: Image.network(
                          widget._controller.farmerlist[0].farmer![index]
                              .filePath!,
                          fit: BoxFit.fill,
                          height: 100,
                          width: 100,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.person_2_outlined);
                          },
                        ),
                      ),
                    ),
                    title: Text(
                      "${widget._controller.farmerlist[0].farmer![index].salutation ?? ""} ${widget._controller.farmerlist[0].farmer![index].firstName ?? ""} ${widget._controller.farmerlist[0].farmer![index].middleName ?? ""} ${widget._controller.farmerlist[0].farmer![index].lastName ?? ""}",
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    subtitle: Row(
                      children: [
                        Icon(
                          Icons.call_outlined,
                          size: 20,
                          color: Colors.green.shade700,
                        ),
                        Text(
                            " ${widget._controller.farmerlist[0].farmer![index].mobile ?? ""} "),
                        Icon(
                          Icons.location_on_outlined,
                          size: 20,
                          color: Colors.green.shade700,
                        ),
                        Text(
                            " ${widget._controller.farmerlist[0].farmer![index].cityName ?? ""} "),
                      ],
                    ),
                  ),
                ),
              );
              // } else {
              //   return SizedBox();
            }
          },
        ));
  }
}
