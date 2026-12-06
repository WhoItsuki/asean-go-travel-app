import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../ui/design.dart';
import 'preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final name = TextEditingController();
  final form = GlobalKey<FormState>();
  bool loaded = false;
  bool busy = false;
  String? error;
  String? success;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!loaded) {
      name.text = '${context.app.user?['name'] ?? ''}';
      loaded = true;
    }
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> action(Future<void> Function() fn, {String? message}) async {
    setState(() {
      busy = true;
      error = null;
      success = null;
    });
    try {
      await fn();
      if (mounted) setState(() => success = message);
    } catch (e) {
      if (mounted) setState(() => error = friendlyError(context, e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      Heading(
        context.t('Your profile', 'Profil anda'),
        context.t(
          'Make your travel companion feel right for you.',
          'Sesuaikan teman perjalanan anda.',
        ),
      ),
      if (error != null) Notice(error!, error: true),
      if (success != null) Notice(success!),
      SurfaceCard(
        child: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.account_circle_outlined,
                size: 52,
                color: Palette.teal,
              ),
              const SizedBox(height: 18),
              Fact(
                context.t('Email address', 'Alamat e-mel'),
                '${context.app.user?['email'] ?? ''}',
              ),
              TextFormField(
                controller: name,
                enabled: !busy,
                validator: requiredText,
                maxLength: 100,
                decoration: InputDecoration(
                  labelText: context.t('Your name', 'Nama anda'),
                ),
              ),
              const SizedBox(height: 18),
              ActionButton(
                context.t('Save profile', 'Simpan profil'),
                onPressed: () {
                  if (form.currentState!.validate()) {
                    action(
                      () =>
                          context.app.updateProfile({'name': name.text.trim()}),
                      message: context.t(
                        'Your profile has been saved.',
                        'Profil anda telah disimpan.',
                      ),
                    );
                  }
                },
                busy: busy,
                icon: Icons.check_rounded,
              ),
            ],
          ),
        ),
      ),
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.t('Reading & language', 'Bacaan & bahasa'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              isExpanded: true,
              key: ValueKey('language_${context.app.language}'),
              initialValue: context.app.language,
              decoration: InputDecoration(
                labelText: context.t('App language', 'Bahasa aplikasi'),
              ),
              items: const [
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'ms', child: Text('Bahasa Melayu')),
              ],
              onChanged: busy
                  ? null
                  : (value) => action(() => context.app.setLanguage(value!)),
            ),
            const SizedBox(height: 22),
            DropdownButtonFormField<double>(
              key: ValueKey('size_${context.app.textSize}'),
              initialValue: context.app.textSize,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: context.t('Text size', 'Saiz teks'),
              ),
              items: [
                DropdownMenuItem(
                  value: 1,
                  child: Text(context.t('Comfortable (100%)', 'Selesa (100%)')),
                ),
                DropdownMenuItem(
                  value: 1.25,
                  child: Text(context.t('Larger (125%)', 'Lebih besar (125%)')),
                ),
                DropdownMenuItem(
                  value: 1.5,
                  child: Text(
                    context.t('Extra large (150%)', 'Sangat besar (150%)'),
                  ),
                ),
                DropdownMenuItem(
                  value: 2,
                  child: Text(context.t('Largest (200%)', 'Terbesar (200%)')),
                ),
              ],
              onChanged: busy
                  ? null
                  : (value) => action(() => context.app.setTextSize(value!)),
            ),
            const SizedBox(height: 20),
            Text(
              context.t(
                'Your device’s text-size setting is also respected. Existing itineraries keep the language used when they were created.',
                'Tetapan saiz teks peranti anda juga digunakan. Jadual sedia ada mengekalkan bahasa semasa ia dicipta.',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.t('Account security', 'Keselamatan akaun'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            ActionButton(
              context.t('Change password', 'Tukar kata laluan'),
              onPressed: busy
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AccountUpdateScreen(),
                      ),
                    ),
              secondary: true,
              icon: Icons.lock_outline,
            ),
            ActionButton(
              context.t('Change email address', 'Tukar alamat e-mel'),
              onPressed: busy
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const AccountUpdateScreen(emailMode: true),
                      ),
                    ),
              secondary: true,
              icon: Icons.mail_outline,
            ),
            Text(
              context.app.user?['email_verified_at'] != null
                  ? context.t('Email verified', 'E-mel disahkan')
                  : context.t('Email not yet verified', 'E-mel belum disahkan'),
            ),
            if (context.app.user?['email_verified_at'] == null)
              TextButton(
                onPressed: busy
                    ? null
                    : () => action(
                        () async {
                          await context.app.repository.api.request(
                            'POST',
                            'auth/email/verification-notification',
                          );
                        },
                        message: context.t(
                          'A verification link has been requested. Open it to verify your email.',
                          'Pautan pengesahan telah diminta. Bukanya untuk mengesahkan e-mel.',
                        ),
                      ),
                child: Text(
                  context.t(
                    'Request verification link',
                    'Minta pautan pengesahan',
                  ),
                ),
              ),
          ],
        ),
      ),
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.t('Travel preferences', 'Pilihan perjalanan'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(
              preferencesSummary(
                context,
                copyPreferences(context.app.user?['travel_preferences']),
              ),
            ),
            const SizedBox(height: 16),
            ActionButton(
              context.t('Edit travel preferences', 'Ubah pilihan perjalanan'),
              onPressed: busy
                  ? null
                  : () async {
                      final message = context.t(
                        'Your travel preferences have been saved.',
                        'Pilihan perjalanan anda telah disimpan.',
                      );
                      final initial = copyPreferences(
                        context.app.user?['travel_preferences'],
                      );
                      final saved = await Navigator.push<Json>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PreferencesScreen(
                            initial: initial,
                            saveToProfile: true,
                          ),
                        ),
                      );
                      if (saved != null && mounted) {
                        setState(() => success = message);
                      }
                    },
              secondary: true,
              icon: Icons.tune_rounded,
            ),
          ],
        ),
      ),
      ActionButton(
        context.t('Sign out', 'Log keluar'),
        onPressed: busy
            ? null
            : () async {
                final app = context.app;
                if (await confirmAction(
                      context,
                      context.t('Sign out?', 'Log keluar?'),
                      context.t(
                        'Your saved trips and bookings will stay in your account.',
                        'Pelan dan tempahan anda kekal dalam akaun.',
                      ),
                      context.t('Sign out', 'Log keluar'),
                    ) &&
                    mounted) {
                  await action(app.signOut);
                }
              },
        secondary: true,
        icon: Icons.logout_rounded,
      ),
    ],
  );
}

class AccountUpdateScreen extends StatefulWidget {
  const AccountUpdateScreen({super.key, this.emailMode = false});
  final bool emailMode;
  @override
  State<AccountUpdateScreen> createState() => _AccountUpdateScreenState();
}

class _AccountUpdateScreenState extends State<AccountUpdateScreen> {
  final form = GlobalKey<FormState>();
  final current = TextEditingController();
  final value = TextEditingController();
  final confirmation = TextEditingController();
  bool busy = false;
  String? error;
  bool saved = false;
  @override
  void dispose() {
    for (final c in [current, value, confirmation]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
      saved = false;
    });
    try {
      await context.app.updateProfile({
        'current_password': current.text,
        if (widget.emailMode)
          'email': value.text.trim()
        else ...{
          'password': value.text,
          'password_confirmation': confirmation.text,
        },
      });
      if (mounted) {
        current.clear();
        value.clear();
        confirmation.clear();
        setState(() => saved = true);
      }
    } catch (e) {
      if (mounted) setState(() => error = friendlyError(context, e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.emailMode
            ? context.t('Change email', 'Tukar e-mel')
            : context.t('Change password', 'Tukar kata laluan'),
      ),
    ),
    body: PageBody(
      children: [
        Heading(
          context.t('Keep your account secure', 'Lindungi akaun anda'),
          context.t(
            'Your current password is needed to confirm this change.',
            'Kata laluan semasa diperlukan untuk mengesahkan perubahan ini.',
          ),
        ),
        if (error != null) Notice(error!, error: true),
        if (saved)
          Notice(
            widget.emailMode
                ? context.t(
                    'Email updated. Request a new verification link from your profile.',
                    'E-mel dikemas kini. Minta pautan pengesahan baharu daripada profil.',
                  )
                : context.t(
                    'Password changed. Other devices have been signed out.',
                    'Kata laluan ditukar. Peranti lain telah dilog keluar.',
                  ),
          ),
        Form(
          key: form,
          child: Column(
            children: [
              PasswordField(
                controller: current,
                enabled: !busy,
                label: context.t('Current password', 'Kata laluan semasa'),
                validator: requiredText,
              ),
              const SizedBox(height: 22),
              if (widget.emailMode)
                TextFormField(
                  controller: value,
                  enabled: !busy,
                  keyboardType: TextInputType.emailAddress,
                  validator: emailValidator,
                  decoration: InputDecoration(
                    labelText: context.t(
                      'New email address',
                      'Alamat e-mel baharu',
                    ),
                  ),
                )
              else ...[
                PasswordField(
                  controller: value,
                  enabled: !busy,
                  newPassword: true,
                  label: context.t('New password', 'Kata laluan baharu'),
                  validator: (v) => (v?.length ?? 0) >= 8
                      ? null
                      : context.t(
                          'Use at least 8 characters.',
                          'Gunakan sekurang-kurangnya 8 aksara.',
                        ),
                ),
                const SizedBox(height: 22),
                PasswordField(
                  controller: confirmation,
                  enabled: !busy,
                  newPassword: true,
                  label: context.t(
                    'Confirm new password',
                    'Sahkan kata laluan baharu',
                  ),
                  validator: (v) => v == value.text
                      ? null
                      : context.t(
                          'Passwords do not match.',
                          'Kata laluan tidak sepadan.',
                        ),
                ),
              ],
              const SizedBox(height: 28),
              ActionButton(
                context.t('Save changes', 'Simpan perubahan'),
                onPressed: submit,
                busy: busy,
                icon: Icons.check_rounded,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
