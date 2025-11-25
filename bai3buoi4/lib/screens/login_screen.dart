import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final pass = TextEditingController();
  String role = 'user'; // default
  bool isLogin = true;
  bool loading = false;

  Future<void> _submit() async {
    setState(() => loading = true);
    try {
      final auth = context.read<AuthService>();
      if (isLogin) {
        await auth.signIn(email.text.trim(), pass.text.trim());
      } else {
        await auth.register(
          email.text.trim(),
          pass.text.trim(),
          role,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(isLogin ? "Đăng nhập" : "Đăng ký", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextField(controller: email, decoration: const InputDecoration(labelText: "Email")),
                const SizedBox(height: 8),
                TextField(controller: pass, decoration: const InputDecoration(labelText: "Mật khẩu"), obscureText: true),
                if (!isLogin) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: role,
                    items: const [
                      DropdownMenuItem(value: 'user', child: Text('Người dùng')),
                      DropdownMenuItem(value: 'librarian', child: Text('Thủ thư')),
                    ],
                    onChanged: (v) => setState(() => role = v!),
                    decoration: const InputDecoration(labelText: 'Vai trò'),
                  ),
                ],
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: loading ? null : _submit,
                  child: loading ? const CircularProgressIndicator() : Text(isLogin ? "Đăng nhập" : "Tạo tài khoản"),
                ),
                TextButton(
                  onPressed: () => setState(() => isLogin = !isLogin),
                  child: Text(isLogin ? "Chưa có tài khoản? Đăng ký" : "Đã có tài khoản? Đăng nhập"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
