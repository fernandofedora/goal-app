import 'package:flutter/material.dart';

import 'auth_widgets.dart';

/// Se muestra mientras se lee el token guardado; el router redirige solo.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: BrandMark(showTagline: false)));
  }
}
