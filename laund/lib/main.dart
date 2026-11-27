import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_store.dart';
import 'core/theme.dart';
import 'core/router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore();
  await store.load();
  runApp(
    ChangeNotifierProvider.value(
      value: store,
      child: const LaundryApp(),
    ),
  );
}

class LaundryApp extends StatefulWidget {
  const LaundryApp({super.key});

  @override
  State<LaundryApp> createState() => _LaundryAppState();
}

class _LaundryAppState extends State<LaundryApp> {
  late final _router = buildRouter(context.read<AppStore>());

  @override
  Widget build(BuildContext context) {
    // Rebuild router when auth state changes
    context.watch<AppStore>();
    return MaterialApp.router(
      title: 'Laundry App',
      theme: AppTheme.light,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
