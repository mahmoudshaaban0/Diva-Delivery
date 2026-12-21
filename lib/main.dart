import 'package:diva_driver/app.dart';
import 'package:diva_driver/core/bloc/bloc_observer.dart';
import 'package:diva_driver/core/config/di/injectable.dart';
import 'package:diva_driver/core/config/flavors/flavors.dart';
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
  runApp(const AppTemplate());
}
