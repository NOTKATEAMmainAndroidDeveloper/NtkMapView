import 'package:flutter/material.dart';

class MapClipper extends StatelessWidget {
  const MapClipper({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ClipRRect(borderRadius: const BorderRadius.all(Radius.circular(20)), child: child);
}
