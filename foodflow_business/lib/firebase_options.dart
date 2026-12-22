import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';

Future<void> _initialize() async {
  const encoded = String.fromEnvironment('FOODFLOW_CONFIG');
  // Gradle verifies the test registration before packaging this debug build.
  if (kDebugMode && Platform.isAndroid && encoded.isEmpty) {
    await Firebase.initializeApp();
    return;
  }
  final config = jsonDecode(encoded) as Map<String, dynamic>;
  final platform = Platform.isAndroid
      ? 'android'
      : Platform.isIOS
      ? 'ios'
      : '';
  final local = config['environment'] == 'local';
  if (platform.isEmpty ||
      ![
        'local',
        'test',
        'development',
        'production',
      ].contains(config['environment']) ||
      local != config['projectId'].toString().startsWith('demo-') ||
      config['emulators'] != local ||
      !config['appId'].toString().startsWith(
        '1:${config["messagingSenderId"]}:$platform:',
      )) {
    throw StateError('Invalid Firebase destination');
  }
  final options = FirebaseOptions(
    apiKey: config['apiKey'] as String,
    appId: config['appId'] as String,
    messagingSenderId: config['messagingSenderId'] as String,
    projectId: config['projectId'] as String,
    authDomain: config['authDomain'] as String,
    iosBundleId: Platform.isIOS ? config['identity'] as String : null,
  );
  final app = await Firebase.initializeApp(options: options);
  if (app.options.appId != options.appId ||
      app.options.projectId != options.projectId ||
      app.options.apiKey != options.apiKey) {
    throw StateError('Native registration mismatch');
  }
  if (local) {
    await FirebaseAuth.instanceFor(app: app).useAuthEmulator('127.0.0.1', 9099);
    FirebaseFirestore.instanceFor(
      app: app,
    ).useFirestoreEmulator('127.0.0.1', 8080);
  }
}

Future<Widget> startup(
  Widget Function() workspace, {
  Future<void> Function() initialize = _initialize,
}) async {
  try {
    await initialize();
  } catch (_) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Color(0xffffffff),
        child: Center(
          child: Text(
            'Firebase startup blocked. Check the selected environment and network, then restart.',
            style: TextStyle(color: Color(0xff202020), fontSize: 16),
          ),
        ),
      ),
    );
  }
  return workspace();
}
