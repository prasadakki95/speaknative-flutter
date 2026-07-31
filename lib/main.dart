import 'package:flutter/material.dart';
import 'app/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MaterialApp(
    title: 'SpeakNative',
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    home: const Scaffold(
      body: Center(child: Text('SpeakNative')),
    ),
  ));
}