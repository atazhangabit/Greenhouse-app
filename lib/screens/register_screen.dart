import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../app/theme.dart';
import '../data/repositories/auth_repository.dart';
import '../widgets/common.dart';
import '../widgets/painters.dart';

/// Register screen (Figma "Регистрация"): creates the account in Firebase Authentication.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _auth = AuthRepository();
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Enter your name.');
      return;
    }
    if (_password.text != _confirm.text) {
      setState(() => _error = 'The passwords do not match.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _auth.register(_name.text, _email.text, _password.text);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (r) => false);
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
    return SgPage(
      backdrop: SgBackdrop.cream,
      grass: false,
      back: 'Join',
      child: Stack(children: [
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 120,
          child: CustomPaint(painter: HillPainter()),
        ),
        const Align(
          alignment: Alignment(-0.1, 1),
          child: Padding(
            padding: EdgeInsets.only(bottom: 40),
            child: SizedBox(width: 100, height: 150, child: CustomPaint(painter: DaisyPainter())),
          ),
        ),
        const Positioned(left: 40, bottom: 260, child: Text('🐝', style: TextStyle(fontSize: 30))),
        const Positioned(right: 24, bottom: 220, child: Text('🦋', style: TextStyle(fontSize: 34))),
        Positioned.fill(
          child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          children: [
            const Center(
              child: SizedBox(width: 44, height: 44, child: CustomPaint(painter: TomatoPainter())),
            ),
            const Center(
              child: Text('Create account',
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800, color: SgColors.dark)),
            ),
            const SizedBox(height: 22),
            TextField(controller: _name, decoration: const InputDecoration(hintText: 'Name')),
            const SizedBox(height: 10),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(hintText: 'name@mail.com'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Password (6+ characters)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _confirm,
              obscureText: true,
              decoration: const InputDecoration(hintText: 'Confirm password'),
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
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _create,
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Text('Create account'),
            ),
          ],
        ),
        ),
      ]),
    );
  }
}
