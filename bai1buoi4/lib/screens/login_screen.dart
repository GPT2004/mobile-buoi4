
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  String _email = '', _password = '';
  bool _loading = false;
  String _error = '';

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Email'),
              onSaved: (v) => _email = v?.trim() ?? '',
              validator: (v) => (v==null||v.isEmpty) ? 'Enter email' : null,
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              onSaved: (v) => _password = v ?? '',
              validator: (v) => (v==null||v.length<6) ? 'Password >=6' : null,
            ),
            const SizedBox(height: 12),
            if (_error.isNotEmpty) Text(_error, style: const TextStyle(color: Colors.red)),
            ElevatedButton(
              onPressed: _loading ? null : () async {
                if (!_formKey.currentState!.validate()) return;
                _formKey.currentState!.save();
                setState(()=>_loading=true);
                try {
                  await auth.signIn(_email, _password);
                  Navigator.pushReplacementNamed(context, '/products');
                } catch (e) {
                  setState(()=>_error=e.toString());
                } finally { setState(()=>_loading=false); }
              },
              child: _loading ? const CircularProgressIndicator() : const Text('Login'),
            ),
            TextButton(onPressed: ()=>Navigator.pushNamed(context, '/register'), child: const Text('Register'))
          ]),
        ),
      ),
    );
  }
}
