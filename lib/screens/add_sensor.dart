import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../api.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets.dart';

class AddSensorScreen extends ConsumerStatefulWidget {
  const AddSensorScreen({super.key});
  @override
  ConsumerState<AddSensorScreen> createState() => _S();
}

class _S extends ConsumerState<AddSensorScreen> {
  final serial = TextEditingController(), name = TextEditingController();
  String? cat, err;
  bool scanning = false, busy = false, done = false;

  bool get valid => serial.text.trim().isNotEmpty && name.text.trim().isNotEmpty && cat != null;

  Future<void> save() async {
    setState(() { err = null; busy = true; });
    try {
      final id = ref.read(premisesIdProvider);
      await Api.i.post('/premises/$id/sensors', body: {'serial': serial.text.trim(), 'name': name.text.trim(), 'category': cat});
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
    final cats = ref.watch(categoriesProvider).value ?? const [];
    if (done) {
      return AppScreen(title: 'Sensor added', child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Banner2('${name.text} is set up. Readings will appear within a few minutes.', Tone.ok),
          const SizedBox(height: 16),
          AppButton('Done', onPressed: () => context.pop()),
        ]),
      ));
    }
    return AppScreen(
      title: 'Add a sensor', sub: 'Scan the QR code on the device',
      trailing: IconButton(icon: const Icon(Icons.close_rounded, size: 28), tooltip: 'Close', onPressed: () => context.pop()),
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
        if (scanning)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              height: 280,
              child: MobileScanner(
                onDetect: (cap) {
                  final v = cap.barcodes.firstOrNull?.rawValue;
                  if (v != null && mounted) setState(() { serial.text = v.split('/').last.trim().toUpperCase(); scanning = false; });
                },
                errorBuilder: (c, e) => Center(child: Text('Camera unavailable. Type the code instead.', style: TextStyle(color: p.sub))),
              ),
            ),
          )
        else
          AppButton(serial.text.isEmpty ? 'Scan QR code' : 'Scanned ${serial.text}',
              icon: Icons.qr_code_scanner_rounded, kind: serial.text.isEmpty ? BtnKind.primary : BtnKind.secondary,
              onPressed: () => setState(() => scanning = true)),
        const SizedBox(height: 16),
        LabeledField('Or type the code on the label', serial, hint: 'TH1-NEW001', caps: TextCapitalization.characters, onChanged: (_) => setState(() {})),
        const SizedBox(height: 16),
        LabeledField('What is it monitoring?', name, hint: 'e.g. Insulin fridge', onChanged: (_) => setState(() {})),
        const SizedBox(height: 16),
        Text('Storage type', style: TextStyle(color: p.ink, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        for (final c in cats) Padding(padding: const EdgeInsets.only(bottom: 8), child: Choice(c.name, cat == c.id, () => setState(() => cat = c.id), sub: 'Safe range ${c.safeRange}')),
        if (err != null) ...[const SizedBox(height: 8), Banner2(err!, Tone.exc)],
        const SizedBox(height: 12),
        AppButton('Add sensor', onPressed: valid ? save : null, loading: busy),
        const SizedBox(height: 12),
        AppButton('Cancel', kind: BtnKind.secondary, onPressed: () => context.pop()),
      ]),
    );
  }
}
