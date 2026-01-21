import 'package:home_widget/home_widget.dart';

Future<void> updateWidget() async {
  await HomeWidget.saveWidgetData<String>('title', 'Hello from Flutter');
  await HomeWidget.updateWidget(
    name: 'HomeWidgetProvider',
    androidName: 'HomeWidgetProvider',
  );
}
