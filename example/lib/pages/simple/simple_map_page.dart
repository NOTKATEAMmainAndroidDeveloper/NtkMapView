import 'package:flutter/material.dart';
import 'package:ntk_map_view/ntk_map_view.dart' show NtkMapView;

import '../../views/map_clipper.dart';

class SimpleMapPage extends StatelessWidget {
  const SimpleMapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MapClipper(child: NtkMapView());
  }
}
