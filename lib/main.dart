import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data_service.dart';
import 'home_page.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: ZxColors.topbarBg,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  final prefs = await SharedPreferences.getInstance();
  final data = await DataService.create();
  runApp(ZxApp(data: data, prefs: prefs));
}

class ZxApp extends StatelessWidget {
  const ZxApp({super.key, required this.data, required this.prefs});
  final DataService data;
  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ZX.TR — ZX Network Spectranet Server',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: zxFont,
        scaffoldBackgroundColor: ZxColors.bgSky,
        colorScheme: ColorScheme.fromSeed(
          seedColor: ZxColors.btnPrimary,
          surface: ZxColors.panelBg,
        ),
        popupMenuTheme: const PopupMenuThemeData(color: ZxColors.panelBg),
      ),
      home: HomePage(data: data, prefs: prefs),
    );
  }
}
