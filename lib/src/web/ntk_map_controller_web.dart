import 'dart:js_interop' if (dart.library.io) '' as js_util;
import 'dart:js_interop_unsafe';

import 'package:latlong2/latlong.dart';
import 'package:ntk_map_view/ntk_map_view.dart' show MapMarker, MapPolyline;
import 'package:ntk_map_view/src/interfaces/ntk_map_controller_interface.dart' show NtkMapController;
import 'package:ntk_map_view/src/models/map_bounds.dart';
import 'package:ntk_map_view/src/models/map_filter_class.dart' show MapFilter;
import 'package:ntk_map_view/src/modules/create_unique_uid.dart' show createUniqueUid;
import 'package:ntk_map_view/src/utils/fonts_loader.dart';

///NtkMapController for web versions of app
class NtkMapControllerPlatform implements NtkMapController {
  NtkMapControllerPlatform({required this.viewId});

  @override
  Map<LatLng, Function(LatLng point)> markers = <LatLng, Function(LatLng point)>{};

  @override
  Map<String, Function> markersAction = <String, Function>{};

  @override
  final String viewId;

  ///Move center camera on **[point]** (like panTo in leaflet)
  @override
  Future<void> goToPoint(LatLng point) async {
    js_util.globalContext
        .callMethodVarArgs('_goToPoint'.toJS, <js_util.JSAny?>[point.latitude.toJS, point.longitude.toJS]);
  }

  ///Move camera to **[point]** and **[zoom]** (like flyTo in leaflet)
  @override
  Future<void> goToPointThenZoom(LatLng point, double zoom) async {
    js_util.globalContext.callMethodVarArgs(
      '_goToPointThenZoom'.toJS,
      <js_util.JSAny?>[point.latitude.toJS, point.longitude.toJS, zoom.toJS],
    );
  }

  @override
  Future<void> goToBounds(MapBounds bounds) async {
    js_util.globalContext.callMethodVarArgs(
      '_goToBounds'.toJS,
      <js_util.JSAny?>[bounds.toJs().toJS],
    );
  }

  ///Create marker on point with title, in this marker you may configure a button and its callback
  ///on **[point]**
  ///with **[title]**
  ///buttons with **[names]**
  ///and callbacks **[acts]**
  @override
  Future<MapMarker> addMarker({required MapMarker marker, bool noCluster = false}) async {
    List<String> buttIds = <String>[];

    if (marker.popup?.buttons != null && marker.popup!.buttons!.isNotEmpty) {
      for (int index = 0; index < marker.popup!.buttons!.length; index++) {
        String id = createUniqueUid(count: 8, isNumberEnabled: false);
        buttIds.add(id);

        marker.popup!.buttons![index] = marker.popup!.buttons![index]..id = id;

        markersAction[id] = marker.popup!.buttons![index].onTap;
      }
    }

    js_util.globalContext.callMethodVarArgs('_addMarker'.toJS, <js_util.JSAny?>[marker.toJs().toJS, noCluster.toJS]);

    return marker;
  }

  ///Create polyline on List of **[points]** (also clear all previous polyline)
  @override
  Future<MapPolyline> addPolyline({required MapPolyline polyline}) async {
    js_util.globalContext.callMethodVarArgs('_createPolyline'.toJS, <js_util.JSAny?>[polyline.toJs().toJS]);

    return polyline;
  }

  ///Update **[filter]** map
  @override
  Future<void> applyNewFilter(MapFilter filter) async {
    js_util.globalContext.callMethodVarArgs('_updateFilter'.toJS, <js_util.JSAny?>[
      <js_util.JSString>[...filter.toParameterString().map((String e) => e.toJS)].toJS,
    ]);
  }

  ///Update current position on map
  ///This create a circle and marker with center in **[point]**
  ///Radius of circle is **[accuracy]**
  @override
  Future<void> updateCurrentPosition(LatLng point, double accuracy) async {
    js_util.globalContext.callMethodVarArgs(
      '_updateCurrentPosition'.toJS,
      <js_util.JSAny?>[point.latitude.toJS, point.longitude.toJS, accuracy.toJS],
    );
  }

  @override
  Future<void> removeAllMarkers() async {
    js_util.globalContext.callMethod(
      '_clearAllMarkers'.toJS,
    );
  }

  @override
  Future<void> removeMarker({required MapMarker marker}) async {
    js_util.globalContext.callMethodVarArgs(
      '_removeMarker'.toJS,
      <js_util.JSAny?>[marker.id.toJS],
    );
  }

  @override
  Future<void> removePolyline({required MapPolyline polyline}) async {
    js_util.globalContext.callMethodVarArgs(
      '_removePolyline'.toJS,
      <js_util.JSAny?>[polyline.id.toJS],
    );
  }

  @override
  Future<void> removeAllPolyline() async {
    js_util.globalContext.callMethod(
      '_clearAllPolyline'.toJS,
    );
  }

  @override
  Future<void> loadFontFromAsset({required String fontName, required String fontPath}) async {
    final String font = await loadFontAsBase64(fontPath);
    js_util.globalContext.callMethodVarArgs(
      '_setNewFont'.toJS,
      <js_util.JSAny?>[fontName.toJS, font.toJS],
    );
  }
}
