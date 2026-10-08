import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/auth.dart';
import '../../theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();

  String _role = 'CUSTOMER';
  bool _loading = false;
  String? _err;

  // Simple, practical email regex — requires something@something.tld
  final _emailRegex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,}$');

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final email = _email.text.trim();
    final phone = _phone.text.trim();
    final pass = _pass.text;

    // ---------- Validation ----------
    if (name.isEmpty) {
      setState(() => _err = 'Please enter your full name');
      return;
    }
    if (email.isEmpty) {
      setState(() => _err = 'Please enter your email');
      return;
    }
    if (!_emailRegex.hasMatch(email)) {
      setState(() => _err = 'Please enter a valid email address');
      return;
    }
    if (pass.length < 6) {
      setState(() => _err = 'Password must be at least 6 characters');
      return;
    }

    setState(() {
      _loading = true;
      _err = null;
    });

    try {
      await context.read<AuthState>().register({
        'name': name,
        'email': email,
        'phone': phone,
        'password': pass,
        'role': _role,
      });
      // No navigation — RootGate rebuilds automatically.
    } catch (e) {
      setState(() => _err = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create your account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "I'm joining as",
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _roleCard('CUSTOMER', Icons.person, 'Customer'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _roleCard('OWNER', Icons.storefront, 'Restaurant'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: 'Full name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: const InputDecoration(hintText: 'Email'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(hintText: 'Phone (optional)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pass,
                obscureText: true,
                decoration: const InputDecoration(
                  hintText: 'Password (min 6 chars)',
                ),
              ),
              if (_err != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _err!,
                    style: const TextStyle(color: kRed),
                  ),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          color: kWhite,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Create account'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Already have an account? Log in',
                  style: TextStyle(color: kRed),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleCard(String value, IconData icon, String label) {
    final selected = _role == value;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() => _role = value),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? kRed.withValues(alpha: 0.08) : kGrey,
          border: Border.all(
            color: selected ? kRed : kBorder,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? kRed : Colors.black45, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? kRed : Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}