import 'package:flutter/material.dart';

import 'package:treasure_hunters/router/router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    routerConfig: appRouter,
    builder: (BuildContext context, Widget? child) => IrisTransition.wrap(child ?? const SizedBox.shrink()),
  );
}
