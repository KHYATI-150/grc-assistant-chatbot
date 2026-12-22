import 'package:flutter/material.dart';

const bg = Color(0xFF0A0F1A);
const surface = Color(0xFF151C2B);
const blue = Color(0xFF3B63F6);
const sky = Color(0xFF3E94F5);
const muted = Color(0xFF8C97AD);

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final pill = OutlineInputBorder(
      borderRadius: BorderRadius.circular(30),
      borderSide: BorderSide.none,
    );
    return MaterialApp(
      title: 'GRC Assistant',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
            seedColor: blue, brightness: Brightness.dark),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          border: pill,
          enabledBorder: pill,
          focusedBorder: pill.copyWith(
              borderSide: const BorderSide(color: sky, width: 1.5)),
        ),
      ),
      home: const AuthScreen(),
    );
  }
}

/// Glow background, limited to phone width so it looks right in Chrome.
class GlowPage extends StatelessWidget {
  const GlowPage({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-1, -1),
                radius: 1.1,
                colors: [blue.withValues(alpha: 0.35), bg],
              ),
            ),
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Robot extends StatelessWidget {
  const Robot({super.key, required this.height});
  final double height;

  @override
  Widget build(BuildContext context) => Image.asset('assets/robot.png',
      height: height, semanticLabel: 'GRC assistant robot');
}

class BlueButton extends StatelessWidget {
  const BlueButton({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Ink(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [blue, sky]),
        borderRadius: BorderRadius.circular(30),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Center(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final formKey = GlobalKey<FormState>();
  final password = TextEditingController();
  bool signUp = false;
  bool hidden = true;

  @override
  void dispose() {
    password.dispose();
    super.dispose();
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;
    // UI preview only. Cognito sign-in replaces this later.
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  Widget passwordField(String hint,
      {TextEditingController? controller,
      required String? Function(String?) validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: hidden,
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            tooltip: hidden ? 'Show password' : 'Hide password',
            icon: Icon(hidden ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => hidden = !hidden),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlowPage(children: [
      const SizedBox(height: 32),
      const Center(child: Robot(height: 160)),
      const SizedBox(height: 20),
      Text(
        signUp ? 'Create your\nGRC workspace' : 'Know where your\ncontrols stand',
        style: const TextStyle(
            fontSize: 32, height: 1.2, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 32),
      Form(
        key: formKey,
        child: Column(children: [
          TextFormField(
            keyboardType: TextInputType.emailAddress,
            validator: (v) => (v ?? '').contains('@')
                ? null
                : 'Enter a valid email address',
            decoration: const InputDecoration(
              hintText: 'Work email',
              prefixIcon: Icon(Icons.mail_outline),
            ),
          ),
          const SizedBox(height: 16),
          passwordField('Password',
              controller: password,
              validator: (v) => (v ?? '').length >= 8
                  ? null
                  : 'Use at least 8 characters'),
          if (signUp)
            passwordField('Confirm password',
                validator: (v) =>
                    v == password.text ? null : 'Passwords do not match'),
        ]),
      ),
      const SizedBox(height: 8),
      BlueButton(label: signUp ? 'Sign up' : 'Log in', onTap: submit),
      const SizedBox(height: 20),
      TextButton(
        onPressed: () => setState(() {
          formKey.currentState!.reset();
          password.clear();
          signUp = !signUp;
        }),
        child: Text(signUp
            ? 'Already have an account? Log in'
            : 'New here? Create an account'),
      ),
    ]);
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void soon(BuildContext context, String name) =>
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$name is not built yet')));

  Widget action(
      BuildContext context, IconData icon, String title, String detail) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        tileColor: surface,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        leading: Icon(icon, color: sky),
        title: Text(title),
        subtitle: Text(detail, style: const TextStyle(color: muted)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => soon(context, title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlowPage(children: [
      Row(children: [
        const Robot(height: 56),
        const SizedBox(width: 14),
        const Expanded(
          child: Text('Your workspace',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        ),
        IconButton(
          tooltip: 'Log out',
          icon: const Icon(Icons.logout),
          onPressed: () => Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const AuthScreen())),
        ),
      ]),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [blue, sky]),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Start with a policy',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Upload a PDF to check it for compliance gaps.'),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: Colors.white, foregroundColor: bg),
              onPressed: () => soon(context, 'Upload'),
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload policy'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      action(context, Icons.fact_check_outlined, 'Gap analysis',
          'ISO 27001, GDPR, SOC 2, NIST'),
      action(context, Icons.warning_amber_rounded, 'Risk assessment',
          'Find and rank risks'),
      action(context, Icons.description_outlined, 'Reports',
          'Findings and next steps'),
      const SizedBox(height: 12),
      BlueButton(
          label: 'Ask the assistant', onTap: () => soon(context, 'Chat')),
    ]);
  }
}
