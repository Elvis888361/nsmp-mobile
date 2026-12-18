import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'session.dart';
import 'theme.dart';

void main() => runApp(const ProviderScope(child: NsmpApp()));

class NsmpApp extends ConsumerWidget {
  const NsmpApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = ref.watch(sessionProvider.select((s) => s.ready));
    return MaterialApp.router(
      title: 'NSMP Pharmacy',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => ready
          ? child!
          : Scaffold(body: Center(child: CircularProgressIndicator(color: Pal.of(context).navy))),
    );
  }
}
