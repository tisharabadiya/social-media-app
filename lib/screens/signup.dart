import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:social_media_app/screens/home.dart';
import '../services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    return Scaffold(
      appBar: AppBar(title: Text('Sign up')),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _usernameCtrl,
                decoration: InputDecoration(labelText: 'Username'),
              ),
              SizedBox(height: 8),
              TextField(
                controller: _emailCtrl,
                decoration: InputDecoration(labelText: 'Email'),
              ),
              SizedBox(height: 8),
              TextField(
                controller: _passCtrl,
                decoration: InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
              SizedBox(height: 12),
              if (_error != null)
                Text(_error!, style: TextStyle(color: Colors.red)),
              ElevatedButton(
                onPressed:
                    _loading
                        ? null
                        : () async {
                          setState(() {
                            _loading = true;
                            _error = null;
                          });
                          final err = await auth.signUp(
                            email: _emailCtrl.text.trim(),
                            password: _passCtrl.text,
                            username: _usernameCtrl.text.trim(),
                          );
                          setState(() {
                            _loading = false;
                          });
                          if (err != null) {
                            setState(() {
                              _error = err;
                            });
                          } else {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(builder: (_) => HomeScreen()),
                            );
                          }
                        },
                child:
                    _loading
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text('Sign up'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
