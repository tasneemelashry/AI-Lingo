import 'package:ai_lingo/app.dart';
import 'package:ai_lingo/core/storage/local_store.dart';
import 'package:ai_lingo/firebase_options.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  const useAppCheck = bool.fromEnvironment('APP_CHECK', defaultValue: false);
  if (useAppCheck) {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidReCaptchaProvider(
              '6LcKGkMuAAAAAA63p8uzlO7-oNOXZZ-yWCO0Z8d6',
            ),
    );
  }

  final store = await LocalStore.open();

  runApp(App(store: store));
}
