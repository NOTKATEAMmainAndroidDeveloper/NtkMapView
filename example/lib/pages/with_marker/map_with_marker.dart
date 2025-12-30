import 'dart:math';

import 'package:flutter/material.dart';
import 'package:ntk_map_view/ntk_map_view.dart';

import '../../views/map_clipper.dart';

class MapWithMarker extends StatefulWidget {
  const MapWithMarker({super.key});

  @override
  State<MapWithMarker> createState() => _MapWithMarkerState();
}

class _MapWithMarkerState extends State<MapWithMarker> {
  NtkMapController ntkMapController = NtkMapController.init(null);
  int currentMarkersCount = 0;
  List<MapMarker> markers = [];
  List<MapPolyline> polylines = [];

  static List<MapFilter> filters = [
    MapFilter(contrast: 1.05, saturate: 1.25),
    MapFilter(invert: 1, bright: 1.16, contrast: 0.83, hue: 182, saturate: 0.71, sepia: 0.24),
  ];

  bool isLightMode = true;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    final isWide = size.width > size.height;

    return isWide
        ? Row(
          children: [
            Expanded(
              flex: 3,
              child: MapClipper(
                child: NtkMapView(mapController: ntkMapController, onMapClick: (point) => _createMarker(point: point)),
              ),
            ),
            SizedBox(width: 16),
            Expanded(child: buildBody(size)),
          ],
        )
        : Stack(
          children: [
            MapClipper(
              child: NtkMapView(mapController: ntkMapController, onMapClick: (point) => _createMarker(point: point)),
            ), // фон остаётся интерактивным
            buildBodyMobile(size),
          ],
        );
  }

  Widget buildBodyMobile(Size size) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: DraggableScrollableSheet(
        initialChildSize: 0.2,
        minChildSize: 0.1,
        maxChildSize: 0.9,
        snap: true,
        snapSizes: const [0.2, 0.5, 0.9],
        builder: (ctx, scrollController) {
          return Material(
            elevation: 8,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            clipBehavior: Clip.antiAlias,
            child: CustomScrollView(
              controller: scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 8),
                      Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(2)),
                      ),
                      const SizedBox(height: 8),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Markers',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.black54),
                        ),
                      ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  sliver: SliverList.builder(
                    itemCount: markers.length,
                    itemBuilder: (_, i) => _buildMarker(markers[i]),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          MaterialButton(
                            onPressed: () async {
                              await ntkMapController.removeAllMarkers();
                              setState(() {
                                currentMarkersCount = 0;
                                markers = [];
                              });
                            },
                            child: const Text('Clear markers'),
                          ),
                          MaterialButton(
                            onPressed: () async {
                              isLightMode = !isLightMode;
                              await ntkMapController.applyNewFilter(isLightMode ? filters[0] : filters[1]);
                            },
                            child: const Text('Switch Theme'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget buildBody(Size size) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.blue.withValues(alpha: 0.24), blurRadius: 8.0)],
      ),
      height: size.height,
      child: Column(
        children: [
          SizedBox(height: 16),
          Text('Markers', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.black54)),
          SizedBox(height: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: ListView.builder(
                shrinkWrap: false,
                itemCount: markers.length,
                itemBuilder: (context, index) => _buildMarker(markers[index]),
              ),
            ),
          ),
          Text('Polylines', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.black54)),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: ListView.builder(
                shrinkWrap: false,
                itemCount: polylines.length,
                itemBuilder: (context, index) => _buildPolylines(polylines[index]),
              ),
            ),
          ),
          MaterialButton(
            onPressed: () async {
              await ntkMapController.removeAllMarkers();
              setState(() {
                currentMarkersCount = 0;
                markers = [];
              });
            },
            child: const Text('Clear markers'),
          ),
          MaterialButton(
            onPressed: () async {
              await ntkMapController.removeAllPolyline();
              setState(() {
                polylines = [];
              });
            },
            child: const Text('Clear polylines'),
          ),
          MaterialButton(
            onPressed: () async {
              isLightMode = !isLightMode;
              await ntkMapController.applyNewFilter(isLightMode ? filters[0] : filters[1]);
            },
            child: const Text('Switch Theme'),
          ),
          MaterialButton(
            onPressed: () async {
              MapPolyline polyline = MapPolyline(points: markers.map((e) => e.point).toList());

              setState(() {
                polylines.add(polyline);
              });

              await ntkMapController.addPolyline(polyline: polyline);
            },
            child: const Text('Create polyline'),
          ),
          MaterialButton(
            onPressed: () async {
              for (var i = 0; i < 100; i++) {
                _createMarker(point: LatLng(Random().nextDouble() * 180 - 90, Random().nextDouble() * 360 - 180));
              }
            },
            child: const Text('Generate 100 markers'),
          ),
        ],
      ),
    );
  }

  void _createMarker({required LatLng point}) async {
    MapMarker marker = await ntkMapController.addMarker(
      marker: MapMarker(
        point: point,
        popup: MapMarkerPopup(
          title: 'Point Number $currentMarkersCount',
          content: [MapMarkerContent(title: 'Simple content', description: 'Simple description')],
          imageUrls: ['https://img-fotki.yandex.ru/get/5504/137106206.5e2/0_15e6f6_2d85b329_orig.jpg'],
          buttons: [
            MapButton(
              width: 100,
              height: 40,
              title: 'Go to point',
              onTap: () {
                ntkMapController.goToPoint(point);
              },
            ),
            MapButton(
              width: 100,
              height: 40,
              decoration: MapButtonDecoration(
                borderRadius: 15,
                textColor: Color.fromARGB(255, 255, 255, 255),
                backgroundColor: Color.fromARGB(255, 255, 0, 150),
              ),
              title: 'Go to point animated',
              onTap: () {
                ntkMapController.goToPointThenZoom(point, 8);
              },
            ),
          ],
        ),
      ),
    );

    setState(() {
      currentMarkersCount = markers.length + 1;
      markers.add(marker);
    });
  }

  Widget _buildMarker(MapMarker marker) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [Text(marker.popup!.title!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              await ntkMapController.removeMarker(marker: marker);
              setState(() {
                markers.remove(marker);
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPolylines(MapPolyline polyline) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [Text(polyline.id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              await ntkMapController.removePolyline(polyline: polyline);
              setState(() {
                polylines.remove(polyline);
              });
            },
          ),
        ],
      ),
    );
  }
}
