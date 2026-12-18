import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../format.dart';
import '../models.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets.dart';

class UnitRow extends StatelessWidget {
  final Unit u;
  const UnitRow(this.u, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final bad = u.state == 'excursion';
    final sub = u.state == 'offline'
        ? 'Last heard ${ago(u.lastReadingAt)}'
        : bad ? 'Out of range for ${since(u.outOfRangeSince)} · safe ${u.safeRange}' : 'Safe ${u.safeRange}';
    return AppCard(
      onTap: () => context.push('/sensor/${u.id}'),
      accent: bad ? p.exc : u.state == 'offline' ? p.off : p.ok,
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(u.name, style: TextStyle(color: p.ink, fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(sub, style: TextStyle(color: p.sub, fontSize: 13)),
            const SizedBox(height: 6),
            StatePill(u.state),
          ]),
        ),
        Text(u.state == 'offline' ? '–' : temp(u.lastValue),
            style: TextStyle(color: bad ? p.exc : p.ink, fontSize: 26, fontWeight: FontWeight.w800, fontFeatures: const [FontFeature.tabularFigures()])),
        Icon(Icons.chevron_right, color: p.sub),
      ]),
    );
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Pal.of(context);
    final s = ref.watch(sessionProvider);
    final home = ref.watch(homeProvider);
    final units = ref.watch(unitsProvider);
    final h = home.value;
    final all = units.value ?? const <Unit>[];
    return AppScreen(
      title: s.premises?.name ?? 'Home',
      sub: s.premises == null ? null : 'Licence ${s.premises!.licence}',
      child: RefreshIndicator(
        onRefresh: () async { refreshAll(ref); await ref.read(homeProvider.future).catchError((_) => h!); },
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
          if (home.hasError && h == null) Banner2(errText(home.error!), Tone.warn),
          if (h == null && home.isLoading) Padding(padding: const EdgeInsets.all(40), child: Center(child: CircularProgressIndicator(color: p.navy))),
          if (h != null) ..._body(context, p, h, all),
        ]),
      ),
    );
  }

  List<Widget> _body(BuildContext context, Pal p, Home h, List<Unit> all) {
    final good = h.alerts == 0 && h.offline == 0;
    final n = h.alerts + h.offline;
    final attentionIds = h.needsAttention.map((e) => e.id).toSet();
    final firstBad = h.needsAttention.where((u) => u.state == 'excursion').firstOrNull;
    final w = h.wallet;
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: good ? p.okBg : p.excBg, borderRadius: BorderRadius.circular(20)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(good ? Icons.verified_user_rounded : Icons.error_rounded, color: good ? p.ok : p.exc, size: 26),
            const SizedBox(width: 8),
            Expanded(
              child: Text(good ? 'Everything is in range' : '$n need${n == 1 ? 's' : ''} your attention',
                  style: TextStyle(color: good ? p.ok : p.exc, fontSize: 20, fontWeight: FontWeight.w800)),
            ),
          ]),
          const SizedBox(height: 6),
          Text('${h.inRange} of ${h.sensors} sensors in range · ${h.alerts} out of range · ${h.offline} offline', style: TextStyle(color: p.sub, fontSize: 14)),
        ]),
      ),
      const SizedBox(height: 12),
      if (w != null && w.status != 'ok') ...[
        AppCard(
          onTap: () => context.go('/wallet'),
          accent: w.status == 'arrears' ? p.violet : p.warn,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(w.status == 'arrears' ? 'Your wallet is empty' : 'About ${w.daysLeft} days of monitoring left',
                style: TextStyle(color: p.ink, fontWeight: FontWeight.w800, fontSize: 16)),
            Text('Monitoring never stops, but top up to stay in good standing.', style: TextStyle(color: p.sub)),
          ]),
        ),
        const SizedBox(height: 12),
      ],
      if (h.needsAttention.isNotEmpty) ...[
        Text('Needs attention', style: TextStyle(color: p.ink, fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        for (final u in h.needsAttention) Padding(padding: const EdgeInsets.only(bottom: 12), child: UnitRow(u)),
      ],
      if (firstBad != null) ...[
        AppButton('Respond to alarm', icon: Icons.campaign_rounded, onPressed: () => context.push('/respond/${firstBad.id}')),
        const SizedBox(height: 16),
      ],
      Text('All sensors', style: TextStyle(color: p.ink, fontSize: 18, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      for (final u in all.where((u) => !attentionIds.contains(u.id))) Padding(padding: const EdgeInsets.only(bottom: 12), child: UnitRow(u)),
      if (all.isEmpty) const EmptyState(Icons.thermostat_rounded, 'No sensors yet', 'Add your first sensor to start monitoring.'),
      const SizedBox(height: 4),
      AppButton('Add a sensor', kind: BtnKind.secondary, icon: Icons.qr_code_scanner_rounded, onPressed: () => context.push('/add-sensor')),
    ];
  }
}
