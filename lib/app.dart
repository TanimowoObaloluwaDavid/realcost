import 'package:flutter/material.dart';

import 'screens/home_page.dart';
import 'store.dart';
import 'theme.dart';

class RealCostApp extends StatelessWidget {
  const RealCostApp({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RealCost — what things actually cost',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: HomePage(store: store),
      builder: (BuildContext context, Widget? child) {
        // Keep text at a sane size for a data-dense layout, whatever the OS says.
        final scale = MediaQuery.textScalerOf(context).clamp(
          minScaleFactor: 0.9,
          maxScaleFactor: 1.15,
        );
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: scale),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
