import 'package:flutter/material.dart';
import 'package:cms/app.dart';
import 'package:cms/utils/config/di/locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  runApp(const MyApp());
}
