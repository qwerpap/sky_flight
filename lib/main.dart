import 'package:sky_flight/core/bloc/bloc_providers.dart';
import 'package:sky_flight/core/navigation/presentation/widgets/app_router.dart';
import 'package:sky_flight/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

void main() {
  BlocProviders.setup();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Sky Flight',
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: AppRouter.router,
      builder: (context, child) {
        return BlocProviders.wrapWithProviders(
          context: context,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
