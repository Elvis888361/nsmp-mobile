import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../api.dart';
import '../format.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets.dart';

const _actions = {
  'moved_stock': 'I moved the stock to another fridge',
  'door_closed': 'The door was open and is now closed',
  'power_backup': 'Power cut — backup is on',
  'technician': "I'm calling a technician",
  'other': 'Something else',
};

class RespondScreen extends ConsumerStatefulWidget {
  final String id;
  const RespondScreen(this.id, {super.key});
  @override
  ConsumerState<RespondScreen> createState() => _S();
}

class _S extends ConsumerState<RespondScreen> {
  String? action;
  final note = TextEditingController();
  bool busy = false, done = false;
  String? err;

  Future<void> send() async {
    setState(() { busy = true; err = null; });
    try {
      await Api.i.post('/storage-units/${widget.id}/respond', body: {'action': action, 'note': note.text});
      HapticFeedback.heavyImpact();
      refreshAll(ref);
      setState(() => done = true);
    } catch (e) {
      setState(() => err = errText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final u = ref.watch(seriesProvider((id: widget.id, period: '12h'))).value?.unit;
    if (done) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              CircleAvatar(radius: 48, backgroundColor: p.okBg, child: Icon(Icons.check_rounded, size: 56, color: p.ok)),
              const SizedBox(height: 16),
              Text('Response sent', style: TextStyle(color: p.ink, fontSize: 26, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text("Your county officer can see what you did. We'll tell you when ${u?.name ?? 'the sensor'} is back in range.",
                  textAlign: TextAlign.center, style: TextStyle(color: p.sub, fontSize: 16)),
              const SizedBox(height: 24),
              AppButton('Back to home', onPressed: () => context.go('/')),
            ]),
          ),
        ),
      );
    }
    return AppScreen(
      title: 'Respond to alarm', sub: u?.name,
      trailing: IconButton(icon: const Icon(Icons.close_rounded, size: 28), tooltip: 'Close', onPressed: () => context.pop()),
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
        if (u != null) ...[
          AppCard(
            accent: p.exc,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(temp(u.lastValue), style: TextStyle(color: p.exc, fontSize: 30, fontWeight: FontWeight.w800)),
              Text('Safe range ${u.safeRange}${u.outOfRangeSince != null ? ' · out for ${since(u.outOfRangeSince)}' : ''}', style: TextStyle(color: p.sub)),
            ]),
          ),
          const SizedBox(height: 16),
        ],
        Text('What did you do?', style: TextStyle(color: p.ink, fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        for (final e in _actions.entries) Padding(padding: const EdgeInsets.only(bottom: 8), child: Choice(e.value, action == e.key, () => setState(() => action = e.key))),
        const SizedBox(height: 8),
        LabeledField('Note (optional)', note, hint: 'Anything the officer should know', maxLines: 3, maxLength: 300),
        if (err != null) ...[const SizedBox(height: 12), Banner2(err!, Tone.exc)],
        const SizedBox(height: 16),
        AppButton('Send response', onPressed: action == null ? null : send, loading: busy),
        const SizedBox(height: 12),
        AppButton('Cancel', kind: BtnKind.secondary, onPressed: () => context.pop()),
      ]),
    );
  }
}
