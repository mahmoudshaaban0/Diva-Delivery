import 'package:diva_driver/app.dart';
import 'package:diva_driver/core/bloc/bloc_observer.dart';
import 'package:diva_driver/core/config/di/injectable.dart';
import 'package:diva_driver/core/config/flavors/flavors.dart';
import 'package:diva_driver/core/constants/env.dart';
import 'package:diva_driver/core/notifications/background_handler.dart';
import 'package:diva_driver/core/notifications/notification_service.dart';
import 'package:diva_driver/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  F.appFlavor = Flavor.values.firstWhere(
    (element) => element.name == appFlavor,
  );
  Bloc.observer = MyBlocObserver();
  await configureDependencies();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (Env.notificationsEnabled) {
    // Set up background message handler
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
    // Initialize notification service
    await NotificationService().initialize();
  }
  runApp(const AppTemplate());
}
