// main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onfinty_store/services/hive_service.dart';
import 'package:onfinty_store/theme/app_theme.dart';
import 'package:onfinty_store/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  runApp(const ProviderScope(child: OnfintyApp()));
}

class OnfintyApp extends ConsumerWidget {
  const OnfintyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return MaterialApp.router(
      title: 'OnFiNtY Store',
      debugShowCheckedModeBanner: false,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: ref.watch(goRouterProvider),
    );
  }
}