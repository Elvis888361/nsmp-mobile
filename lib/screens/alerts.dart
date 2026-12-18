import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../api.dart';
import '../format.dart';
import '../models.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});
  @override
  ConsumerState<AlertsScreen> createState() => _S();
}

class _S extends ConsumerState<AlertsScreen> {
  bool marked = false;

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final q = ref.watch(alertsProvider);
    final d = q.value;
    // Opening the tab marks everything seen, after a beat so unread items are highlighted on first paint.
    if (d != null && d.unread > 0 && !marked) {
      marked = true;
      Future.delayed(const Duration(milliseconds: 2500), () async {
        try { await Api.i.post('/me/alerts/read'); } catch (_) {}
        if (mounted) { ref.invalidate(alertsProvider); marked = false; }
      });
    }
    return AppScreen(
      title: 'Alerts',
      sub: d == null ? null : d.unread > 0 ? '${d.unread} new' : "You're up to date",
      child: RefreshIndicator(
        onRefresh: () async { ref.invalidate(alertsProvider); await ref.read(alertsProvider.future); },
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
          if (q.hasError && d == null) Banner2(errText(q.error!), Tone.warn),
          if (d != null && d.items.isEmpty)
            const EmptyState(Icons.verified_user_rounded, 'No alerts', 'When something needs you, it will show up here and on your phone.'),
          for (final a in d?.items ?? const <AlertItem>[]) Padding(padding: const EdgeInsets.only(bottom: 12), child: _tile(context, p, a)),
        ]),
      ),
    );
  }

  Widget _tile(BuildContext context, Pal p, AlertItem a) {
    final (icon, fg, bg) = switch (a.severity) {
      'exc' => (Icons.warning_rounded, p.exc, p.excBg),
      'ok' => (Icons.check_circle_rounded, p.ok, p.okBg),
      'warn' => (Icons.account_balance_wallet_rounded, p.warn, p.warnBg),
      _ => (Icons.info_rounded, p.navy, p.offBg),
    };
    return AppCard(
      border: a.read ? null : p.gold,
      onTap: a.unitId == null ? null : () => context.push(a.severity == 'exc' ? '/respond/${a.unitId}' : '/sensor/${a.unitId}'),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(radius: 20, backgroundColor: bg, child: Icon(icon, color: fg, size: 22)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a.title, style: TextStyle(color: p.ink, fontSize: 16, fontWeight: FontWeight.w800)),
            if (a.body.isNotEmpty) Text(a.body, style: TextStyle(color: p.sub, fontSize: 14)),
            const SizedBox(height: 2),
            Text('${ago(a.createdAt)}${a.caseRef != null ? ' · ${a.caseRef}' : ''}', style: TextStyle(color: p.sub, fontSize: 12)),
          ]),
        ),
      ]),
    );
  }
}
