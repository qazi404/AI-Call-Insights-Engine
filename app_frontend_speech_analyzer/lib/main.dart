// ignore_for_file: prefer_const_constructors, prefer_final_fields, unused_element, avoid_print, no_leading_underscores_for_local_identifiers, prefer_const_literals_to_create_immutables, use_key_in_widget_constructors, library_private_types_in_public_api, deprecated_member_use

import 'package:app_frontend_speech_analyzer/pages/analysis.dart';
import 'package:app_frontend_speech_analyzer/pages/file_upload.dart';
import 'package:app_frontend_speech_analyzer/pages/home_page.dart';
import 'package:app_frontend_speech_analyzer/pages/login_page.dart';
import 'package:app_frontend_speech_analyzer/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:html' as html;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();

  // Store current timestamp in sessionStorage before unload
  html.window.onBeforeUnload.listen((event) {
    html.window.sessionStorage['unload_time'] =
        DateTime.now().millisecondsSinceEpoch.toString();
  });

  final unloadTimeStr = html.window.sessionStorage['unload_time'];
  final now = DateTime.now().millisecondsSinceEpoch;

  String? initialUsername;

  if (unloadTimeStr != null) {
    final unloadTime = int.tryParse(unloadTimeStr) ?? 0;
    // If less than 1 second passed since unload, assume reload
    final isReload = now - unloadTime < 2000;
    if (!isReload) {
      // Clear manually if it's not a reload (i.e., tab close)
      html.window.sessionStorage.remove('fullname');
      html.window.sessionStorage.remove('loginTime');
    }
  }

  // Now use sessionStorage as your session source
  final fullname = html.window.sessionStorage['fullname'];
  final loginTimeStr = html.window.sessionStorage['loginTime'];
  if (fullname != null && loginTimeStr != null) {
    final loginTime = int.tryParse(loginTimeStr);
    if (loginTime != null && now - loginTime < 1800000) {
      initialUsername = fullname;
    } else {
      html.window.sessionStorage.remove('fullname');
      html.window.sessionStorage.remove('loginTime');
    }
  }

  runApp(MyApp(initialUsername: initialUsername));
}

class MyApp extends StatefulWidget {
  final String? initialUsername;
  const MyApp({super.key, this.initialUsername});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String? _username;

  @override
  void initState() {
    super.initState();
    _username = widget.initialUsername;
  }

  void _onLogin(String username) {
    setState(() {
      _username = username;
      // Save to sessionStorage for persistence
      html.window.sessionStorage['fullname'] = username;
      html.window.sessionStorage['loginTime'] =
          DateTime.now().millisecondsSinceEpoch.toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: customTheme,
      debugShowCheckedModeBanner: false,
      home: _username == null
          ? LoginPage(onLogin: _onLogin)
          : HomePage(username: _username!),
      onGenerateRoute: (settings) {
        if (settings.name != null && settings.name!.startsWith('/analysis')) {
          Uri uri = Uri.parse(settings.name!);
          final index = uri.queryParameters['index'];
          final username = uri.queryParameters['username'];
          return MaterialPageRoute(
            builder: (context) => SpeechDetail(
              index: index,
              username: username,
            ),
          );
        }
        if (settings.name == '/fileupload') {
          return MaterialPageRoute(
            builder: (context) => FileUploadPage(),
          );
        }
        return null;
      },
    );
  }
}
