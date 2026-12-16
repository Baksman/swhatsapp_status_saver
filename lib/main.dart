import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wa_status_saver/ui/homepage.dart';
import 'package:wa_status_saver/ui/loading_screen.dart';
import 'package:wa_status_saver/ui/un_accepted.dart';

// import 'package:flutter_html/flutter_html;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  MyAppState createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  // Future<int> _storagePermissionCheck () async {
  //     int storagePermissionCheckInt;
  //     int finalPermission;

  //     print("Initial Values of $_storagePermissionCheck");
  //     if (_storagePermissionCheck == null || _storagePermissionCheck == 0) {
  //       _storagePermissionCheck = await checkStoragePermission();
  //     } else {
  //       _storagePermissionCheck = 1;
  //     }
  //     if (_storagePermissionCheck == 1) {
  //       storagePermissionCheckInt = 1;
  //     } else {
  //       storagePermissionCheckInt = 0;
  //     }

  //     if (storagePermissionCheckInt == 1) {
  //       finalPermission = 1;
  //     } else {
  //       finalPermission = 0;
  //     }

  //     return finalPermission;
  //   }

  Future<PermissionStatus> checkStoragePermission() async {
    if (!Platform.isAndroid) return PermissionStatus.granted;
    final manageStatus = await Permission.manageExternalStorage.status;
    if (manageStatus.isGranted) return manageStatus;
    return Permission.storage.status;
  }

  Future<void> requestStoragePermission() async {
    if (Platform.isAndroid) {
      await Permission.manageExternalStorage.request();
      await Permission.storage.request();
    }
    setState(() {});
  }

  Future<void> openSettings() => openAppSettings();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Status saver',
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.teal,
        appBarTheme: const AppBarTheme(
          foregroundColor: Colors.white,
          iconTheme: IconThemeData(color: Colors.white),
          actionsIconTheme: IconThemeData(color: Colors.white),
        ),
      ),
      // darkTheme: darkTheme,
      // #009688
      home: FutureBuilder(
        future: checkStoragePermission(),
        builder: (context, AsyncSnapshot<PermissionStatus> status) {
          if (!status.hasData) {
            return LoadingScreen();
          }
          if (status.data!.isGranted) return const MyHome();
          if (!status.data!.isPermanentlyDenied) {
            return UnGranted(
              title: 'Storage permission required',
              onTap: requestStoragePermission,
            );
          }
          return UnGranted(
              title:
                  'Storage access was denied. Grant file access in app settings to browse statuses.',
              onTap: openSettings);
        },
      ),
    );
  }
}
