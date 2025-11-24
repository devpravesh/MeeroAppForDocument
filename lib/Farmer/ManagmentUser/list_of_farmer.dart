import 'package:meerolink/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Dashboard/controller/dashboardcontroller.dart';
import '../../FPO/Farmer/farmerdetails.dart';
import '../../utils/Drawers/MLDrawer.dart';
import '../../utils/Widget/appbarbottomtext.dart';
import '../../utils/Widget/loading.dart';
import '../../utils/noDataFound.dart';
import 'services.dart';

class ListOfFarmers extends StatefulWidget {
  const ListOfFarmers({super.key});

  @override
  State<ListOfFarmers> createState() => _ListOfFarmersState();
}

class _ListOfFarmersState extends State<ListOfFarmers> {
  final DashboardController _controller = Get.find<DashboardController>();
  var selectedFPO;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: customAppBar("Farmers".tr),
      drawer: Drawer(
        child: MLDrawer(),
      ),
      body: Column(
        children: [
          const SizedBox(
            height: 20,
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SizedBox(
                child: DropdownButtonHideUnderline(
              child: DropdownButtonFormField(
                isExpanded: true,
                // value: farmerStatus,
                decoration: InputDecoration(
                    enabledBorder: blueOutlineinputborder(),
                    focusedBorder: blueOutlineinputborder(),
                    isDense: true,
                    hintStyle: const TextStyle(
                      color: Colors.black,
                    ),
                    hintText: "Select FPO".tr,
                    border: blueOutlineinputborder()),
                iconEnabledColor: Colors.black,
                style: const TextStyle(
                  color: Colors.black,
                ),
                items: _controller.profileresp[0].profile!.mappedFpo!
                    .where((value) => value.isFPOManagementUser == 1)
                    .map<DropdownMenuItem>((value) {
                  return DropdownMenuItem(
                    value: value,
                    child: Text(
                      value.companyName.toString(),
                    ),
                  );
                }).toList(),

                onChanged: (value) {
                  selectedFPO = value.companyId;
                  setState(() {});
                },
              ),
            )),
          ),
          AppBarBottomText(
            text: "Farmer Name".tr,
            text1: "Status".tr,
            height: 40,
            design: AppBarDesign.greenDesignwithTextRow,
          ),
          if (selectedFPO != null)
            FutureBuilder(
              future:
                  ManagmentUserServices().getfarmerList(companyId: selectedFPO),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LoadingBox();
                } else if (snapshot.connectionState == ConnectionState.done) {
                  if (snapshot.data == null) {
                    return NoDataFound(
                      errormsg: "Farmers Not Found".tr,
                    );
                  } else if (snapshot.hasError) {
                    return NoDataFound(
                      errormsg: snapshot.error.toString(),
                    );
                  } else if (snapshot.hasData) {
                    return RefreshIndicator(
                      onRefresh: () async {
                        await Future.delayed(const Duration(seconds: 2));
                        setState(() {});
                      },
                      child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: snapshot.data!.length,
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            if (snapshot.data!.isEmpty) {
                              return Center(
                                child: Text("No Data".tr),
                              );
                            } else {
                              return Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: ListTile(
                                  onTap: () {
                                    Get.to(() => FarmerDetailPageForFPO(),
                                            arguments: [
                                          snapshot.data![index].farmerId!,
                                          snapshot.data![index].recType,
                                          Get.find<DashboardController>()
                                              .companyId
                                        ])!
                                        .then((value) {
                                      setState(() {});
                                    });
                                  },
                                  tileColor: Colors.green[50],
                                  title: Text(
                                      "${snapshot.data![index].firstName!} ${snapshot.data![index].lastName!} (${snapshot.data![index].mobile ?? ""})"),
                                  trailing: Tooltip(
                                      message: snapshot.data![index].recType!,
                                      child: statusIcons(
                                          snapshot.data![index].recType!)),
                                ),
                              );
                            }
                          }),
                    );
                  }
                } else {
                  return Text("Something Went Wrong!!!".tr);
                }
                return const SizedBox();
              },
            )
          else
            Text("Please Select FPO".tr)
        ],
      ),
    );
  }

  Icon statusIcons(recType) {
    switch (recType) {
      case "Approved":
        return const Icon(
          Icons.check_box_outlined,
          color: Colors.green,
        );

      case "Rejected":
        return const Icon(
          Icons.cancel_presentation_rounded,
          color: Colors.red,
        );
      case "Pending for Admin Approval":
        return const Icon(
          Icons.edit_square,
          color: Colors.red,
        );
      case "Pending for FPO Approval":
        return const Icon(
          Icons.edit_square,
          color: Colors.green,
        );
      default:
        return const Icon(
          Icons.edit_square,
          color: Colors.green,
        );
    }
  }
}
