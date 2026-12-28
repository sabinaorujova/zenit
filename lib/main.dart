import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zenit/app.dart';
import 'package:zenit/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  setupDependencies();
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('az'), Locale('en'), Locale('ru')],
      path: 'assets/translations',
      startLocale: const Locale('az'),
      fallbackLocale: const Locale('az'),
      child: const ZenitApp(),
    ),
  );
}
