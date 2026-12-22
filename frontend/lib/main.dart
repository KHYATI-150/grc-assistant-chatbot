import 'package:flutter/material.dart';

const bg = Color(0xFF0E0820);
const surface = Color(0xFF231A3D);
const blue = Color(0xFF6D28D9);
const sky = Color(0xFF9F67FF);
const muted = Color(0xFFA79DC2);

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
      home: const WelcomeScreen(),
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

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPage(children: [
      const SizedBox(height: 40),
      const Center(child: Robot(height: 300)),
      const SizedBox(height: 40),
      const Text('Compliance questions?\nJust ask.',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 30, height: 1.25, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      const Text('Check your policies against the frameworks you follow.',
          textAlign: TextAlign.center, style: TextStyle(color: muted)),
      const SizedBox(height: 32),
      BlueButton(
          label: 'Get started',
          onTap: () => Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const AuthScreen()))),
    ]);
  }
}

void soon(BuildContext context, String name) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$name is not built yet')));

class Tile extends StatelessWidget {
  const Tile(
      {super.key,
      required this.icon,
      required this.title,
      required this.onTap,
      this.color = surface});
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 28),
              const SizedBox(height: 24),
              Text(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void chat() => Navigator.push(
        context, MaterialPageRoute(builder: (_) => const ChatScreen()));
    return GlowPage(children: [
      Row(children: [
        const Expanded(
            child: Text('GRC Assistant', style: TextStyle(color: muted))),
        IconButton(
          tooltip: 'Log out',
          icon: const Icon(Icons.logout),
          onPressed: () => Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const AuthScreen())),
        ),
      ]),
      const SizedBox(height: 8),
      const Text('What shall we check today?',
          style: TextStyle(
              fontSize: 30, height: 1.2, fontWeight: FontWeight.w700)),
      const SizedBox(height: 24),
      Material(
        color: blue,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: chat,
          child: const Padding(
            padding: EdgeInsets.all(20),
            child: Row(children: [
              Expanded(
                child: Text('Chat with the assistant',
                    style: TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w700)),
              ),
              Robot(height: 110),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
            child: Tile(
                icon: Icons.upload_file,
                title: 'Upload policy',
                onTap: () => soon(context, 'Upload'))),
        const SizedBox(width: 12),
        Expanded(
            child: Tile(
                icon: Icons.fact_check_outlined,
                title: 'Gap analysis',
                onTap: () => soon(context, 'Gap analysis'))),
      ]),
      const SizedBox(height: 28),
      const Text('Recent activity',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      const Text('Your chats and assessments will appear here.',
          style: TextStyle(color: muted)),
    ]);
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController();
  final messages = <({String text, bool mine})>[
    (text: 'Hi! Ask me about ISO 27001, GDPR, SOC 2 or NIST.', mine: false),
  ];

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      messages.add((text: text, mine: true));
      // Placeholder until the Bedrock chat API is connected.
      messages.add((text: 'Demo reply: AI is not connected yet.', mine: false));
    });
    input.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Assistant'),
          centerTitle: true,
          backgroundColor: bg),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Column(children: [
            Expanded(
              child: ListView.builder(
                reverse: true,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, i) {
                  final m = messages[messages.length - 1 - i];
                  final bubble = Flexible(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: m.mine ? blue : surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(m.text),
                    ),
                  );
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment: m.mine
                          ? MainAxisAlignment.end
                          : MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (!m.mine) ...[
                          const Robot(height: 36),
                          const SizedBox(width: 8),
                        ],
                        bubble,
                      ],
                    ),
                  );
                },
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: input,
                  onSubmitted: (_) => send(),
                  decoration: InputDecoration(
                    hintText: 'Type your question',
                    suffixIcon: IconButton(
                        tooltip: 'Send',
                        icon: const Icon(Icons.send),
                        onPressed: send),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
