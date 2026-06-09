import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';

import '../../extensions/target_platform_x.dart';
import 'app.dart';
import 'splash_screen.dart';

final ValueNotifier<UniqueKey> appRestartNotifier = ValueNotifier(UniqueKey());

class RimeConfigApp extends StatefulWidget {
  const RimeConfigApp({super.key});

  @override
  State<RimeConfigApp> createState() => _RimeConfigAppState();
}

class _RimeConfigAppState extends State<RimeConfigApp> {
  late final Future<void> _allReady;

  @override
  void initState() {
    super.initState();
    _allReady = di.allReady();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: appRestartNotifier,
    builder: (context, value, child) {
      return FutureBuilder(
        future: _allReady,
        builder: (context, snapshot) => snapshot.hasError
            ? SplashScreen(body: Center(child: Text(snapshot.error.toString())))
            : snapshot.hasData
            ? isLinux
                  ? const YaruRimeConfigApp()
                  : const MaterialRimeConfigApp()
            : const SplashScreen(),
      );
    },
  );
}
