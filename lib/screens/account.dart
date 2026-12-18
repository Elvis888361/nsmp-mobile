import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../session.dart';
import '../theme.dart';
import '../widgets.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Pal.of(context);
    final s = ref.watch(sessionProvider);
    Widget row(IconData i, String label, String? v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Icon(i, color: p.navy),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: TextStyle(color: p.sub, fontSize: 12)),
                Text((v == null || v.isEmpty) ? '—' : v, style: TextStyle(color: p.ink, fontSize: 16, fontWeight: FontWeight.w700)),
              ]),
            ),
          ]),
        );
    return AppScreen(
      title: 'Account',
      child: ListView(padding: const EdgeInsets.all(16), children: [
        AppCard(
          child: Column(children: [
            row(Icons.person_rounded, 'Signed in as', s.me?.name),
            row(Icons.call_rounded, 'Phone', s.me?.phone),
            row(Icons.business_rounded, 'Premises', s.premises?.name),
            row(Icons.description_rounded, 'Licence', s.premises?.licence),
          ]),
        ),
        const SizedBox(height: 12),
        AppButton('Add a sensor', kind: BtnKind.secondary, icon: Icons.qr_code_scanner_rounded, onPressed: () => context.push('/add-sensor')),
        const SizedBox(height: 12),
        AppButton('Sign out', kind: BtnKind.danger, onPressed: () => ref.read(sessionProvider.notifier).signOut()),
      ]),
    );
  }
}
