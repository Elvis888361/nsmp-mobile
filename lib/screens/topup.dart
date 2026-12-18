import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../api.dart';
import '../format.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets.dart';

enum _Phase { form, waiting, received, failed }

class TopUpScreen extends ConsumerStatefulWidget {
  final int cents;
  const TopUpScreen(this.cents, {super.key});
  @override
  ConsumerState<TopUpScreen> createState() => _S();
}

class _S extends ConsumerState<TopUpScreen> {
  late final phone = TextEditingController(text: ref.read(sessionProvider).me?.phone ?? '');
  _Phase phase = _Phase.form;
  String? err, tx;
  bool dev = false, busy = false;
  Timer? timer;

  @override
  void dispose() { timer?.cancel(); super.dispose(); }

  Future<void> start() async {
    setState(() { err = null; busy = true; });
    try {
      final id = ref.read(premisesIdProvider);
      final r = await Api.i.post('/premises/$id/topups', body: {'amount_cents': widget.cents, 'phone': phone.text});
      tx = r['id']; dev = r['dev_hint'] != null;
      setState(() => phase = _Phase.waiting);
      timer = Timer.periodic(const Duration(seconds: 3), (_) async {
        try {
          final s = await Api.i.get('/topups/$tx');
          if (s['status'] == 'success') { timer?.cancel(); refreshAll(ref); if (mounted) setState(() => phase = _Phase.received); }
          if (s['status'] == 'failed') { timer?.cancel(); if (mounted) setState(() => phase = _Phase.failed); }
        } catch (_) {/* keep polling through blips */}
      });
    } catch (e) {
      setState(() => err = errText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return AppScreen(
      title: 'Top up wallet', sub: kes(widget.cents),
      trailing: IconButton(icon: const Icon(Icons.close_rounded, size: 28), tooltip: 'Close', onPressed: () => context.pop()),
      child: ListView(padding: const EdgeInsets.all(16), children: switch (phase) {
        _Phase.form => [
            if (err != null) ...[Banner2(err!, Tone.exc), const SizedBox(height: 12)],
            LabeledField('M-Pesa phone number', phone, keyboard: TextInputType.phone),
            const SizedBox(height: 16),
            AppButton('Pay ${kes(widget.cents)}', icon: Icons.phone_android_rounded, onPressed: start, loading: busy),
            const SizedBox(height: 12),
            AppButton('Cancel', kind: BtnKind.secondary, onPressed: () => context.pop()),
          ],
        _Phase.waiting => [
            AppCard(
              child: Column(children: [
                const SizedBox(height: 12),
                Icon(Icons.phone_android_rounded, size: 56, color: p.navy),
                const SizedBox(height: 8),
                Text('Check your phone', style: TextStyle(color: p.ink, fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('Enter your M-Pesa PIN to pay ${kes(widget.cents)}. This screen updates by itself.', textAlign: TextAlign.center, style: TextStyle(color: p.sub, fontSize: 16)),
                const SizedBox(height: 12),
              ]),
            ),
            if (dev) ...[
              const SizedBox(height: 12),
              AppButton('Simulate payment (dev only)', kind: BtnKind.secondary, onPressed: () => Api.i.post('/topups/$tx/simulate-pay').catchError((_) => null)),
            ],
          ],
        _Phase.received => [
            const SizedBox(height: 24),
            Center(child: CircleAvatar(radius: 48, backgroundColor: p.okBg, child: Icon(Icons.check_rounded, size: 56, color: p.ok))),
            const SizedBox(height: 12),
            Center(child: Text('Payment received', style: TextStyle(color: p.ink, fontSize: 26, fontWeight: FontWeight.w800))),
            Center(child: Text('${kes(widget.cents)} added to your wallet.', style: TextStyle(color: p.sub, fontSize: 16))),
            const SizedBox(height: 24),
            AppButton('Done', onPressed: () => context.pop()),
          ],
        _Phase.failed => [
            const Banner2("The payment didn't go through. You haven't been charged.", Tone.exc),
            const SizedBox(height: 12),
            AppButton('Try again', onPressed: () => setState(() => phase = _Phase.form)),
          ],
      }),
    );
  }
}
