import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _accountPrefix = 'krushi_mitra_account_data_';
const _activeAccountKey = 'krushi_mitra_active_account_id';
const _syncKey = 'krushi_mitra_cloud_last_sync';

class AuthGate extends StatefulWidget {
  final Widget home;
  const AuthGate({super.key, required this.home});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final StreamSubscription<AuthState> _subscription;
  String? _activeAccount;
  String? _switchingAccount;
  bool _switching = false;

  @override
  void initState() {
    super.initState();
    _subscription = Supabase.instance.client.auth.onAuthStateChange.listen((state) {
      final id = state.session?.user.id;
      if (id != null) _activateAccount(id);
    });
    final id = Supabase.instance.client.auth.currentUser?.id;
    if (id != null) _activateAccount(id);
  }

  Future<void> _activateAccount(String userId) async {
    if (_activeAccount == userId || _switchingAccount == userId) return;
    _switchingAccount = userId;
    if (mounted) setState(() => _switching = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final previousId = prefs.getString(_activeAccountKey);
      if (previousId != null && previousId != userId) {
        await _saveAccountData(prefs, previousId);
        for (final key in prefs.getKeys()) {
          if (!key.startsWith('sb-') &&
              !key.startsWith(_accountPrefix) &&
              key != _activeAccountKey) {
            await prefs.remove(key);
          }
        }
        await _loadAccountData(prefs, userId);
      } else if (previousId == null) {
        // First login after this update: preserve existing local records
        // by assigning them to the first account that signs in.
        await _saveAccountData(prefs, userId);
      } else {
        await _loadAccountData(prefs, userId);
      }
      await prefs.setString(_activeAccountKey, userId);
      _activeAccount = userId;
    } catch (_) {
      // Keep the login flow usable; never delete data if account switching fails.
    } finally {
      _switchingAccount = null;
      if (mounted) setState(() => _switching = false);
    }
  }

  Future<void> _saveAccountData(SharedPreferences prefs, String userId) async {
    final data = <String, dynamic>{};
    for (final key in prefs.getKeys()) {
      if (key.startsWith('sb-') ||
          key.startsWith(_accountPrefix) ||
          key == _activeAccountKey) continue;
      final value = prefs.get(key);
      if (value is String || value is bool || value is int ||
          value is double || value is List<String>) {
        data[key] = value;
      }
    }
    await prefs.setString('$_accountPrefix$userId', jsonEncode(data));
  }

  Future<void> _loadAccountData(SharedPreferences prefs, String userId) async {
    final encoded = prefs.getString('$_accountPrefix$userId');
    if (encoded == null) return; // New account starts with empty local records.
    final data = jsonDecode(encoded) as Map<String, dynamic>;
    for (final entry in data.entries) {
      final value = entry.value;
      if (value is String) await prefs.setString(entry.key, value);
      else if (value is bool) await prefs.setBool(entry.key, value);
      else if (value is int) await prefs.setInt(entry.key, value);
      else if (value is double) await prefs.setDouble(entry.key, value);
      else if (value is List) {
        await prefs.setStringList(entry.key, value.map((item) => item.toString()).toList());
      }
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) return const LoginPage();
    if (_switching || _activeAccount != session.user.id) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return widget.home;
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
