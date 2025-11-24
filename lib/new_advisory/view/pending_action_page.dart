import 'dart:async';
import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/new_advisory/controller/advisory_controller_farmer.dart';
import 'package:meerolink/new_advisory/model/advisory_summary.dart';
import 'package:meerolink/new_advisory/model/farmblock_list.dart';
import 'package:meerolink/new_advisory/view/advisory_details.dart';
import 'package:meerolink/new_advisory/widget/maptile.dart';
import 'package:meerolink/utils/Drawers/MLDrawer.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:meerolink/utils/Widget/loading.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';
import 'package:url_launcher/url_launcher.dart';

class PendingActionPage extends StatefulWidget {
  final String? farmerName;
  const PendingActionPage({super.key, this.farmerName});

  @override
  State<PendingActionPage> createState() => _PendingActionPageState();
}

class _PendingActionPageState extends State<PendingActionPage> {
  final _controller = Get.put(AdvisoryController());
  Completer<GoogleMapController> mapController = Completer();
  static const CameraPosition _kGoogle = CameraPosition(
    target: LatLng(19.0759837, 72.8776559),
    zoom: 16,
  );
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.farmerName.value = widget.farmerName ?? "";
      _controller.indexScreenInitValues();
      _controller.isFarmBlockLoading.value = true;
      _controller.getFarmBlockData();
    });

    super.initState();
  }

  @override
  void dispose() {
    _controller.isFarmBlockSelected.value = false;
    _controller.isScanningSelected.value = false;
    _controller.isViewAllSelected.value = true;
    _controller.selectedmultiSpectralDateAndType = null;
    _controller.multispectralList.clear();
    _controller.farmBlockList.clear();
    super.dispose();
  }

  TileOverlay? _tileOverlay;
  void _addTileOverlay(url) {
    final TileOverlay tileOverlay = TileOverlay(
        tileOverlayId: TileOverlayId('$url'),
        tileProvider: DebugTileProvider(url: url),
        transparency: 0.1,
        zIndex: 1);
    setState(() {
      _tileOverlay = tileOverlay;
    });
  }

  Set<Circle>? circles = {};

  Future<void> initMapData(BuildContext context) async {
    logger.d("InitMapData");
    if (_controller.cluster == null) {
      return;
    }

    for (var cluster in _controller.cluster!) {
      final markerIcon = await createTextMarker(cluster['label'].toString());

      if (cluster["clusterType"] == "Polygon") {
        final polygonCoordinates = cluster['coordinates'];
        final polygonPoints = polygonCoordinates.map<LatLng>((coordinate) {
          return LatLng(
            double.tryParse(coordinate['latitude'])!,
            double.tryParse(coordinate['longitude'])!,
          );
        }).toList();

        // Add polygon
        final Polygon polygon = Polygon(
          zIndex: 3,
          polygonId: PolygonId('polygon${cluster['label']}'),
          points: polygonPoints,
          strokeColor: kcircleColor,
          strokeWidth: 2,
          fillColor: Colors.transparent,
        );
        _controller.polygonData.add(polygon);

        // Calculate centroid of the polygon
        double centroidLat = 0;
        double centroidLng = 0;
        for (LatLng point in polygonPoints) {
          centroidLat += point.latitude;
          centroidLng += point.longitude;
        }
        centroidLat /= polygonPoints.length;
        centroidLng /= polygonPoints.length;
        final centroid = LatLng(centroidLat, centroidLng);

        // Add marker for the label
        final Marker labelMarker = Marker(
          zIndex: 4,
          markerId: MarkerId("Label${cluster['label']}"),
          position: centroid,
          icon: markerIcon,
          onTap: () {
            _showClusterDetails(context, cluster['label'], centroid);
          },
        );
        _controller.markers.add(labelMarker);
      } else if (cluster["clusterType"] == "Circle") {
        final center = LatLng(
          double.tryParse(cluster['latitude'])!,
          double.tryParse(cluster['longitude'])!,
        );

        // Create circle
        final radius = (double.tryParse(cluster['radius']) as double) * 100000;
        _controller.circles.add(
          Circle(
            circleId: CircleId("Label${cluster['label']}"),
            center: center,
            radius: radius,
            fillColor: Colors.black.withOpacity(0.0),
            strokeColor: kcircleColor,
            strokeWidth: 2,
            zIndex: 2,
          ),
        );

        // Add marker for Circle
        _controller.markers.add(
          Marker(
            onTap: () {
              _showClusterDetails(context, cluster['label'], center);
            },
            markerId:
                MarkerId("Label${cluster['label'] + cluster['latitude']}"),
            position: center,
            icon: markerIcon,
            zIndex: 4,
          ),
        );
      }
    }

    setState(() {});
  }

  void _openGoogleMaps(double latitude, double longitude) async {
    final Uri googleMapsUrl = Uri.parse(
        "https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude");

    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else {
      throw "Could not open Google Maps";
    }
  }

  void _showClusterDetails(BuildContext context, String label, LatLng center) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            "clusterDetails".tr,
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("${"label".tr}: $label"),
              Text("${'Latitude'.tr}: ${center.latitude}"),
              Text("${'longitude'.tr}: ${center.longitude}"),
            ],
          ),
          actions: [
            InkWell(
              onTap: () {
                _openGoogleMaps(center.latitude, center.longitude);
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'getDirections'.tr,
                  style: const TextStyle(
                      color: Colors.blue, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("close".tr),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    _controller.overlays = <TileOverlay>{
      if (_tileOverlay != null) _tileOverlay!,
    };
    return Scaffold(
        appBar: customAppBar(
          'pendingActions'.tr,
          // action: [
          //   Obx(() => _controller.isFarmBlockSelected.value
          //       ? Padding(
          //           padding: const EdgeInsets.all(10),
          //           child: IconButton(
          //             icon: const Icon(Icons.add),
          //             onPressed: () async {
          //               Get.to(() => const CreateTicket());
          //             },
          //           ))
          //       : const SizedBox()),
          // ],
        ),
        drawer: Drawer(
          child: MLDrawer(),
        ),
        body: Obx(
          () => _controller.isFarmBlockLoading.value
              ? const Center(
                  child: LoadingBox(),
                )
              : _controller.isFarmBlockLoadingError.value
                  ? const NoDataFound()
                  : SlidingUpPanel(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24.0),
                        topRight: Radius.circular(24.0),
                      ),
                      maxHeight:
                          _controller.isFarmBlockSelected.value ? 500 : 0,
                      minHeight: _controller.isFarmBlockSelected.value ? 60 : 0,
                      panel: _controller.farmblockAdvisoryLoading.value
                          ? const Center(
                              child: LoadingBox(),
                            )
                          : _controller.farmblockAdvisoryLoadingError.value
                              ? const NoDataFound()
                              : _controller.advisoryList.isEmpty
                                  ? Center(
                                      child: Label(label: 'noAdvisory'.tr),
                                    )
                                  : Container(
                                      decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(24.0),
                                            topRight: Radius.circular(24.0),
                                          )),
                                      child: Column(
                                        children: [
                                          const SizedBox(
                                            height: 15,
                                          ),
                                          Container(
                                            width: 100,
                                            height: 5,
                                            decoration: const BoxDecoration(
                                                borderRadius: BorderRadius.all(
                                                  Radius.circular(15),
                                                ),
                                                color: Colors.grey),
                                          ),
                                          const SizedBox(
                                            height: 15,
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                left: 10, top: 10, bottom: 10),
                                            child: Align(
                                                alignment: Alignment.centerLeft,
                                                child: Label(
                                                  label: 'advisories'.tr,
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w600,
                                                )),
                                          ),
                                          const SizedBox(
                                            height: 15,
                                          ),
                                          Expanded(
                                            child: ListView.separated(
                                              separatorBuilder:
                                                  (context, index) =>
                                                      const Divider(),
                                              shrinkWrap: true,
                                              itemBuilder: (context, index) =>
                                                  ListTile(
                                                      onTap: () => Get.to(() =>
                                                          AdvisoryDetailsScreen(
                                                              id: _controller
                                                                  .advisoryList[
                                                                      index]
                                                                  .id)),

                                                      //         ?.then(
                                                      //   (value) async {
                                                      //     await _controller
                                                      //         .getPendingAdvisoryData();
                                                      //   },
                                                      // ),
                                                      title: Column(
                                                        children: [
                                                          customeTextRow(
                                                              title:
                                                                  'ticketNo'.tr,
                                                              text: _controller
                                                                  .advisoryList[
                                                                      index]
                                                                  .ticketNo,
                                                              isLast: true),
                                                          customeTextRow(
                                                              title:
                                                                  'Status'.tr,
                                                              text: _controller
                                                                  .advisoryList[
                                                                      index]
                                                                  .status,
                                                              isLast: true),
                                                          customeTextRow(
                                                              title: 'Date'.tr,
                                                              text: _controller
                                                                  .advisoryList[
                                                                      index]
                                                                  .advisoryDateLang,
                                                              isLast: true),
                                                        ],
                                                      ),
                                                      trailing: Image.asset(
                                                          height: 30,
                                                          _controller.getMarkerImage(
                                                              status: _controller
                                                                  .advisoryList[
                                                                      index]
                                                                  .status))),
                                              itemCount: _controller
                                                  .advisoryList.length,
                                            ),
                                          )
                                        ],
                                      ),
                                      //Listview for advisory
                                    ),
                      collapsed: Container(
                        decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            // changing radius that we define above
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(24.0),
                              topRight: Radius.circular(24.0),
                            )),
                        // collapsed text
                        child: Center(
                            child: _controller.isFarmBlockSelected.value
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 100,
                                        height: 5,
                                        decoration: const BoxDecoration(
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(15),
                                            ),
                                            color: Colors.grey),
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      Label(label: 'swipeUp'.tr),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                    ],
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 100,
                                        height: 5,
                                        decoration: const BoxDecoration(
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(15),
                                            ),
                                            color: Colors.grey),
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      Label(label: 'selectFarmblock'.tr)
                                    ],
                                  )),
                      ),
                      body: Stack(
                        children: [
                          _controller.farmblockAdvisoryLoading.value
                              ? const Center(
                                  child: LoadingBox(),
                                )
                              : _controller.farmblockAdvisoryLoadingError.value
                                  ? const NoDataFound()
                                  : GoogleMap(
                                      markers:
                                          Set<Marker>.of(_controller.markers),
                                      circles:
                                          Set<Circle>.of(_controller.circles),
                                      zoomControlsEnabled: false,

                                      tileOverlays: _controller.overlays,
                                      initialCameraPosition: _kGoogle,
                                      // on below line we have given map type
                                      mapType: MapType.hybrid,
                                      // on below line we have enabled location
                                      myLocationEnabled: true,
                                      myLocationButtonEnabled: false,
                                      // on below line we have enabled compass location
                                      compassEnabled: true,
                                      // on below line we have added polygon
                                      polygons: _controller.polygonData,
                                      // displayed google map
                                      onMapCreated: (GoogleMapController
                                          controller) async {
                                        update() async {
                                          var region = await controller
                                              .getVisibleRegion();
                                          if (region.southwest.latitude ==
                                              0.0) {
                                            return false;
                                          }
                                          if (_controller.latLngBounds !=
                                              null) {
                                            CameraUpdate update =
                                                CameraUpdate.newLatLngBounds(
                                                    _controller.latLngBounds,
                                                    100);
                                            controller.moveCamera(update);
                                            return true;
                                          }
                                        }

                                        // Can set timer or do some error checking here to make sure it doesnt go on forever
                                        while (await update() == false) {
                                          update();
                                        }
                                      },
                                      onTap: (argument) {
                                        debugPrint(
                                            'tapped Location is $argument');
                                      },
                                    ),
                          if (_controller.selectedmultiSpectralDateAndType !=
                                  null &&
                              _controller.selectedmultiSpectralDateAndType
                                      .urlScale !=
                                  null)
                            Align(
                                alignment: Alignment.centerRight,
                                child: CachedNetworkImage(
                                  imageUrl: _controller
                                      .selectedmultiSpectralDateAndType
                                      .urlScale,
                                  height: 450,
                                )),
                          Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: FarmblockSelectWidget(
                                  onMultispectralChanged: (value) {
                                    _controller
                                            .selectedmultiSpectralDateAndType =
                                        value;
                                    _controller.circles.removeWhere((marker) {
                                      return marker.circleId.value
                                          .contains("Label");
                                    });
                                    _controller.markers.removeWhere((marker) {
                                      // Check if MarkerId contains the label in the ID
                                      return marker.markerId.value
                                          .contains("Label");
                                    });
                                    _controller.polygonData
                                        .removeWhere((polygone) {
                                      return polygone.polygonId.value
                                          .contains("polygon");
                                    });
                                    _controller.spectralImageUrl =
                                        value?.url ?? "";
                                    _controller.cluster = value!.cluster ?? [];
                                    _addTileOverlay(
                                        _controller.spectralImageUrl ?? "");
                                    initMapData(context);
                                    setState(() {
                                      log(value.url ?? "");
                                      log(_controller.spectralImageUrl ?? "");
                                    });
                                  },
                                  onSwitch: () => initMapData(context)))
                        ],
                      ),
                    ),
        ));
  }
}

class FarmblockSelectWidget extends StatefulWidget {
  final ValueChanged<Multispectral?> onMultispectralChanged;
  final VoidCallback? onSwitch;

  const FarmblockSelectWidget({
    super.key,
    required this.onMultispectralChanged,
    this.onSwitch,
  });

  @override
  State<FarmblockSelectWidget> createState() => _FarmblockSelectWidgetState();
}

class _FarmblockSelectWidgetState extends State<FarmblockSelectWidget> {
  final _controller = Get.find<AdvisoryController>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Obx(() => Container(
                padding: const EdgeInsets.all(10),
                // margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    // border: Border.all(color: MLColors.newAppBarColor),
                    borderRadius:
                        _controller.selectedmultiSpectralDateAndType == null
                            ? const BorderRadius.all(Radius.circular(10))
                            : const BorderRadius.only(
                                topLeft: Radius.circular(10),
                                topRight: Radius.circular(10),
                                bottomLeft: Radius.circular(10))),
                child: Column(
                  children: [
                    DropdownButtonFormField2(
                      isExpanded: true,
                      validator: (value) {
                        if (value == null) {
                          return 'selectFarmblock'.tr;
                        } else {
                          return null;
                        }
                      },
                      dropdownStyleData: DropdownStyleData(
                        maxHeight: 200,
                        //width: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      menuItemStyleData: const MenuItemStyleData(
                        height: 40,
                        padding: EdgeInsets.only(left: 14, right: 14),
                      ),
                      decoration: InputDecoration(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("selectFarmblock".tr),
                            redstar,
                          ],
                        ),
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        isDense: true,
                        hintStyle:
                            const TextStyle(color: Colors.black, fontSize: 14),
                        focusedErrorBorder: blueOutlineinputborder(),
                        errorBorder: blueOutlineinputborder(),
                        enabledBorder: blueOutlineinputborder(),
                        focusedBorder: blueOutlineinputborder(),
                        border: blueOutlineinputborder(),
                        disabledBorder: blueOutlineinputborder(),
                      ),
                      onChanged: (newValue) {
                        setState(() {
                          if (newValue != null) {
                            _controller.isViewAllSelected.value = true;
                            _controller.isFarmBlockSelected.value = true;
                            _controller.farmBlockId =
                                newValue.farmBlockId ?? '';
                            _controller.farmBlockName.value =
                                newValue.farmBlockName ?? '';
                            //Call new api

                            // print({
                            //   "farmblockCordinate":
                            //       newValue.farmBlockCoordinate,
                            //   "multispectral": newValue.multispectral
                            // });
                            _controller.getPendingAdvisoryData();
                          }
                        });
                      },
                      items: _controller.farmBlockList.map((value) {
                        FarmBlock farmBlock = value as FarmBlock;
                        return DropdownMenuItem(
                          value: farmBlock,
                          child: Text(farmBlock.farmBlockName ?? 'NA'),
                        );
                      }).toList(),
                    ),
                    if (_controller.multispectralList.isNotEmpty)
                      const SizedBox(
                        height: 10,
                      ),
                    if (_controller.multispectralList.isNotEmpty)
                      DropdownButtonFormField2(
                        value: _controller.selectedmultiSpectralDateAndType,
                        isExpanded: true,
                        dropdownStyleData: DropdownStyleData(
                          maxHeight: 200,
                          // width: 100,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        menuItemStyleData: const MenuItemStyleData(
                          height: 40,
                        ),
                        decoration: InputDecoration(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text("SelectScanning".tr),
                              // redstar,
                            ],
                          ),
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          isDense: true,
                          hintStyle: const TextStyle(
                              color: Colors.black, fontSize: 14),
                          focusedErrorBorder: blueOutlineinputborder(),
                          errorBorder: blueOutlineinputborder(),
                          enabledBorder: blueOutlineinputborder(),
                          focusedBorder: blueOutlineinputborder(),
                          border: blueOutlineinputborder(),
                          disabledBorder: blueOutlineinputborder(),
                        ),
                        onChanged: (value) {
                          _controller.selectedViewOption.value = '';
                          widget
                              .onMultispectralChanged(value as Multispectral?);
                          _controller.getPendingAdvisoryData(
                              mappedAdvisory: true,
                              msiMasterId: _controller
                                      .selectedmultiSpectralDateAndType
                                      .msiMasterId ??
                                  "",
                              msiType: _controller
                                      .selectedmultiSpectralDateAndType.type ??
                                  "",
                              viewMapped: _controller.selectedViewOption.value
                              // _controller.isViewAllSelected.value ? 0 : 1,
                              );
                          _controller.msiMasterId = value!.msiMasterId ?? '';
                          _controller.indicatorType = value.type ?? '';
                        },
                        items: _controller.multispectralList.map((value) {
                          Multispectral multispectral = value as Multispectral;
                          return DropdownMenuItem(
                            value: multispectral,
                            child: Text(
                              "${multispectral.scanDateLang ?? ''} - ${multispectral.type}",
                            ),
                          );
                        }).toList(),
                      ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(10)),
                      ),
                      child: _controller.selectedmultiSpectralDateAndType !=
                              null
                          ? Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Obx(
                                () => Row(
                                  // mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Radio<String>(
                                          value: '',
                                          splashRadius: 0,
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          groupValue: _controller
                                              .selectedViewOption.value,
                                          onChanged: (value) {
                                            _controller.selectedViewOption
                                                .value = value!;
                                            _controller.getPendingAdvisoryData(
                                              mappedAdvisory: true,
                                              msiMasterId: _controller
                                                      .selectedmultiSpectralDateAndType
                                                      .msiMasterId ??
                                                  "",
                                              msiType: _controller
                                                      .selectedmultiSpectralDateAndType
                                                      .type ??
                                                  "",
                                              viewMapped: '', // mapped
                                            );
                                            widget.onSwitch?.call();
                                          },
                                        ),
                                        Text(
                                          "withoutAdvisory".tr,
                                          style: const TextStyle(fontSize: 12),
                                          // fontWeight: FontWeight.w700,
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Radio<String>(
                                          value: 'all',
                                          splashRadius: 0,
                                          visualDensity: VisualDensity(
                                              horizontal:
                                                  VisualDensity.minimumDensity),
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          groupValue: _controller
                                              .selectedViewOption.value,
                                          onChanged: (value) async {
                                            _controller.selectedViewOption
                                                .value = value!;
                                            await _controller
                                                .getPendingAdvisoryData(
                                              mappedAdvisory: true,
                                              msiMasterId: _controller
                                                      .selectedmultiSpectralDateAndType
                                                      .msiMasterId ??
                                                  "",
                                              msiType: _controller
                                                      .selectedmultiSpectralDateAndType
                                                      .type ??
                                                  "",
                                              viewMapped: 0,
                                            );
                                            widget.onSwitch?.call();
                                          },
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              "viewAll".tr,
                                              style:
                                                  const TextStyle(fontSize: 12),
                                            ),
                                            Text(
                                              "(${_controller.selectedmultiSpectralDateAndType?.totalAdvisoryCount})",
                                              style: TextStyle(fontSize: 12),
                                              // fontWeight: FontWeight.w700,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Radio<String>(
                                          value: 'mapped',
                                          splashRadius: 0,
                                          visualDensity: VisualDensity(
                                              horizontal:
                                                  VisualDensity.minimumDensity),
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          groupValue: _controller
                                              .selectedViewOption.value,
                                          onChanged: (value) async {
                                            _controller.selectedViewOption
                                                .value = value!;
                                            await _controller
                                                .getPendingAdvisoryData(
                                              mappedAdvisory: true,
                                              msiMasterId: _controller
                                                      .selectedmultiSpectralDateAndType
                                                      .msiMasterId ??
                                                  "",
                                              msiType: _controller
                                                      .selectedmultiSpectralDateAndType
                                                      .type ??
                                                  "",
                                              viewMapped: 1,
                                            );
                                            widget.onSwitch?.call();
                                          },
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              "viewMapped".tr,
                                              style:
                                                  const TextStyle(fontSize: 12),
                                            ),
                                            Text(
                                              "(${_controller.selectedmultiSpectralDateAndType?.mappedAdvisoryCount})",
                                              style: TextStyle(fontSize: 12),
                                              // fontWeight: FontWeight.w700,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox(),
                    ),
                  ],
                ),
              )),
          // Container(
          //   decoration: BoxDecoration(
          //       color: Colors.grey.shade100,
          //       borderRadius:
          //           const BorderRadius.vertical(bottom: Radius.circular(10))),
          //   child: _controller.selectedmultiSpectralDateAndType != null
          //       ? Padding(
          //           padding: const EdgeInsets.symmetric(horizontal: 8.0),
          //           child: Row(
          //             mainAxisSize: MainAxisSize.min,
          //             children: [
          //               Label(
          //                 label: "viewMapped".tr,
          //                 // color: MLColors.whiteColor,
          //                 fontWeight: FontWeight.w700,
          //               ),
          //               CupertinoSwitch(
          //                 value: _controller.isViewAllSelected.value,
          //                 onChanged: (value) async {
          //                   _controller.isViewAllSelected.value = value;
          //                   await _controller.getPendingAdvisoryData(
          //                     mappedAdvisory: true,
          //                     msiMasterId: _controller
          //                             .selectedmultiSpectralDateAndType
          //                             .msiMasterId ??
          //                         "",
          //                     msiType: _controller
          //                             .selectedmultiSpectralDateAndType.type ??
          //                         "",
          //                     viewMapped: value ? 0 : 1,
          //                   );
          //                   widget.onSwitch?.call();
          //                 },
          //                 thumbColor: knewTextColor,
          //                 trackColor: const Color.fromRGBO(214, 227, 255, 1),
          //                 activeColor: const Color.fromRGBO(214, 227, 255, 1),
          //               ),
          //               Label(
          //                 label: "viewAll".tr,
          //                 fontWeight: FontWeight.w700,
          //               ),
          //             ],
          //           ),
          //         )
          //       : const SizedBox(),
          // ),

          // Container(
          //     decoration: BoxDecoration(
          //   color: Colors.grey.shade100,
          //   borderRadius:
          //       const BorderRadius.vertical(bottom: Radius.circular(10)),
          //   child: _controller.selectedmultiSpectralDateAndType != null
          //       ? Padding(
          //           padding: const EdgeInsets.symmetric(horizontal: 8.0),
          //           child: Row(
          //             mainAxisSize: MainAxisSize.min,
          //             children: [
          //               Label(
          //                 label: "viewMapped".tr,
          //                 fontWeight: FontWeight.w700,
          //               ),
          //               CupertinoSwitch(
          //                 value: _controller.isViewAllSelected.value,
          //                 onChanged: (value) async {
          //                   // First set to empty string to clear existing data
          //                   _controller.selectedViewOption.value = '';
          //                   await _controller.getPendingAdvisoryData(
          //                     mappedAdvisory: true,
          //                     msiMasterId: _controller
          //                             .selectedmultiSpectralDateAndType
          //                             .msiMasterId ??
          //                         "",
          //                     msiType: _controller
          //                             .selectedmultiSpectralDateAndType.type ??
          //                         "",
          //                     viewMapped: "", // This will clear markers
          //                   );

          //                   // Then set the new value and load appropriate data
          //                   _controller.isViewAllSelected.value = value;
          //                   _controller.selectedViewOption.value =
          //                       value ? 'all' : 'mapped';
          //                   await _controller.getPendingAdvisoryData(
          //                     mappedAdvisory: true,
          //                     msiMasterId: _controller
          //                             .selectedmultiSpectralDateAndType
          //                             .msiMasterId ??
          //                         "",
          //                     msiType: _controller
          //                             .selectedmultiSpectralDateAndType.type ??
          //                         "",
          //                     viewMapped: value ? 0 : 1,
          //                   );
          //                   widget.onSwitch?.call();
          //                 },
          //                 thumbColor: knewTextColor,
          //                 trackColor: const Color.fromRGBO(214, 227, 255, 1),
          //                 activeColor: const Color.fromRGBO(214, 227, 255, 1),
          //               ),
          //               Label(
          //                 label: "viewAll".tr,
          //                 fontWeight: FontWeight.w700,
          //               ),
          //             ],
          //           ),
          //         )
          //       : const SizedBox(),
          // ))
        ],
      ),
    );
  }
}
