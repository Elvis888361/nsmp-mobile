import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../format.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Pal.of(context);
    final wq = ref.watch(walletProvider);
    final lq = ref.watch(ledgerProvider);
    final d = wq.value;
    return AppScreen(
      title: 'Wallet', sub: 'Pay once, stay monitored',
      child: RefreshIndicator(
        onRefresh: () async { ref.invalidate(ledgerProvider); ref.invalidate(walletProvider); await ref.read(walletProvider.future); },
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
          if (wq.hasError && d == null) Banner2(errText(wq.error!), Tone.warn),
          if (d != null) ...[
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: p.navy, borderRadius: BorderRadius.circular(24)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Balance', style: TextStyle(color: Color(0xFFC9D6EE), fontSize: 14, fontWeight: FontWeight.w600)),
                Text(kes(d.balanceCents), style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Pill(d.status == 'arrears' ? 'In arrears' : d.status == 'low' ? 'Running low' : 'All good',
                    d.status == 'arrears' ? Tone.violet : d.status == 'low' ? Tone.warn : Tone.ok),
                const SizedBox(height: 10),
                Text('${d.sensors} sensors · ${kes(d.dailyCents)} a day${d.daysLeft != null && d.balanceCents > 0 ? ' · about ${d.daysLeft} days left' : ''}',
                    style: const TextStyle(color: Color(0xFFC9D6EE))),
              ]),
            ),
            const SizedBox(height: 12),
            if (d.status == 'arrears') ...[
              Banner2(d.blocksRenewal
                  ? 'Arrears are past the 14-day grace period and will block your licence renewal. Please top up.'
                  : 'Your sensors keep monitoring. Top up within 14 days to avoid problems with licence renewal.', Tone.violet),
              const SizedBox(height: 12),
            ],
            Text('Top up with M-Pesa', style: TextStyle(color: p.ink, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(spacing: 12, runSpacing: 12, children: [
              for (final c in d.options)
                SizedBox(
                  width: (MediaQuery.sizeOf(context).width - 32 - 12) / 2,
                  child: AppButton(kes(c), kind: BtnKind.secondary, onPressed: () => context.push('/topup?amount=$c')),
                ),
            ]),
            const SizedBox(height: 12),
            AppCard(
              onTap: () { Clipboard.setData(ClipboardData(text: d.paybill)); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account number copied'))); },
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Prefer the M-Pesa menu?', style: TextStyle(color: p.ink, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('Lipa na M-Pesa → Paybill, then use account number (tap to copy)', style: TextStyle(color: p.sub)),
                const SizedBox(height: 4),
                Text(d.paybill, style: TextStyle(color: p.navy, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 1)),
              ]),
            ),
          ],
          const SizedBox(height: 16),
          Text('Recent activity', style: TextStyle(color: p.ink, fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final e in lq.value ?? const [])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(e.kind == 'topup' ? 'Top-up received' : e.kind == 'charge' ? 'Daily monitoring' : 'Adjustment',
                          style: TextStyle(color: p.ink, fontWeight: FontWeight.w700)),
                      Text('${dayLabel(e.at)} · ${e.description}', style: TextStyle(color: p.sub, fontSize: 13)),
                    ]),
                  ),
                  Text('${e.amount > 0 ? '+' : '−'}${kes(e.amount.abs())}',
                      style: TextStyle(color: e.amount > 0 ? p.ok : p.ink, fontWeight: FontWeight.w800, fontSize: 16)),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}
