import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/app_state.dart';

class Palette {
  static const teal = Color(0xFF14574F);
  static const ink = Color(0xFF183A36);
  static const muted = Color(0xFF4D625D);
  static const cream = Color(0xFFFAF8F2);
  static const mint = Color(0xFFE9F2EC);
  static const gold = Color(0xFFE3BE69);
  static const border = Color(0xFFCAD7CF);
  static const error = Color(0xFF962E2E);
}

ThemeData travelTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Roboto',
    colorScheme: ColorScheme.fromSeed(seedColor: Palette.teal),
  );
  return base.copyWith(
    scaffoldBackgroundColor: Palette.cream,
    colorScheme: base.colorScheme.copyWith(
      primary: Palette.teal,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: Palette.ink,
      error: Palette.error,
    ),
    textTheme: base.textTheme
        .apply(bodyColor: Palette.ink, displayColor: Palette.ink)
        .copyWith(
          bodyLarge: const TextStyle(
            fontSize: 19,
            height: 1.5,
            color: Palette.ink,
          ),
          bodyMedium: const TextStyle(
            fontSize: 18,
            height: 1.5,
            color: Palette.ink,
          ),
          bodySmall: const TextStyle(
            fontSize: 16,
            height: 1.5,
            color: Palette.muted,
          ),
          titleLarge: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            height: 1.25,
            color: Palette.ink,
          ),
          titleMedium: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1.35,
            color: Palette.ink,
          ),
          headlineMedium: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            height: 1.2,
            color: Palette.ink,
          ),
          labelLarge: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        )
        .apply(fontFamily: 'Roboto'),
    appBarTheme: const AppBarTheme(
      backgroundColor: Palette.cream,
      foregroundColor: Palette.ink,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      toolbarHeight: 72,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(56, 58),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 17),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(56, 58),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 17),
        side: const BorderSide(color: Palette.teal),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(56, 56),
        padding: const EdgeInsets.all(12),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.all(18),
      labelStyle: const TextStyle(fontSize: 18, color: Palette.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF728A80)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF728A80)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Palette.teal, width: 2),
      ),
      errorMaxLines: 4,
    ),
    dividerTheme: const DividerThemeData(color: Palette.border, space: 30),
  );
}

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children, this.padding = 24});
  final List<Widget> children;
  final double padding;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(padding: EdgeInsets.all(padding), children: children),
      ),
    ),
  );
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.color = Colors.white,
  });
  final Widget child;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 18),
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Palette.border),
    ),
    child: child,
  );
}

class Heading extends StatelessWidget {
  const Heading(this.title, this.subtitle, {super.key});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 26),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
        ),
        const SizedBox(height: 10),
        Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
      ],
    ),
  );
}

class Notice extends StatelessWidget {
  const Notice(this.text, {super.key, this.error = false});
  final String text;
  final bool error;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: SurfaceCard(
      color: error ? const Color(0xFFFFEBE7) : Palette.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            error ? Icons.error_outline_rounded : Icons.info_outline_rounded,
            color: error ? Palette.error : Palette.teal,
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: TextStyle(color: error ? Palette.error : Palette.ink),
          ),
        ],
      ),
    ),
  );
}

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon = Icons.arrow_forward_rounded,
    this.busy = false,
    this.secondary = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData icon;
  final bool busy;
  final bool secondary;
  @override
  Widget build(BuildContext context) {
    final child = Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        if (busy)
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else
          Icon(icon),
        Text(label, textAlign: TextAlign.center),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SizedBox(
        width: double.infinity,
        child: secondary
            ? OutlinedButton(onPressed: busy ? null : onPressed, child: child)
            : FilledButton(onPressed: busy ? null : onPressed, child: child),
      ),
    );
  }
}

class Fact extends StatelessWidget {
  const Fact(this.label, this.value, {super.key});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 3),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    ),
  );
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.value, {super.key});
  final String value;
  @override
  Widget build(BuildContext context) {
    final text = switch (value) {
      'confirmed' => context.t('Confirmed', 'Disahkan'),
      'cancelled' => context.t('Cancelled', 'Dibatalkan'),
      'draft' => context.t('Draft plan', 'Draf pelan'),
      'saved' => context.t('Saved plan', 'Pelan disimpan'),
      'failed' => context.t('Unsuccessful', 'Tidak berjaya'),
      _ => context.t('Needs checking', 'Perlu disemak'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Palette.mint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Palette.ink,
        ),
      ),
    );
  }
}

class AsyncContent<T> extends StatelessWidget {
  const AsyncContent({
    super.key,
    required this.future,
    required this.retry,
    required this.builder,
  });
  final Future<T> future;
  final VoidCallback retry;
  final Widget Function(T) builder;
  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              Text(
                context.t(
                  'Loading. Please wait…',
                  'Sedang dimuatkan. Sila tunggu…',
                ),
              ),
            ],
          ),
        );
      }
      if (snapshot.hasError) {
        return Column(
          children: [
            Notice(friendlyError(context, snapshot.error!), error: true),
            ActionButton(
              context.t('Try again', 'Cuba lagi'),
              onPressed: retry,
              icon: Icons.refresh_rounded,
            ),
          ],
        );
      }
      return builder(snapshot.data as T);
    },
  );
}

String friendlyError(BuildContext context, Object error) {
  if (error is ApiException) {
    if (context.app.malay) {
      if (error.status == 429) {
        return 'Terlalu banyak permintaan. Tunggu ${error.retryAfter?.inSeconds ?? 60} saat dan cuba lagi.';
      }
      if (error.status == 401) {
        return 'Sesi telah tamat. Sila log masuk semula.';
      }
      if (error.status == null) {
        return 'Sambungan terganggu. Semak sambungan anda dan cuba lagi.';
      }
      if ((error.status ?? 0) >= 500) {
        return 'Perkhidmatan tidak tersedia buat sementara waktu. Sila cuba lagi.';
      }
    }
    return error.message;
  }
  return context.t(
    'Something went wrong. Please try again.',
    'Sesuatu tidak kena. Sila cuba lagi.',
  );
}

Future<bool> confirmAction(
  BuildContext context,
  String title,
  String message,
  String action,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(message)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(context.t('Go back', 'Kembali')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

String money(dynamic amount) => 'RM ${amount ?? '0.00'}';
String dateLabel(dynamic value) {
  final date = DateTime.tryParse('$value');
  if (date == null) return '—';
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

String isoDate(DateTime value) =>
    '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
String? requiredText(String? value) => value == null || value.trim().isEmpty
    ? 'Please complete this field / Sila isi ruangan ini.'
    : null;
String? emailValidator(String? value) =>
    value != null &&
        RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value.trim())
    ? null
    : 'Enter a valid email / Masukkan e-mel yang sah.';

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.enabled = true,
    this.newPassword = false,
  });
  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final bool newPassword;
  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool hidden = true;
  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    enabled: widget.enabled,
    obscureText: hidden,
    autocorrect: false,
    enableSuggestions: false,
    autofillHints: [
      widget.newPassword ? AutofillHints.newPassword : AutofillHints.password,
    ],
    validator: widget.validator,
    decoration: InputDecoration(
      labelText: widget.label,
      suffixIcon: IconButton(
        tooltip: hidden
            ? context.t('Show password', 'Tunjuk kata laluan')
            : context.t('Hide password', 'Sembunyikan kata laluan'),
        onPressed: () => setState(() => hidden = !hidden),
        icon: Icon(
          hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
      ),
    ),
  );
}

/// "14:05" from an ISO date-time; local airport times are kept as given.
String timeLabel(dynamic value) {
  final date = DateTime.tryParse('$value');
  if (date == null) return '—';
  return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

/// "25/11/2026 14:05"
String dateTimeLabel(dynamic value) => DateTime.tryParse('$value') == null
    ? '—'
    : '${dateLabel(value)} ${timeLabel(value)}';
