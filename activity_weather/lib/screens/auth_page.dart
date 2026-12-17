import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../state/auth_actions.dart';
import 'activity_list_page.dart';
import 'profile_page.dart';
import 'weather_page.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AuthActions _authActions;

  bool _isLoading = false;
  String? _errorMessage;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _authActions = AuthActions(Supabase.instance.client);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleAuthAction(
    Future<void> Function() action, {
    bool validateForm = true,
    String? successMessage,
  }) async {
    if (validateForm && !_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _statusMessage = null;
    });

    try {
      await action();
      if (!mounted) return;
      if (successMessage != null) {
        setState(() {
          _statusMessage = successMessage;
        });
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _signUp() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    await _handleAuthAction(
      () => _authActions.signUp(email, password),
      successMessage: 'สมัครสมาชิกสำเร็จ',
    );
  }

  Future<void> _signIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    await _handleAuthAction(
      () => _authActions.signIn(email, password),
      successMessage: 'เข้าสู่ระบบสำเร็จ',
    );
  }

  Future<void> _signOut() async {
    await _handleAuthAction(
      () => _authActions.signOut(),
      validateForm: false,
      successMessage: 'ออกจากระบบแล้ว',
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;

    return Scaffold(
      appBar: AppBar(
        title: const Text('เข้าสู่ระบบ / สมัครสมาชิก'),
      ),
      body: StreamBuilder<AuthState>(
        stream: auth.onAuthStateChange,
        builder: (context, snapshot) {
          final session = snapshot.data?.session ?? auth.currentSession;
          final user = session?.user ?? auth.currentUser;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    color: session != null ? Colors.green[50] : Colors.grey[100],
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            session != null
                                ? 'สถานะ: เข้าสู่ระบบแล้ว'
                                : 'สถานะ: ยังไม่เข้าสู่ระบบ',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: session != null
                                  ? Colors.green[800]
                                  : Colors.grey[800],
                            ),
                          ),
                          if (user != null) ...[
                            const SizedBox(height: 4),
                            Text('Email: ${user.email ?? '-'}'),
                            Text('UID: ${user.id}'),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    enabled: !_isLoading,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final email = (value ?? '').trim();
                      if (email.isEmpty || !email.contains('@')) {
                        return 'กรุณากรอก Email ให้ถูกต้อง';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    enabled: !_isLoading,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if ((value ?? '').length < 6) {
                        return 'รหัสผ่านต้องมีอย่างน้อย 6 ตัวอักษร';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        'ข้อผิดพลาด: $_errorMessage',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  if (_statusMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _statusMessage!,
                        style: const TextStyle(color: Colors.green),
                      ),
                    ),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _signUp,
                    child: const Text('สมัครสมาชิก'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _signIn,
                    child: const Text('เข้าสู่ระบบ'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _isLoading ? null : _signOut,
                    child: const Text('ออกจากระบบ'),
                  ),
                  const SizedBox(height: 16),
                  if (session != null)
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push<void>(
                          context,
                          MaterialPageRoute<void>(
                            builder: (context) => const ProfilePage(),
                          ),
                        );
                      },
                      child: const Text('จัดการ Profile'),
                    ),
                  TextButton(
                    onPressed: () {
                      Navigator.push<void>(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) => const ActivityListPage(),
                        ),
                      );
                    },
                    child: const Text('ไปหน้ารายการกิจกรรม'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push<void>(
                        context,
                        MaterialPageRoute<void>(
                          builder: (context) => const WeatherPage(),
                        ),
                      );
                    },
                    child: const Text('ไปหน้าสภาพอากาศ'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
