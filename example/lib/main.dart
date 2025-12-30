import 'package:flutter/material.dart';

import 'pages/page_item.dart';
import 'pages/simple/simple_map_page.dart';
import 'pages/with_marker/map_with_marker.dart';
import 'package:ntk_map_view/ntk_map_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final List<PageItem> pages = [
    PageItem(title: 'Simple map', builder: () => SimpleMapPage()),
    PageItem(title: 'Map with marker', builder: () => MapWithMarker()),
  ];

  int selectedPage = 0;

  PageItem get currentPage => pages[selectedPage];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () => _showChangePageDialog(),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        Text(currentPage.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
                        Text('tap to change', style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16.0), child: currentPage.builder())),
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showChangePageDialog() => showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('Select page'),
        content: WebViewAware(
          child: SingleChildScrollView(
            child: ListBody(
              children:
                  pages
                      .map(
                        (page) => RadioListTile<int>(
                          value: pages.indexOf(page),
                          groupValue: selectedPage,
                          title: Text(page.title),
                          onChanged: (index) {
                            setState(() {
                              selectedPage = index!;
                            });
                            Navigator.pop(context);
                          },
                        ),
                      )
                      .toList(),
            ),
          ),
        ),
      );
    },
  );
}
