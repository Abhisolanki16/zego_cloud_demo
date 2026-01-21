import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Home Widget Demo')),
        body: Center(
          child: ElevatedButton(
            onPressed: () async {
              await HomeWidget.saveWidgetData(
                'title',
                'Updated from Flutter 🚀',
              );
              await HomeWidget.updateWidget(androidName: 'HomeWidgetProvider');
            },
            child: const Text('Update Widget'),
          ),
        ),
      ),
    );
  }
}
