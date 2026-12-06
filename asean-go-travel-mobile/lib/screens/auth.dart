import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../ui/city_image.dart';
import '../ui/design.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  bool register = false;
  bool busy = false;
  String? error;
  @override
  void dispose() {
    for (final c in [name, email, password, confirmation]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    final app = context.app;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final user = register
          ? await app.repository.register(
              name: name.text,
              email: email.text,
              password: password.text,
              confirmation: confirmation.text,
              language: app.language,
            )
          : await app.repository.signIn(email.text, password.text);
      if (mounted) app.authenticated(user);
    } catch (e) {
      if (mounted) setState(() => error = friendlyError(context, e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PageBody(
      children: [
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(Icons.explore_rounded, size: 38, color: Palette.teal),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'ASEAN Go Travel',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SurfaceCard(
          color: Palette.teal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SceneImage(
                'hero',
                alignment: const Alignment(0, -0.5),
                label: context.t(
                  'Illustration of a plane flying between islands',
                  'Ilustrasi kapal terbang di antara pulau',
                ),
                height: 110,
              ),
              Text(
                context.t(
                  'A little adventure.\nAt your own pace.',
                  'Pengembaraan santai.\nMengikut rentak anda.',
                ),
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium!.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 14),
              Text(
                context.t(
                  'Thoughtful travel plans, with room to rest.',
                  'Pelan perjalanan yang teliti, dengan masa untuk berehat.',
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: 12,
          children: [
            TextButton(
              onPressed: busy ? null : () => changeLanguage('en'),
              child: Text(
                context.app.language == 'en' ? 'English (selected)' : 'English',
              ),
            ),
            TextButton(
              onPressed: busy ? null : () => changeLanguage('ms'),
              child: Text(
                context.app.malay ? 'Bahasa Melayu (dipilih)' : 'Bahasa Melayu',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Heading(
          register
              ? context.t('Create your account', 'Daftar akaun anda')
              : context.t('Welcome back', 'Selamat kembali'),
          register
              ? context.t(
                  'Save your plans and travel preferences.',
                  'Simpan pelan dan pilihan perjalanan anda.',
                )
              : context.t(
                  'Sign in to plan your next journey.',
                  'Log masuk untuk merancang perjalanan anda.',
                ),
        ),
        if (error != null) Notice(error!, error: true),
        Form(
          key: form,
          child: AutofillGroup(
            child: Column(
              children: [
                if (register) ...[
                  TextFormField(
                    controller: name,
                    enabled: !busy,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.name],
                    decoration: InputDecoration(
                      labelText: context.t('Full name', 'Nama penuh'),
                    ),
                    validator: requiredText,
                  ),
                  const SizedBox(height: 20),
                ],
                TextFormField(
                  controller: email,
                  enabled: !busy,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.email],
                  decoration: InputDecoration(
                    labelText: context.t('Email address', 'Alamat e-mel'),
                  ),
                  validator: emailValidator,
                ),
                const SizedBox(height: 20),
                PasswordField(
                  controller: password,
                  enabled: !busy,
                  newPassword: register,
                  label: context.t('Password', 'Kata laluan'),
                  validator: (v) => register && (v?.length ?? 0) < 8
                      ? context.t(
                          'Use at least 8 characters.',
                          'Gunakan sekurang-kurangnya 8 aksara.',
                        )
                      : requiredText(v),
                ),
                const SizedBox(height: 20),
                if (register) ...[
                  PasswordField(
                    controller: confirmation,
                    enabled: !busy,
                    newPassword: true,
                    label: context.t('Confirm password', 'Sahkan kata laluan'),
                    validator: (v) => v == password.text
                        ? null
                        : context.t(
                            'Passwords do not match.',
                            'Kata laluan tidak sepadan.',
                          ),
                  ),
                  const SizedBox(height: 20),
                ],
                ActionButton(
                  busy
                      ? context.t('Please wait…', 'Sila tunggu…')
                      : register
                      ? context.t('Create account', 'Daftar akaun')
                      : context.t('Sign in', 'Log masuk'),
                  busy: busy,
                  onPressed: submit,
                  icon: Icons.login_rounded,
                ),
                if (!register)
                  TextButton(
                    onPressed: busy
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ForgotPasswordScreen(),
                            ),
                          ),
                    child: Text(
                      context.t('Forgot password?', 'Lupa kata laluan?'),
                    ),
                  ),
                TextButton(
                  onPressed: busy
                      ? null
                      : () {
                          setState(() {
                            register = !register;
                            error = null;
                          });
                          form.currentState?.reset();
                        },
                  child: Text(
                    register
                        ? context.t(
                            'Already registered? Sign in',
                            'Sudah berdaftar? Log masuk',
                          )
                        : context.t(
                            'New here? Create an account',
                            'Pengguna baharu? Daftar akaun',
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    ),
  );

  Future<void> changeLanguage(String value) async {
    try {
      await context.app.setLanguage(value);
    } catch (e) {
      if (mounted) setState(() => error = friendlyError(context, e));
    }
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final email = TextEditingController();
  final form = GlobalKey<FormState>();
  bool busy = false;
  bool sent = false;
  String? error;
  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await context.app.repository.requestPasswordReset(email.text);
      if (mounted) setState(() => sent = true);
    } catch (e) {
      if (mounted) setState(() => error = friendlyError(context, e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.t('Reset password', 'Tetapkan semula kata laluan')),
    ),
    body: PageBody(
      children: [
        Heading(
          context.t('Let’s help you back in', 'Mari log masuk semula'),
          context.t(
            'Enter the email you used to create your account.',
            'Masukkan e-mel yang digunakan semasa mendaftar.',
          ),
        ),
        if (error != null) Notice(error!, error: true),
        if (sent) ...[
          Notice(
            context.t(
              'If an active account uses this email, a reset link has been requested. Follow the link, then return here to sign in.',
              'Jika akaun aktif menggunakan e-mel ini, pautan tetapan semula telah diminta. Ikuti pautan, kemudian log masuk semula.',
            ),
          ),
          ActionButton(
            context.t('Back to sign in', 'Kembali ke log masuk'),
            onPressed: () => Navigator.pop(context),
          ),
        ] else
          Form(
            key: form,
            child: Column(
              children: [
                TextFormField(
                  controller: email,
                  enabled: !busy,
                  keyboardType: TextInputType.emailAddress,
                  validator: emailValidator,
                  decoration: InputDecoration(
                    labelText: context.t('Email address', 'Alamat e-mel'),
                  ),
                ),
                const SizedBox(height: 24),
                ActionButton(
                  context.t(
                    'Request reset link',
                    'Minta pautan tetapan semula',
                  ),
                  onPressed: submit,
                  busy: busy,
                  icon: Icons.mail_outline_rounded,
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
