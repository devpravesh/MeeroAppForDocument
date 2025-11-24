import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:meerolink/Advisory/model/advisory_summary.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/new_advisory/widget/maptile.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../lib copy/Advisory/model/farmblock_list.dart';
import '../../../lib copy/Utils/Widget/loading.dart';
import '../../../lib copy/Utils/noDataFound.dart';
import '../../../lib/utils/colors.dart';
import '../../../lib/utils/constants.dart';
import '../controller/advisory_controller.dart';
import 'advisory_details.dart';

class AdvisoryIndexForAll extends StatefulWidget {
  final farmerId;
  final String status;
  final String? searchText;
  const AdvisoryIndexForAll({
    super.key,
    this.farmerId,
    required this.status,
    this.searchText,
  });

  @override
  State<AdvisoryIndexForAll> createState() => _AdvisoryIndexForAllState();
}

class _AdvisoryIndexForAllState extends State<AdvisoryIndexForAll> {
  final _controller = Get.put(AllAdvisoryController());
  Completer<GoogleMapController> mapController = Completer();

  static const CameraPosition _kGoogle = CameraPosition(
    target: LatLng(19.0759837, 72.8776559),
    zoom: 16,
  );

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.indexScreenInitValues();
      _controller.isFarmBlockLoading.value = true;
      _controller.getFarmBlockData(widget.farmerId,
          fromAllAdvisory: true,
          status: widget.status,
          search: widget.searchText);
    });
    super.initState();
  }

  @override
  void dispose() {
    _controller.isFarmBlockSelected.value = false;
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
    );
    setState(() {
      _tileOverlay = tileOverlay;
    });
  }

  Future<void> initMapData(BuildContext context) async {
    logger.d("Init Map Data");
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
          title: Text("clusterDetails".tr),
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
              onTap: () => _openGoogleMaps(center.latitude, center.longitude),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text('getDirections'.tr),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("close".tr),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Set<TileOverlay> overlays = <TileOverlay>{
      if (_tileOverlay != null) _tileOverlay!,
    };

    return Scaffold(
      appBar: customAppBar('advisory'.tr),
      body: Obx(() {
        if (_controller.isFarmBlockLoading.value) {
          return const Center(child: LoadingBox());
        } else if (_controller.isFarmBlockLoadingError.value) {
          return const NoDataFound();
        } else {
          return SlidingUpPanel(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24.0),
              topRight: Radius.circular(24.0),
            ),
            maxHeight: _controller.isFarmBlockSelected.value ? 500 : 0,
            minHeight: _controller.isFarmBlockSelected.value ? 60 : 0,
            panel: _buildPanel(),
            collapsed: _buildCollapsedPanel(),
            body: Stack(
              children: [
                _buildMap(overlays),
                if (_controller.selectedmultiSpectralDateAndType != null &&
                    _controller.selectedmultiSpectralDateAndType.urlScale !=
                        null)
                  Align(
                      alignment: Alignment.centerRight,
                      child: CachedNetworkImage(
                        imageUrl: _controller
                            .selectedmultiSpectralDateAndType.urlScale,
                        height: 450,
                      )),
                Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: FarmblockSelectWidget(
                        status: widget.status,
                        onMultispectralChanged: (Multispectral? value) {
                          // logger.d(_controller.cluster);
                          // logger.d(value?.cluster);
                          _controller.selectedmultiSpectralDateAndType = value;
                          _controller.circles.removeWhere((circle) {
                            return circle.circleId.value.contains("Label");
                          });
                          _controller.markers.removeWhere((marker) {
                            // Check if MarkerId contains the label in the ID
                            return marker.markerId.value.contains("Label");
                          });
                          _controller.polygonData.removeWhere((polygone) {
                            return polygone.polygonId.value.contains("polygon");
                          });
                          _controller.spectralImageUrl = value?.url ?? "";
                          _controller.cluster = value!.cluster ?? [];
                          _addTileOverlay(_controller.spectralImageUrl ?? "");
                          initMapData(context);
                          setState(() {
                            // log(value.url ?? "");
                            // log(_controller.spectralImageUrl ?? "");
                          });
                        },
                        onSwitch: () {
                          initMapData(context);
                        })),
              ],
            ),
          );
        }
      }),
    );
  }

  Widget _buildPanel() {
    if (_controller.farmblockAdvisoryLoading.value) {
      return const Center(child: LoadingBox());
    } else if (_controller.farmblockAdvisoryLoadingError.value) {
      return const NoDataFound();
    } else if (_controller.advisoryList.isEmpty) {
      return Center(child: Label(label: 'noAdvisory'.tr));
    } else {
      return Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24.0),
            topRight: Radius.circular(24.0),
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 15),
            Container(
              width: 100,
              height: 5,
              decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(15)),
                  color: Colors.grey),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.only(left: 10, top: 10, bottom: 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Label(
                  label: 'advisories'.tr,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 15),
            Expanded(
              child: ListView.separated(
                separatorBuilder: (context, index) => const Divider(),
                shrinkWrap: true,
                itemBuilder: (context, index) => ListTile(
                  onTap: () => Get.to(AdvisoryDetailsScreen(
                    id: _controller.advisoryList[index].id,
                    updateStatus: false,
                  )),
                  title: Column(
                    children: [
                      customeTextRow(
                        title: "ticketNo".tr,
                        isLast: true,
                        text: _controller.advisoryList[index].ticketNo ?? "",
                      ),
                      customeTextRow(
                        title: "Status".tr,
                        isLast: true,
                        text: _controller.advisoryList[index].status
                            .toString()
                            .tr,
                      ),
                      customeTextRow(
                        title: "Date".tr,
                        isLast: true,
                        text: _controller.advisoryList[index].advisoryDateLang,
                      ),
                    ],
                  ),
                  trailing: Image.asset(
                    height: 30,
                    _controller.getMarkerImage(
                        status: _controller.advisoryList[index].status),
                  ),
                ),
                itemCount: _controller.advisoryList.length,
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildCollapsedPanel() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24.0),
          topRight: Radius.circular(24.0),
        ),
      ),
      child: Center(
        child: _controller.isFarmBlockSelected.value
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 100,
                    height: 5,
                    decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                        color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Label(label: 'swipeUp'.tr),
                  const SizedBox(height: 10),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 100,
                    height: 5,
                    decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                        color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Label(label: 'selectFarmblock'.tr),
                ],
              ),
      ),
    );
  }

  Widget _buildMap(Set<TileOverlay> overlays) {
    if (_controller.farmblockAdvisoryLoading.value) {
      return const Center(child: LoadingBox());
    } else if (_controller.farmblockAdvisoryLoadingError.value) {
      return const NoDataFound();
    } else {
      return GoogleMap(
        tileOverlays: _controller.overlays,
        markers: Set<Marker>.of(_controller.markers),
        circles: Set<Circle>.of(_controller.circles),
        zoomControlsEnabled: false,
        initialCameraPosition: _kGoogle,
        mapType: MapType.hybrid,
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        compassEnabled: true,
        polygons: _controller.polygonData,
        onMapCreated: (GoogleMapController controller) async {
          update() async {
            var region = await controller.getVisibleRegion();
            if (region.southwest.latitude == 0.0) return false;
            if (_controller.latLngBounds != null) {
              CameraUpdate update =
                  CameraUpdate.newLatLngBounds(_controller.latLngBounds, 100);
              controller.moveCamera(update);
              return true;
            }
            return false;
          }

          while (await update() == false) {
            update();
          }
        },
        onTap: (argument) => debugPrint('tapped Location is $argument'),
      );
    }
  }
}

class FarmblockSelectWidget extends StatefulWidget {
  final ValueChanged<Multispectral?> onMultispectralChanged;
  final VoidCallback? onSwitch;
  final String status;

  const FarmblockSelectWidget({
    super.key,
    required this.onMultispectralChanged,
    required this.status,
    this.onSwitch,
  });

  @override
  State<FarmblockSelectWidget> createState() => _FarmblockSelectWidgetState();
}

class _FarmblockSelectWidgetState extends State<FarmblockSelectWidget> {
  final _controller = Get.find<AllAdvisoryController>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Obx(() => Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius:
                      _controller.selectedmultiSpectralDateAndType == null
                          ? const BorderRadius.all(Radius.circular(10))
                          : const BorderRadius.only(
                              topLeft: Radius.circular(10),
                              topRight: Radius.circular(10),
                            ),
                ),
                child: Column(
                  children: [
                    DropdownButtonFormField2<FarmBlock>(
                      isExpanded: true,
                      validator: (value) =>
                          value == null ? 'selectFarmblock'.tr : null,
                      dropdownStyleData: DropdownStyleData(
                        maxHeight: 200,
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
                      onChanged: (FarmBlock? newValue) async {
                        if (newValue != null) {
                          _controller.selectedFarmBlock.value = newValue;
                          _controller.isFarmBlockSelected.value = true;
                          _controller.farmBlockId = newValue.farmBlockId ?? '';
                          _controller.selectedViewOption.value = '';
                          await _controller.getAdvisoryData(
                            true,
                            status: widget.status,
                            search: _controller.searchController.text,
                          );
                        }
                      },
                      items: _controller.farmBlockList.map((value) {
                        FarmBlock farmBlock = value as FarmBlock;
                        return DropdownMenuItem<FarmBlock>(
                          value: farmBlock,
                          child: Text(farmBlock.farmBlockName ?? 'NA'),
                        );
                      }).toList(),
                    ),
                    if (_controller.multispectralList.isNotEmpty)
                      const SizedBox(height: 10),
                    if (_controller.multispectralList.isNotEmpty)
                      DropdownButtonFormField2<Multispectral>(
                        value: _controller.selectedmultiSpectralDateAndType,
                        isExpanded: true,
                        dropdownStyleData: DropdownStyleData(
                          maxHeight: 200,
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
                        onChanged: (value) async {
                          _controller.selectedViewOption.value = '';
                          // Cast the Object? value to Multispectral?
                          widget.onMultispectralChanged(value);
                          await _controller.getAdvisoryData(
                            true,
                            mappedAdvisory: true,
                            msiMasterId: _controller
                                    .selectedmultiSpectralDateAndType
                                    .msiMasterId ??
                                "",
                            msiType: _controller
                                    .selectedmultiSpectralDateAndType.type ??
                                "",
                            viewMapped: _controller.selectedViewOption.value,
                            // _controller.isViewAllSelected.value ? 0 : 1,
                          );
                        },
                        items: _controller.multispectralList.map((value) {
                          Multispectral multispectral = value as Multispectral;
                          return DropdownMenuItem<Multispectral>(
                            value: multispectral,
                            child: Text(
                              "${multispectral.scanDateLang ?? ''} - ${multispectral.type}",
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              )),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(10)),
            ),
            child: _controller.selectedmultiSpectralDateAndType != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Obx(
                      () => Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Radio<String>(
                                value: '',
                                splashRadius: 0,
                                visualDensity: VisualDensity(
                                    horizontal: VisualDensity.minimumDensity),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                groupValue:
                                    _controller.selectedViewOption.value,
                                onChanged: (value) async {
                                  _controller.selectedViewOption.value = value!;
                                  await _controller.getAdvisoryData(
                                    true,
                                    mappedAdvisory: true,
                                    msiMasterId: _controller
                                            .selectedmultiSpectralDateAndType
                                            ?.msiMasterId ??
                                        "",
                                    msiType: _controller
                                            .selectedmultiSpectralDateAndType
                                            ?.type ??
                                        "",
                                    viewMapped: '',
                                    search: _controller.searchController.text,
                                    status: widget.status,
                                  );
                                  widget.onSwitch?.call();
                                },
                              ),
                              Text(
                                "withoutAdvisory".tr,
                                style: const TextStyle(fontSize: 12),
                              )
                            ],
                          ),
                          Row(
                            children: [
                              Radio<String>(
                                value: 'all',
                                splashRadius: 0,
                                visualDensity: VisualDensity(
                                    horizontal: VisualDensity.minimumDensity),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                groupValue:
                                    _controller.selectedViewOption.value,
                                onChanged: (value) async {
                                  _controller.selectedViewOption.value = value!;
                                  await _controller.getAdvisoryData(
                                    true,
                                    mappedAdvisory: true,
                                    msiMasterId: _controller
                                            .selectedmultiSpectralDateAndType
                                            ?.msiMasterId ??
                                        "",
                                    msiType: _controller
                                            .selectedmultiSpectralDateAndType
                                            ?.type ??
                                        "",
                                    viewMapped: 0,
                                    search: _controller.searchController.text,
                                    status: widget.status,
                                  );
                                  widget.onSwitch?.call();
                                },
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "viewAll".tr,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  Text(
                                    "(${_controller.selectedmultiSpectralDateAndType?.totalAdvisoryCount ?? 0})",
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
                                    horizontal: VisualDensity.minimumDensity),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                groupValue:
                                    _controller.selectedViewOption.value,
                                onChanged: (value) async {
                                  _controller.selectedViewOption.value = value!;
                                  await _controller.getAdvisoryData(
                                    true,
                                    mappedAdvisory: true,
                                    msiMasterId: _controller
                                            .selectedmultiSpectralDateAndType
                                            ?.msiMasterId ??
                                        "",
                                    msiType: _controller
                                            .selectedmultiSpectralDateAndType
                                            ?.type ??
                                        "",
                                    viewMapped: 1,
                                    search: _controller.searchController.text,
                                    status: widget.status,
                                  );
                                  widget.onSwitch?.call();
                                },
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "viewMapped".tr,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  Text(
                                    "(${_controller.selectedmultiSpectralDateAndType?.mappedAdvisoryCount ?? 0})",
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
    );
  }
}
