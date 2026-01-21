import 'package:flutter/material.dart';
import 'package:installed_apps/app_info.dart';
import 'package:installed_apps/installed_apps.dart';

class ShowInstalledAppScreen extends StatefulWidget {
  const ShowInstalledAppScreen({super.key});

  @override
  State<ShowInstalledAppScreen> createState() => _ShowInstalledAppScreenState();
}

class _ShowInstalledAppScreenState extends State<ShowInstalledAppScreen> {
  List<AppInfo> apps = [];

   void getApp ()async{
     apps = await InstalledApps.getInstalledApps(
       // Optional: whether to exclude system apps from the list. Default is true.
       excludeSystemApps: true,

       // Optional: whether to exclude apps that cannot be launched (no launch intent). Default is true.

       // Optional: whether to include app icons in the result. Default is false.
       withIcon: false,

       // Optional: filter apps whose package names start with this prefix. Default is null (no filtering).
       packageNamePrefix: "com.example",

     );
     print('\n======== INSTALLED APPS : ${apps.map((e) => e.packageName,).toList()} ==============\n');
   }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(onPressed: () {
getApp();
        }, child: Text('Click Me'),),
      ),
    );
  }
}
