import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../data/repositories/auth_repository.dart';
import '../widgets/painters.dart';

/// Login screen (Figma frame 1): Firebase Authentication, e-mail + password.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _auth = AuthRepository();
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Enter your e-mail and password.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _auth.signIn(_email.text, _password.text);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AuthRepository.message(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SgColors.loginSky,
      body: Stack(children: [
        // daisy, bees and butterflies behind the fence
        const Align(
          alignment: Alignment(0.15, 1),
          child: Padding(
            padding: EdgeInsets.only(bottom: 70),
            child: SizedBox(width: 150, height: 210, child: CustomPaint(painter: DaisyPainter())),
          ),
        ),
        const Positioned(left: 28, bottom: 230, child: Text('🦋', style: TextStyle(fontSize: 36))),
        const Positioned(right: 24, bottom: 150, child: Text('🦋', style: TextStyle(fontSize: 32))),
        const Positioned(left: 90, bottom: 150, child: Text('🐝', style: TextStyle(fontSize: 34))),
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 110,
          child: CustomPaint(painter: FencePainter()),
        ),
        SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              const Center(
                child: SizedBox(
                  width: 260,
                  height: 140,
                  child: CustomPaint(painter: GreenhousePainter(shelves: 1)),
                ),
              ),
              const SizedBox(height: 10),
              const Center(
                child: SizedBox(width: 44, height: 44, child: CustomPaint(painter: TomatoPainter())),
              ),
              const Center(
                child: Text('Super Grow',
                    style: TextStyle(
                        fontSize: 30, fontWeight: FontWeight.w800, color: SgColors.dark)),
              ),
              const SizedBox(height: 26),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(hintText: 'name@mail.com'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                onSubmitted: (_) => _login(),
                decoration: const InputDecoration(hintText: 'Password'),
              ),
              if (_error != null)
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: SgColors.alertBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(_error!,
                      style: const TextStyle(color: Color(0xFF9B2412), fontSize: 13)),
                ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _loading ? null : _login,
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : const Text('Join'),
              ),
              const SizedBox(height: 8),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.register),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('No account? Create',
                        style: TextStyle(fontSize: 13, color: SgColors.dark)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}
