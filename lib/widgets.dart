import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme.dart';

enum Tone { ok, exc, warn, off, violet, navy }

(Color, Color) toneColors(Pal p, Tone t) => switch (t) {
      Tone.ok => (p.ok, p.okBg),
      Tone.exc => (p.exc, p.excBg),
      Tone.warn => (p.warn, p.warnBg),
      Tone.off => (p.off, p.offBg),
      Tone.violet => (p.violet, p.violetBg),
      Tone.navy => (p.navy, p.offBg),
    };

class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? accent;
  final Color? border;
  final EdgeInsets padding;
  const AppCard({super.key, required this.child, this.onTap, this.accent, this.border, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final box = Container(
      decoration: BoxDecoration(
        color: p.card, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border ?? p.line, width: border != null ? 2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (accent != null) Container(width: 5, color: accent),
          Expanded(child: Padding(padding: padding, child: child)),
        ]),
      ),
    );
    if (onTap == null) return box;
    return Semantics(
      button: true,
      child: GestureDetector(onTap: () { HapticFeedback.selectionClick(); onTap!(); }, behavior: HitTestBehavior.opaque, child: box),
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Tone tone;
  final IconData? icon;
  const Pill(this.text, this.tone, {super.key, this.icon});
  @override
  Widget build(BuildContext context) {
    final (fg, bg) = toneColors(Pal.of(context), tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 4)],
        Text(text, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

/// State is always icon + word + colour, never colour alone.
class StatePill extends StatelessWidget {
  final String state;
  const StatePill(this.state, {super.key});
  @override
  Widget build(BuildContext context) => switch (state) {
        'excursion' => const Pill('Out of range', Tone.exc, icon: Icons.warning_rounded),
        'offline' => const Pill('Offline', Tone.off, icon: Icons.cloud_off_rounded),
        'in_range' => const Pill('In range', Tone.ok, icon: Icons.check_circle_rounded),
        _ => const Pill('Waiting', Tone.off, icon: Icons.help_rounded),
      };
}

enum BtnKind { primary, secondary, danger }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final BtnKind kind;
  final bool loading;
  final IconData? icon;
  const AppButton(this.label, {super.key, this.onPressed, this.kind = BtnKind.primary, this.loading = false, this.icon});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final bg = switch (kind) { BtnKind.primary => p.gold, BtnKind.danger => p.exc, _ => Colors.transparent };
    final fg = switch (kind) { BtnKind.primary => const Color(0xFF0B2A5B), BtnKind.danger => Colors.white, _ => p.navy };
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: onPressed == null ? 0.45 : 1,
      child: Material(
        color: bg, borderRadius: BorderRadius.circular(12),
        shape: kind == BtnKind.secondary ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: p.navy, width: 1.5)) : null,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: enabled ? () { HapticFeedback.lightImpact(); onPressed!(); } : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Center(
              child: loading
                  ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: fg))
                  : Row(mainAxisSize: MainAxisSize.min, children: [
                      if (icon != null) ...[Icon(icon, size: 20, color: fg), const SizedBox(width: 8)],
                      Text(label, style: TextStyle(color: fg, fontSize: 17, fontWeight: FontWeight.w800)),
                    ]),
            ),
          ),
        ),
      ),
    );
  }
}

class Banner2 extends StatelessWidget {
  final String text;
  final Tone tone;
  const Banner2(this.text, this.tone, {super.key});
  @override
  Widget build(BuildContext context) {
    final (fg, bg) = toneColors(Pal.of(context), tone);
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(text, style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 14)),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, text;
  const EmptyState(this.icon, this.title, this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.all(36),
      child: Column(children: [
        Icon(icon, size: 44, color: p.ok),
        const SizedBox(height: 8),
        Text(title, style: TextStyle(color: p.ink, fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(text, textAlign: TextAlign.center, style: TextStyle(color: p.sub, fontSize: 15)),
      ]),
    );
  }
}

/// Page scaffold with a big title, like the prototype.
class AppScreen extends StatelessWidget {
  final String title;
  final String? sub;
  final Widget? trailing;
  final Widget child;
  const AppScreen({super.key, required this.title, this.sub, this.trailing, required this.child});
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Semantics(header: true, child: Text(title, style: TextStyle(color: p.ink, fontSize: 26, fontWeight: FontWeight.w800))),
                  if (sub != null) Text(sub!, style: TextStyle(color: p.sub, fontSize: 14)),
                ]),
              ),
              if (trailing != null) trailing!,
            ]),
          ),
          Expanded(child: child),
        ]),
      ),
    );
  }
}

class LabeledField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboard;
  final String? hint;
  final TextCapitalization caps;
  final int maxLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  const LabeledField(this.label, this.controller,
      {super.key, this.keyboard, this.hint, this.caps = TextCapitalization.none, this.maxLines = 1, this.maxLength, this.onChanged});
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(color: p.ink, fontWeight: FontWeight.w700, fontSize: 14)),
      const SizedBox(height: 6),
      TextField(
        controller: controller, keyboardType: keyboard, textCapitalization: caps, maxLines: maxLines, maxLength: maxLength,
        onChanged: onChanged, style: const TextStyle(fontSize: 17), decoration: InputDecoration(hintText: hint, counterText: ''),
      ),
    ]);
  }
}

class Choice extends StatelessWidget {
  final String title;
  final String? sub;
  final bool selected;
  final VoidCallback onTap;
  const Choice(this.title, this.selected, this.onTap, {super.key, this.sub});
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true, selected: selected, button: true,
      child: GestureDetector(
        onTap: onTap, behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: p.card, borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? p.gold : p.line, width: 2),
          ),
          child: Row(children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? p.navy : p.sub),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyle(color: p.ink, fontSize: 16, fontWeight: FontWeight.w600)),
                if (sub != null) Text(sub!, style: TextStyle(color: p.sub, fontSize: 13)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

String errText(Object e) => e is Exception ? e.toString() : 'Something went wrong. Please try again.';
