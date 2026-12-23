import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_language.dart';

const _url = 'https://iytpkmugxngbjrwxxbxu.supabase.co';
const _key = 'sb_publishable_WkaSq-VgGYEdfNXW_HxI1g_3DzkOUCe';
bool _supabaseReady = false;

class CloudBackupPage extends StatefulWidget {
  const CloudBackupPage({super.key});
  @override
  State<CloudBackupPage> createState() => _CloudBackupPageState();
}

class _CloudBackupPageState extends State<CloudBackupPage> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  bool _loading = true, _busy = false, _sent = false;
  String? _message, _error, _lastSync;
  SupabaseClient get client => Supabase.instance.client;
  User? get user => client.auth.currentUser;

  @override
  void initState() { super.initState(); _init(); }

  Future<void> _init() async {
    try {
      // Supabase is initialized once at app startup in main.dart.
      Supabase.instance.client;
      _supabaseReady = true;
      final prefs = await SharedPreferences.getInstance();
      if (mounted) setState(() {
        _loading = false;
        _lastSync = prefs.getString('krushi_mitra_cloud_last_sync');
      });
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = 'Cloud setup failed: $e'; });
    }
  }

  void _setError(Object e) {
    if (!mounted) return;
    final s = e.toString();
    setState(() => _error = s.contains('rate limit')
        ? 'Email limit reached. Wait a while and try again.'
        : s.replaceFirst('AuthException: ', ''));
  }

  Future<void> _sendCode() async {
    final email = _email.text.trim();
    if (!email.contains('@')) { setState(() => _error = 'Enter a valid email address.'); return; }
    setState(() { _busy = true; _error = null; _message = null; });
    try {
      await client.auth.signInWithOtp(email: email, shouldCreateUser: true);
      if (mounted) setState(() { _sent = true; _message = 'Code sent. Check your email inbox.'; });
    } catch (e) { _setError(e); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _verifyCode() async {
    setState(() { _busy = true; _error = null; _message = null; });
    try {
      await client.auth.verifyOTP(
        email: _email.text.trim(), token: _code.text.trim(), type: OtpType.email,
      );
      if (mounted) setState(() { _sent = false; _code.clear(); _message = 'Signed in successfully.'; });
    } catch (e) { _setError(e); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  Future<Map<String, dynamic>> _backup() async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, dynamic>{};
    for (final k in prefs.getKeys()) {
      if (k.startsWith('sb-') || k.startsWith('krushi_mitra_account_data_') || k == 'krushi_mitra_active_account_id') continue;
      final v = prefs.get(k);
      if (v is String || v is bool || v is int || v is double || v is List<String>) data[k] = v;
    }
    return {'app':'krishi_mitra_backup','formatVersion':1,
      'createdAt':DateTime.now().toUtc().toIso8601String(),'data':data};
  }

  Future<void> _upload() async {
    final u = user;
    if (u == null || _busy) return;
    setState(() { _busy = true; _error = null; _message = null; });
    try {
      final now = DateTime.now().toUtc();
      await client.from('farmer_cloud_backups').upsert({
        'user_id':u.id, 'backup_data':await _backup(),
        'updated_at':now.toIso8601String(),
      }, onConflict:'user_id');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('krushi_mitra_cloud_last_sync', now.toIso8601String());
      if (mounted) setState(() { _lastSync = now.toLocal().toString(); _message = 'Cloud backup completed successfully.'; });
    } catch (e) { _setError(e); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _restore() async {
    final u = user;
    if (u == null || _busy) return;
    final yes = await showDialog<bool>(context:context,builder:(c)=>AlertDialog(
      title:const Text('Restore cloud backup?'),
      content:const Text('This replaces the farming records on this phone. Create a backup first if you need to keep current records.'),
      actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),
        FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Restore'))],
    ));
    if (yes != true) return;
    setState(() { _busy = true; _error = null; _message = null; });
    try {
      final row = await client.from('farmer_cloud_backups')
          .select('backup_data, updated_at').eq('user_id',u.id).maybeSingle();
      if (row == null || row['backup_data'] is! Map) throw Exception('No cloud backup found for this email account.');
      final b = Map<String,dynamic>.from(row['backup_data'] as Map);
      if (b['app'] != 'krishi_mitra_backup' || b['formatVersion'] != 1 || b['data'] is! Map) {
        throw const FormatException('Cloud backup format is not supported.');
      }
      final prefs = await SharedPreferences.getInstance();
      for (final k in prefs.getKeys()) {
        if (!k.startsWith('sb-') && !k.startsWith('krushi_mitra_account_data_') && k != 'krushi_mitra_active_account_id' && k != 'krushi_mitra_cloud_last_sync') await prefs.remove(k);
      }
      final values = Map<String,dynamic>.from(b['data'] as Map);
      for (final e in values.entries) {
        final v = e.value;
        if (v is String) await prefs.setString(e.key,v);
        else if (v is bool) await prefs.setBool(e.key,v);
        else if (v is int) await prefs.setInt(e.key,v);
        else if (v is double) await prefs.setDouble(e.key,v);
        else if (v is List) await prefs.setStringList(e.key,v.map((x)=>x.toString()).toList());
      }
      await loadAppLanguage();
      if (mounted) setState(() { _lastSync = row['updated_at']?.toString(); _message = 'Cloud backup restored. Reopen the app to refresh all screens.'; });
    } catch (e) { _setError(e); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _signOut() async {
    await client.auth.signOut();
    if (mounted) setState(() { _sent = false; _message = 'Signed out.'; });
  }

  @override
  void dispose() { _email.dispose(); _code.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final u = _supabaseReady ? user : null;
    return Scaffold(
      appBar:AppBar(title:const Text('Cloud Backup & Sync'),
        backgroundColor:const Color(0xFF176B3A),foregroundColor:Colors.white),
      body:_loading ? const Center(child:CircularProgressIndicator()) : ListView(
        padding:const EdgeInsets.all(18), children:[
          Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(
            color:const Color(0xFFE5F3E7),borderRadius:BorderRadius.circular(18)),
            child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Icon(Icons.cloud_done_outlined,size:38,color:Color(0xFF176B3A)),
              SizedBox(height:10),Text('Keep your farmer records safe across devices',
                style:TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
              SizedBox(height:6),Text('Sign in with an email verification code. Your cloud backup is private to your account.'),
            ])),
          const SizedBox(height:18),
          if (u == null) ...[
            TextField(controller:_email,keyboardType:TextInputType.emailAddress,
              autocorrect:false,decoration:const InputDecoration(labelText:'Email address',
                prefixIcon:Icon(Icons.email_outlined),border:OutlineInputBorder())),
            if (_sent) ...[
              const SizedBox(height:12),
              TextField(controller:_code,keyboardType:TextInputType.number,maxLength:8,
                decoration:const InputDecoration(labelText:'Email verification code',
                  prefixIcon:Icon(Icons.lock_outline),border:OutlineInputBorder())),
            ],
            const SizedBox(height:12),
            FilledButton.icon(onPressed:_busy?null:(_sent?_verifyCode:_sendCode),
              icon:const Icon(Icons.mark_email_read_outlined),
              label:Text(_sent?'Verify code & sign in':'Send email code')),
            if (_sent) TextButton(onPressed:_busy?null:_sendCode,child:const Text('Send code again')),
          ] else ...[
            Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.person_outline)),
              title:const Text('Signed in'),subtitle:Text(u.email ?? 'Email account'),
              trailing:IconButton(tooltip:'Sign out',onPressed:_busy?null:_signOut,
                icon:const Icon(Icons.logout)))),
            Card(child:ListTile(leading:const Icon(Icons.cloud_upload_outlined),
              title:const Text('Back up to cloud'),subtitle:const Text('Upload this phone’s farmer records.'),
              trailing:const Icon(Icons.chevron_right),onTap:_busy?null:_upload)),
            Card(child:ListTile(leading:const Icon(Icons.cloud_download_outlined),
              title:const Text('Restore from cloud'),subtitle:const Text('Download your latest cloud backup.'),
              trailing:const Icon(Icons.chevron_right),onTap:_busy?null:_restore)),
            if (_lastSync != null) Padding(padding:const EdgeInsets.all(8),
              child:Text('Last backup: $_lastSync')),
          ],
          if (_busy) const Padding(padding:EdgeInsets.all(20),
            child:Center(child:CircularProgressIndicator())),
          if (_message != null) Padding(padding:const EdgeInsets.only(top:12),
            child:Text(_message!,style:const TextStyle(color:Color(0xFF176B3A)))),
          if (_error != null) Padding(padding:const EdgeInsets.only(top:12),
            child:Text(_error!,style:const TextStyle(color:Colors.red))),
          const SizedBox(height:12),
          const Text('Use the same email address on every phone. Keep your email account secure because it controls access to your backup.',
            style:TextStyle(color:Colors.black54,fontSize:12)),
        ]),
    );
  }
}
