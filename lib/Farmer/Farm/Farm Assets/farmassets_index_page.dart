import 'package:meerolink/Farmer/Farm/Farm%20Assets/Model/farmassets_model.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../utils/Widget/appbarbottomtext.dart';
import '../../../utils/Widget/loading.dart';
import '../../../utils/Widget/tooltipwidget.dart';
import '../../../utils/noDataFound.dart';
import '../../services/farm_services.dart';

class FarmAssetsIndexPage extends StatefulWidget {
  const FarmAssetsIndexPage({super.key});

  @override
  State<FarmAssetsIndexPage> createState() => _FarmAssetsIndexPageState();
}

class _FarmAssetsIndexPageState extends State<FarmAssetsIndexPage> {
  @override
  void initState() {
    super.initState();
    getFarmAssets();
  }

  FarmAssetsModel? farmAssetsList;
  RxBool isLoading = true.obs;
  getFarmAssets() async {
    isLoading(true);
    farmAssetsList = await FarmServices().getFarmAssetList();
    isLoading(false);
  }

  final key = GlobalKey<FormState>();
  var selectedAssetId;
  final TextEditingController _qty = TextEditingController();
  @override
  Widget build(BuildContext context) {
    _qty.clear();
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
          appBar: customAppBar("farmassets".tr),
          body: Obx(
            () => isLoading.value
                ? const LoadingBox()
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        AppBarBottomText(
                          text: "farmassets".tr,
                          height: 40,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Form(
                            key: key,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const SizedBox(
                                  height: 10,
                                ),
                                SizedBox(
                                    child: DropdownButtonHideUnderline(
                                  child: DropdownButtonFormField(
                                    validator: (value) {
                                      if (value == null) {
                                        return "PleaseSelectAssets".tr;
                                      } else {
                                        return null;
                                      }
                                    },
                                    decoration: InputDecoration(
                                        isDense: true,
                                        hintStyle: const TextStyle(
                                          color: Colors.black,
                                        ),
                                        labelText: "SelectAssets".tr,
                                        floatingLabelBehavior:
                                            FloatingLabelBehavior.always,
                                        border: blueOutlineinputborder()),
                                    iconEnabledColor: Colors.black,
                                    style: const TextStyle(
                                      color: Colors.black,
                                    ),
                                    items: farmAssetsList!.data!
                                        .map<DropdownMenuItem>((value) {
                                      return DropdownMenuItem(
                                        value: value,
                                        child: Text(
                                          value.farmAssetsName.toString(),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      selectedAssetId = value.farmAssetsId;
                                    },
                                  ),
                                )),
                                const SizedBox(
                                  height: 15,
                                ),
                                TextFormField(
                                  onChanged: (value) {},
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return "Please enter quantity".tr;
                                    } else if (value.endsWith('.')) {
                                      return "valueCannotEndWithDecimal".tr;
                                    } else {
                                      return null;
                                    }
                                  },
                                  controller: _qty,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp(r'^\d+\.?\d{0,3}')),
                                  ],
                                  decoration: InputDecoration(
                                      suffixIcon: toolTipsForNumber,
                                      floatingLabelBehavior:
                                          FloatingLabelBehavior.always,
                                      isDense: true,
                                      hintStyle: const TextStyle(
                                        color: Colors.black,
                                      ),
                                      labelText: "enterquantity".tr,
                                      border: blueOutlineinputborder()),
                                ),
                                const SizedBox(
                                  height: 15,
                                ),
                                SizedBox(
                                  width: 100,
                                  child: FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                        shape: const RoundedRectangleBorder(
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(10))),
                                        padding: const EdgeInsets.all(10),
                                        backgroundColor:
                                            MLColors.newAppBarColor),
                                    icon: const Icon(CupertinoIcons.add),
                                    onPressed: () async {
                                      if (key.currentState!.validate()) {
                                        isLoading(true);
                                        await FarmServices()
                                            .storeFarmerFarmAsset(
                                                selectedAssetId, _qty.text);
                                        isLoading(false);
                                        setState(() {});
                                      }
                                    },
                                    label: Text("Add".tr),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        AppBarBottomText(
                          text: "ListOfAssets".tr,
                          height: 40,
                        ),
                        FutureBuilder(
                          future: FarmServices().getFarmerFarmAssets(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const LoadingBox();
                            } else if (snapshot.connectionState ==
                                ConnectionState.done) {
                              if (snapshot.hasError) {
                                return NoDataFound(
                                  errormsg: snapshot.error.toString(),
                                );
                              } else if (snapshot.hasData) {
                                if (snapshot.data!['status'] != "success") {
                                  return NoDataFound(
                                      errormsg: snapshot.data!['msg'] ?? "");
                                } else {
                                  var snaps = snapshot.data!['data'];
                                  return ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: snaps.length,
                                    itemBuilder: (context, index) {
                                      var snap = snaps[index];
                                      return ListTile(
                                        title: Text(
                                          snap['farmAssetsName'].toString(),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        subtitle: Text("Quantity @qty".trParams(
                                            {"qty": "${snap['quantity']}"})),
                                        trailing: IconButton(
                                            color: Colors.red,
                                            onPressed: () async {
                                              await FarmServices()
                                                  .deleteFarmerFarmAsset(
                                                      snap['id']);
                                              setState(() {});
                                            },
                                            icon: const Icon(
                                                CupertinoIcons.delete)),
                                      );
                                    },
                                  );
                                }
                              } else {
                                return Text("Something Went Wrong!!!".tr);
                              }
                            } else {
                              return Text("Something Went Wrong!!!".tr);
                            }
                          },
                        )
                      ],
                    ),
                  ),
          )),
    );
  }
}
