import 'package:flutter/material.dart';

class PageItem {
  final String title;
  final Widget Function() builder;
  const PageItem({required this.title, required this.builder});
}