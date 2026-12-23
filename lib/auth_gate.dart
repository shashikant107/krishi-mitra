import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthGate extends StatelessWidget {
  final Widget home;
  const AuthGate({super.key, required this.home});
  @override
  Widget build(BuildContext context) {
    final client = Supabase.instance.client;
    return StreamBuilder<AuthState>(
      stream: client.auth.onAuthStateChange,
      initialData: AuthState(AuthChangeEvent.initialSession, client.auth.currentSession),
      builder: (context, snapshot) {
        final session = snapshot.data?.session ?? client.auth.currentSession;
        return session == null ? const LoginPage() : home;
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  bool _sent = false, _busy = false;
  String? _error, _message;

  Future<void> _sendCode() async {
    final email = _email.text.trim();
    if (!email.contains('@')) { setState(() => _error = 'Enter a valid email address.'); return; }
    setState(() { _busy = true; _error = null; _message = null; });
    try {
      await Supabase.instance.client.auth.signInWithOtp(email: email, shouldCreateUser: true);
      if (mounted) setState(() { _sent = true; _message = 'Verification code sent. Check your email.'; });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('AuthException: ', ''));
    } finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _verifyCode() async {
    if (_code.text.trim().isEmpty) { setState(() => _error = 'Enter the verification code.'); return; }
    setState(() { _busy = true; _error = null; _message = null; });
    try {
      await Supabase.instance.client.auth.verifyOTP(email: _email.text.trim(), token: _code.text.trim(), type: OtpType.email);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('AuthException: ', ''));
    } finally { if (mounted) setState(() => _busy = false); }
  }

  @override
  void dispose() { _email.dispose(); _code.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF176B3A);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F4),
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            const CircleAvatar(radius: 42, backgroundColor: Color(0xFFE5F3E7), child: Icon(Icons.agriculture, size: 48, color: green)),
            const SizedBox(height: 18),
            const Text('KRUSHI MITRA', textAlign: TextAlign.center, style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: green)),
            const SizedBox(height: 8),
            const Text('Your smart farming partner', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 30),
            Card(color: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.black12)),
              child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Text('Welcome', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Sign in with your email to continue.'),
                const SizedBox(height: 20),
                TextField(controller: _email, enabled: !_sent && !_busy, keyboardType: TextInputType.emailAddress, autocorrect: false,
                  decoration: const InputDecoration(labelText: 'Email address', prefixIcon: Icon(Icons.email_outlined), border: OutlineInputBorder())),
                if (_sent) ...[
                  const SizedBox(height: 14),
                  TextField(controller: _code, enabled: !_busy, keyboardType: TextInputType.number, maxLength: 8,
                    decoration: const InputDecoration(labelText: '8-digit verification code', prefixIcon: Icon(Icons.lock_outline), border: OutlineInputBorder())),
                ],
                const SizedBox(height: 12),
                FilledButton(onPressed: _busy ? null : (_sent ? _verifyCode : _sendCode),
                  style: FilledButton.styleFrom(backgroundColor: green, padding: const EdgeInsets.symmetric(vertical: 15)),
                  child: _busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(_sent ? 'Verify code & sign in' : 'Send login code')),
                if (_sent) TextButton(onPressed: _busy ? null : () => setState(() { _sent = false; _code.clear(); _error = null; _message = null; }), child: const Text('Change email address')),
                if (_message != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_message!, style: const TextStyle(color: green))),
                if (_error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_error!, style: const TextStyle(color: Colors.red))),
              ]))),
            const SizedBox(height: 18),
            const Text('You will stay signed in on this phone until you sign out.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 12)),
          ],
        )),
      ))),
    );
  }
}
