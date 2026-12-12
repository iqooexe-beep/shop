import 'package:flutter/material.dart';
import 'src/app.dart';
import 'src/database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HisabDatabase.instance.database;
  runApp(const HisabApp());
}
