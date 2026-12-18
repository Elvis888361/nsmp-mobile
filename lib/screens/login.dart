import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _S();
}

class _S extends ConsumerState<LoginScreen> {
  final licence = TextEditingController(), phone = TextEditingController(), code = TextEditingController();
  bool codeStep = false, busy = false;
  String? err, hint;

  Future<void> request() async {
    setState(() => err = null);
    if (licence.text.trim().isEmpty || phone.text.replaceAll(RegExp(r'\D'), '').length < 9) {
      return setState(() => err = 'Enter your licence number and the phone number registered with PPB.');
    }
    setState(() => busy = true);
    try {
      final r = await Api.i.post('/auth/app/request-otp', auth: false, body: {'licence_number': licence.text.trim(), 'phone': phone.text.trim()});
      setState(() { hint = r['dev_code'] != null ? 'Dev code: ${r['dev_code']}' : null; codeStep = true; });
    } catch (e) {
      setState(() => err = errText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> verify() async {
    setState(() { err = null; busy = true; });
    try {
      final r = await Api.i.post('/auth/app/verify', auth: false,
          body: {'licence_number': licence.text.trim(), 'phone': phone.text.trim(), 'code': code.text});
      await ref.read(sessionProvider.notifier).signIn(r['access'], r['refresh']);
    } on ApiError catch (e) {
      setState(() => err = e.code.startsWith('otp') ? "That code isn't right or has expired. Request a new one." : e.message);
    } catch (e) {
      setState(() => err = errText(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const SizedBox(height: 28),
          Center(
            child: Container(
              width: 76, height: 76,
              decoration: BoxDecoration(color: p.navy, borderRadius: BorderRadius.circular(22), border: Border(bottom: BorderSide(color: p.gold, width: 5))),
              child: const Icon(Icons.thermostat_rounded, color: Colors.white, size: 42),
            ),
          ),
          const SizedBox(height: 14),
          Center(child: Text('NSMP Pharmacy', style: TextStyle(color: p.ink, fontSize: 28, fontWeight: FontWeight.w800))),
          const SizedBox(height: 6),
          Text("Keep your medicines at the right temperature. We'll tell you the moment something needs your attention.",
              textAlign: TextAlign.center, style: TextStyle(color: p.sub, fontSize: 15)),
          const SizedBox(height: 24),
          if (err != null) ...[Banner2(err!, Tone.exc), const SizedBox(height: 16)],
          if (!codeStep) ...[
            LabeledField('Premises licence number', licence, hint: 'PPB/RP/2019/04412', caps: TextCapitalization.characters),
            const SizedBox(height: 16),
            LabeledField('Phone number', phone, keyboard: TextInputType.phone, hint: '0712 345 678'),
            const SizedBox(height: 20),
            AppButton('Send me a code', onPressed: request, loading: busy),
          ] else ...[
            Text('We sent a 6-digit code by SMS to ${phone.text}. It works for 10 minutes.', style: TextStyle(color: p.sub, fontSize: 15)),
            if (hint != null) ...[const SizedBox(height: 12), Banner2(hint!, Tone.warn)],
            const SizedBox(height: 16),
            LabeledField('6-digit code', code, keyboard: TextInputType.number, maxLength: 6, onChanged: (_) => setState(() {})),
            const SizedBox(height: 20),
            AppButton('Sign in', onPressed: code.text.length == 6 ? verify : null, loading: busy),
            const SizedBox(height: 12),
            AppButton('Use a different number', kind: BtnKind.secondary, onPressed: () => setState(() { codeStep = false; code.clear(); err = null; })),
          ],
        ]),
      ),
    );
  }
}
