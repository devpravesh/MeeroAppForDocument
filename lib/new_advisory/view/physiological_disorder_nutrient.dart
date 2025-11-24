import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/new_advisory/controller/advisory_controller_farmer.dart';
import 'package:meerolink/new_advisory/model/level_model.dart';
import 'package:meerolink/new_advisory/model/physiological_disorder_model.dart';
import 'package:meerolink/new_advisory/model/soil_nutrient_model.dart';
import 'package:meerolink/widgets/custom_widgets.dart';

class PhysiologicalDisorderNutrientDropDown extends StatefulWidget {
  final AdvisoryController controller;

  const PhysiologicalDisorderNutrientDropDown({
    super.key,
    required this.controller,
  });

  @override
  State<PhysiologicalDisorderNutrientDropDown> createState() =>
      _PhysiologicalDisorderNutrientDropDownState();
}

class _PhysiologicalDisorderNutrientDropDownState
    extends State<PhysiologicalDisorderNutrientDropDown> {
  bool? hasPhysiologicalDisorder;
  bool? hasNutrientDeficiency;

  LevelModel? selectedLevelModel;
  LevelModel? selectedLevelModelForNutrient;
  bool physiologicalDisorderError = false;
  bool soilNutrientError = false;

  AdvisoryController get _controller => widget.controller;
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _controller.physiologicalDisorderPresentList.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.bottomLeft,
          child: requiredField('Have any Physiological Disorder?'.tr),
        ),
        const SizedBox(height: 8),

        // Radio Buttons for Yes/No Selection
        Row(
          children: [
            Radio<bool>(
              value: true,
              groupValue: hasPhysiologicalDisorder,
              onChanged: (value) {
                setState(() {
                  hasPhysiologicalDisorder = value!;
                  widget.controller.hasPhysiologicalDisorder =
                      value; // update controller
                });
              },
            ),
            Text("Yes".tr),
            const SizedBox(width: 20),
            Radio<bool>(
              value: false,
              groupValue: hasPhysiologicalDisorder,
              onChanged: (value) {
                setState(() {
                  hasPhysiologicalDisorder = value!;
                  widget.controller.hasPhysiologicalDisorder =
                      value; // update controller
                });
              },
            ),
            Text("No".tr),
          ],
        ),
        if (hasPhysiologicalDisorder == true) ...[
          const SizedBox(height: 8),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.black.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                            flex: 2,
                            child:
                                DropdownButtonFormField<PhysiologicalDisorder>(
                              initialValue: _controller.selectedDisorder,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: "SelectDisorder".tr,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              // isDense: true,
                              items: _controller.physiologicalDisorder
                                  .map((value) {
                                return DropdownMenuItem<PhysiologicalDisorder>(
                                  value: value,
                                  child: Text(
                                    value.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _controller.selectedDisorder = value;
                                });
                              },
                            )),
                        const SizedBox(width: 10),

                        // Dropdown for Level - Modified to use API data
                        Expanded(
                          flex: 1,
                          child: DropdownButtonFormField<LevelModel>(
                            value: selectedLevelModel,
                            decoration: InputDecoration(
                              labelText: "level".tr,
                              // hintText: 'Level',
                              hintStyle: const TextStyle(fontSize: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            items: _controller.levelList.map((level) {
                              return DropdownMenuItem<LevelModel>(
                                value: level,
                                child: Text(
                                  level.levelName ?? '',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedLevelModel = value;
                              });
                            },
                            isExpanded: true,
                          ),
                        ),
                        SizedBox(
                          width: 10,
                        ),

                        // Add button
                        InkWell(
                          onTap: () {
                            if ((_controller.physiologicalDisorder.isNotEmpty &&
                                        _controller.selectedDisorder != null ||
                                    _controller
                                        .physiologicalDisorder.isEmpty) &&
                                selectedLevelModel != null) {
                              setState(() {
                                _controller.physiologicalDisorderPresentList
                                    .add({
                                  "name": _controller.selectedDisorder!.title,
                                  "level": selectedLevelModel!.levelName ?? '',
                                  "levelId":
                                      '${selectedLevelModel!.levelId}', // Store level ID instead of name
                                  "physiologicalDisordersId": _controller
                                      .selectedDisorder!.id
                                      .toString()
                                });

                                // Reset fields after adding
                                if (_controller
                                    .physiologicalDisorder.isNotEmpty) {
                                  _controller.selectedDisorder = null;
                                }
                                selectedLevelModel = null;
                                physiologicalDisorderError = false;
                              });
                            } else {
                              setState(() {
                                physiologicalDisorderError = true;
                              });
                            }
                          },
                          child: const Icon(
                            Icons.add,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),

                    // Error message if required fields are empty
                    if (physiologicalDisorderError)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          'PleaseSelectDisorderLevel'.tr,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    const SizedBox(
                      height: 20,
                    ),

                    if (_controller.physiologicalDisorderPresentList.isNotEmpty)
                      const SizedBox(height: 20),

                    if (_controller.physiologicalDisorderPresentList.isNotEmpty)
                      Label(label: "SelectedDisorders".tr),
                    if (_controller.physiologicalDisorderPresentList.isNotEmpty)
                      const SizedBox(height: 10),

                    // List of selected Disorders
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount:
                          _controller.physiologicalDisorderPresentList.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 0, horizontal: 0),
                          title: Text(_controller
                                  .physiologicalDisorderPresentList[index]
                              ["name"]!),
                          subtitle: Text(
                              "${"level".tr}: ${_controller.physiologicalDisorderPresentList[index]["level"]!.tr}"),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                _controller.physiologicalDisorderPresentList
                                    .removeAt(index);
                              });
                            },
                          ),
                        );
                      },
                    ),

                    // Error if hasphysiologicalDisorder is true but no disorder added
                    if (_controller.hasPhysiologicalDisorder == true &&
                        _controller.physiologicalDisorderPresentList.isEmpty)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(top: 5),
                          child: Text(
                            'PleaseAddLeastOneDisorder'.tr,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ],
        Align(
          alignment: Alignment.bottomLeft,
          child: requiredField('Have any Soil Nutrient Deficiency ?'.tr),
        ),
        const SizedBox(height: 8),

        // Radio Buttons for Yes/No Selection
        Row(
          children: [
            Radio<bool>(
              value: true,
              groupValue: hasNutrientDeficiency,
              onChanged: (value) {
                setState(() {
                  hasNutrientDeficiency = value!;
                  widget.controller.hasSoilNutrientDeficiency =
                      value; // update controller
                });
              },
            ),
            Text("Yes".tr),
            const SizedBox(width: 20),
            Radio<bool>(
              value: false,
              groupValue: hasNutrientDeficiency,
              onChanged: (value) {
                setState(() {
                  hasNutrientDeficiency = value!;
                  widget.controller.hasSoilNutrientDeficiency =
                      value; // update controller
                });
              },
            ),
            Text("No".tr),
          ],
        ),
        if (hasNutrientDeficiency == true) ...[
          const SizedBox(height: 8),
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.black.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<SoilNutrientModel>(
                              initialValue: _controller.selectedSoilNutrient,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: "SelectedNutrientDefeciencies".tr,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              // isDense: true,
                              items: _controller.soilNutrientData.map((value) {
                                return DropdownMenuItem<SoilNutrientModel>(
                                  value: value,
                                  child: Text(
                                    value.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _controller.selectedSoilNutrient = value;
                                });
                              },
                            )),
                        const SizedBox(width: 10),

                        // Dropdown for Level - Modified to use API data
                        Expanded(
                          flex: 1,
                          child: DropdownButtonFormField<LevelModel>(
                            value: selectedLevelModelForNutrient,
                            decoration: InputDecoration(
                              labelText: "level".tr,
                              // hintText: 'Level',
                              hintStyle: const TextStyle(fontSize: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            items: _controller.levelList.map((level) {
                              return DropdownMenuItem<LevelModel>(
                                value: level,
                                child: Text(
                                  level.levelName ?? '',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedLevelModelForNutrient = value;
                              });
                            },
                            isExpanded: true,
                          ),
                        ),
                        SizedBox(
                          width: 10,
                        ),

                        // Add button
                        InkWell(
                          onTap: () {
                            if ((_controller.physiologicalDisorder.isNotEmpty &&
                                        _controller.selectedSoilNutrient !=
                                            null ||
                                    _controller
                                        .physiologicalDisorder.isEmpty) &&
                                selectedLevelModelForNutrient != null) {
                              setState(() {
                                _controller.soilNutrienPresenttList.add({
                                  "name":
                                      _controller.selectedSoilNutrient!.title,
                                  "level": selectedLevelModelForNutrient!
                                          .levelName ??
                                      '',
                                  "levelId":
                                      '${selectedLevelModelForNutrient!.levelId}', // Store level ID instead of name
                                  "nutrientDeficiencyId": _controller
                                      .selectedSoilNutrient!.id
                                      .toString()
                                });

                                // Reset fields after adding
                                if (_controller.soilNutrientData.isNotEmpty) {
                                  _controller.selectedSoilNutrient = null;
                                }
                                selectedLevelModelForNutrient = null;
                                soilNutrientError = false;
                              });
                            } else {
                              setState(() {
                                soilNutrientError = true;
                              });
                            }
                          },
                          child: const Icon(
                            Icons.add,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),

                    // Error message if required fields are empty
                    if (soilNutrientError)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          'PleaseSelectNutrientDeficiencyLevel'.tr,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    const SizedBox(
                      height: 20,
                    ),

                    if (_controller.soilNutrienPresenttList.isNotEmpty)
                      const SizedBox(height: 20),

                    if (_controller.soilNutrienPresenttList.isNotEmpty)
                      Label(label: "SelectedNutrientDeficiency".tr),
                    if (_controller.soilNutrienPresenttList.isNotEmpty)
                      const SizedBox(height: 10),

                    // List of selected diseases
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _controller.soilNutrienPresenttList.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 0, horizontal: 0),
                          title: Text(_controller.soilNutrienPresenttList[index]
                              ["name"]!),
                          subtitle: Text(
                              "${"level".tr}: ${_controller.soilNutrienPresenttList[index]["level"]!.tr}"),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                _controller.soilNutrienPresenttList
                                    .removeAt(index);
                              });
                            },
                          ),
                        );
                      },
                    ),

                    // Error if hasDisease is true but no disease added
                    if (_controller.hasSoilNutrientDeficiency == true &&
                        _controller.soilNutrienPresenttList.isEmpty)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(top: 5),
                          child: Text(
                            'PleaseAddLeastOneNutrientDeficiency'.tr,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ],
      ],
    );
  }
}
