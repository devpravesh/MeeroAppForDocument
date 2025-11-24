import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:meerolink/Advisory/model/advisory_summary.dart';
import 'package:meerolink/new_advisory/widget/maptile.dart';
import 'package:meerolink/utils/Widget/custom_row.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../lib/FPO/widgets/label.dart';
import '../../../lib copy/Utils/Widget/loading.dart';
import '../../../lib copy/Utils/noDataFound.dart';
import '../../../lib/utils/colors.dart';
import '../../../lib/utils/constants.dart';
import '../controller/advisory_controller.dart';
import 'advisory_details.dart';

class AdvisoryIndex extends StatefulWidget {
  const AdvisoryIndex({super.key});

  @override
  State<AdvisoryIndex> createState() => _AdvisoryIndexState();
}

class _AdvisoryIndexState extends State<AdvisoryIndex> {
  final _controller = Get.find<AllAdvisoryController>();
  Completer<GoogleMapController> mapController = Completer();

  static const CameraPosition _kGoogle = CameraPosition(
    target: LatLng(19.0759837, 72.8776559),
    //LatLng(37.425680394799095, -122.08325748858216),
    zoom: 16,
  );

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.indexScreenInitValues();
      _controller.getAdvisoryData(false);
      // _controller.getFarmBlockData();
    });
    super.initState();
  }

  @override
  void dispose() {
    _controller.isFarmBlockSelected.value = false;
    super.dispose();
  }

  TileOverlay? _tileOverlay;
  void _addTileOverlay(url) {
    final TileOverlay tileOverlay = TileOverlay(
      tileOverlayId: TileOverlayId('$url'),
      tileProvider: DebugTileProvider(url: url),
      transparency: 0.1,
      zIndex: 1,
    );
    setState(() {
      _tileOverlay = tileOverlay;
    });
  }

  Set<Circle>? circles = {};

  Future<void> initMapData(BuildContext context) async {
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
    final Set<TileOverlay> overlays = <TileOverlay>{
      if (_tileOverlay != null) _tileOverlay!,
    };
    return Scaffold(
        appBar: customAppBar(
          'advisory'.tr,
        ),
        body: Obx(
          () => SlidingUpPanel(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24.0),
              topRight: Radius.circular(24.0),
            ),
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
                                // changing radius that we define above
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(24.0),
                                  topRight: Radius.circular(24.0),
                                )),
                            child: Container(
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
                                    separatorBuilder: (context, index) =>
                                        const Divider(),
                                    shrinkWrap: true,
                                    itemBuilder: (context, index) => ListTile(
                                        onTap: () =>
                                            Get.to(AdvisoryDetailsScreen(
                                              id: _controller
                                                  .advisoryList[index].id,
                                              updateStatus: true,
                                            ))!
                                                .then((value) {
                                              _controller.initFormData();
                                              _controller
                                                  .getAdvisoryData(false);
                                            }),
                                        title: Column(
                                          children: [
                                            customeTextRow(
                                              title: "ticketNo".tr,
                                              isLast: true,
                                              text: _controller
                                                      .advisoryList[index]
                                                      .ticketNo ??
                                                  "",
                                            ),
                                            customeTextRow(
                                              title: "Status".tr,
                                              isLast: true,
                                              text: _controller
                                                  .advisoryList[index].status,
                                            ),
                                            customeTextRow(
                                              title: "Date".tr,
                                              isLast: true,
                                              text: _controller
                                                  .advisoryList[index]
                                                  .advisoryDateLang,
                                            ),
                                          ],
                                        ),
                                        trailing: Image.asset(
                                            height: 30,
                                            _controller.getMarkerImage(
                                                status: _controller
                                                    .advisoryList[index]
                                                    .status))),
                                    itemCount: _controller.advisoryList.length,
                                  ),
                                )
                              ],
                            )),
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
                  child: Column(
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
                            tileOverlays: overlays,
                            markers: Set<Marker>.of(_controller.markers),
                            circles: Set<Circle>.of(_controller.circles),
                            zoomControlsEnabled: false,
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
                            onMapCreated:
                                (GoogleMapController controller) async {
                              // mapController.complete(controller);
                              // controller.animateCamera(
                              //     CameraUpdate.newLatLngBounds(_controller.latLngBounds, 10));

                              update() async {
                                var region =
                                    await controller.getVisibleRegion();
                                if (region.southwest.latitude == 0.0) {
                                  return false;
                                }
                                CameraUpdate update =
                                    CameraUpdate.newLatLngBounds(
                                        _controller.latLngBounds, 100);
                                controller.moveCamera(update);
                                return true;
                              }

                              // Can set timer or do some error checking here to make sure it doesnt go on forever
                              while (await update() == false) {
                                update();
                              }
                            },
                            onTap: (argument) {},
                          ),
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
                      onMultispectralChanged: (Multispectral? value) {
                        _controller.selectedmultiSpectralDateAndType = value;
                        _controller.circles.removeWhere((marker) {
                          return marker.circleId.value.contains("Label");
                        });
                        _controller.markers.removeWhere((marker) {
                          // Check if MarkerId contains the label in the ID
                          return marker.markerId.value.contains("Label");
                        });
                        _controller.spectralImageUrl = value?.url ?? "";
                        _controller.cluster = value!.cluster ?? [];
                        _addTileOverlay(_controller.spectralImageUrl ?? "");
                        initMapData(context);
                        setState(() {});
                      },
                      initateData: () => initMapData(context),
                    ))
              ],
            ),
          ),
        ));
  }
}

class FarmblockSelectWidget extends StatefulWidget {
  // final String status;
  final ValueChanged<Multispectral?> onMultispectralChanged;
  final VoidCallback? initateData;

  const FarmblockSelectWidget({
    super.key,
    // required this.status,
    required this.onMultispectralChanged,
    this.initateData,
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
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Obx(() => !_controller.multispectralList.isNotEmpty
              ? const SizedBox()
              : Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius:
                          _controller.selectedmultiSpectralDateAndType == null
                              ? const BorderRadius.all(Radius.circular(10))
                              : const BorderRadius.only(
                                  topLeft: Radius.circular(10),
                                  topRight: Radius.circular(10),
                                  bottomLeft: Radius.circular(10))),
                  child: Column(
                    children: [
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
                            // Cast the Object? value to Multispectral?
                            widget.onMultispectralChanged(
                                value as Multispectral?);

                            _controller.getAdvisoryData(
                              false,
                              mappedAdvisory: true,
                              msiMasterId: _controller
                                      .selectedmultiSpectralDateAndType
                                      .msiMasterId ??
                                  "",
                              msiType: _controller
                                      .selectedmultiSpectralDateAndType.type ??
                                  "",
                              viewMapped:
                                  _controller.isViewAllSelected.value ? 0 : 1,
                            );
                          },
                          items: _controller.multispectralList.map((value) {
                            Multispectral multispectral =
                                value as Multispectral;
                            return DropdownMenuItem(
                              value: multispectral,
                              child: Text(
                                "${multispectral.scanDateLang ?? 'NA'} - ${multispectral.type}",
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ))),
          Container(
            decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(10))),
            child: _controller.selectedmultiSpectralDateAndType != null
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Label(
                          label: "viewMapped".tr,
                          // color: MLColors.whiteColor,
                          fontWeight: FontWeight.w700,
                        ),
                        CupertinoSwitch(
                          value: _controller.isViewAllSelected.value,
                          onChanged: (value) async {
                            _controller.isViewAllSelected.value = value;
                            await _controller.getAdvisoryData(
                              false,
                              mappedAdvisory: true,
                              msiMasterId: _controller
                                      .selectedmultiSpectralDateAndType
                                      .msiMasterId ??
                                  "",
                              msiType: _controller
                                      .selectedmultiSpectralDateAndType.type ??
                                  "",
                              viewMapped: value ? 0 : 1,
                            );
                            widget.initateData?.call();
                          },
                          thumbColor: knewTextColor,
                          trackColor: const Color.fromRGBO(214, 227, 255, 1),
                          activeColor: const Color.fromRGBO(214, 227, 255, 1),
                        ),
                        Label(
                          label: "viewAll".tr,
                          fontWeight: FontWeight.w700,
                        ),
                      ],
                    ),
                  )
                : const SizedBox(),
          ),
        ]));
  }
}
