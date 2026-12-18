import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../chart.dart';
import '../format.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets.dart';

class SensorScreen extends ConsumerStatefulWidget {
  final String id;
  const SensorScreen(this.id, {super.key});
  @override
  ConsumerState<SensorScreen> createState() => _S();
}

class _S extends ConsumerState<SensorScreen> {
  String period = '12h';
  static const periods = {'12h': '12 hours', '7d': '7 days', '30d': '30 days'};

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final q = ref.watch(seriesProvider((id: widget.id, period: period)));
    final d = q.value;
    final u = d?.unit;
    final bad = u?.state == 'excursion';
    return AppScreen(
      title: u?.name ?? 'Sensor',
      sub: u == null ? null : 'Safe range ${u.safeRange}',
      trailing: IconButton(icon: const Icon(Icons.close_rounded, size: 28), tooltip: 'Close', onPressed: () => context.pop()),
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
        if (q.hasError && d == null) Banner2(errText(q.error!), Tone.warn),
        if (u != null) ...[
          AppCard(
            accent: bad ? p.exc : u.state == 'offline' ? p.off : p.ok,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(temp(u.lastValue), style: TextStyle(color: bad ? p.exc : p.ink, fontSize: 48, fontWeight: FontWeight.w800)),
                const SizedBox(width: 12),
                Padding(padding: const EdgeInsets.only(bottom: 10), child: StatePill(u.state)),
              ]),
              if (bad) Text('Out of range for ${since(u.outOfRangeSince)}', style: TextStyle(color: p.exc, fontWeight: FontWeight.w700)),
            ]),
          ),
          const SizedBox(height: 12),
        ],
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: p.offBg, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            for (final e in periods.entries)
              Expanded(
                child: Semantics(
                  selected: period == e.key, button: true,
                  child: GestureDetector(
                    onTap: () => setState(() => period = e.key),
                    child: Container(
                      height: 44, alignment: Alignment.center,
                      decoration: BoxDecoration(color: period == e.key ? p.card : null, borderRadius: BorderRadius.circular(8)),
                      child: Text(e.value, style: TextStyle(color: period == e.key ? p.navy : p.sub, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: u == null
              ? Text('Loading chart…', style: TextStyle(color: p.sub))
              : TempChart(points: d!.points, min: u.minTemp, max: u.maxTemp),
        ),
        if (d?.timeInRange != null) ...[
          const SizedBox(height: 12),
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Time in range, last ${periods[period]}', style: TextStyle(color: p.sub)),
              Text('${d!.timeInRange}%', style: TextStyle(color: d.timeInRange! >= 99 ? p.ok : p.warn, fontSize: 32, fontWeight: FontWeight.w800)),
            ]),
          ),
        ],
        if (bad) ...[
          const SizedBox(height: 16),
          AppButton('Respond to alarm', icon: Icons.campaign_rounded, onPressed: () => context.push('/respond/${widget.id}')),
        ],
      ]),
    );
  }
}
