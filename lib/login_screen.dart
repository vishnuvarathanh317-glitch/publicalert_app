import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass  = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  bool _isRegister = false;
  String? _error;

  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });
    try {
      if (_isRegister) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: _email.text.trim(),
            password: _pass.text.trim());
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: _email.text.trim(),
            password: _pass.text.trim());
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1A1A2E),
                  Color(0xFF16213E),
                  Color(0xFF0F3460)])),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo circle — PURPLE for public app
                  Container(
                      width: 100, height: 100,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(colors: [
                            Color(0xFF7C3AED),
                            Color(0xFF4C1D95)]),
                          boxShadow: [BoxShadow(
                              color: Colors.purple.withOpacity(0.5),
                              blurRadius: 30, spreadRadius: 5)]),
                      child: const Icon(Icons.shield,
                          color: Colors.white, size: 52)),
                  const SizedBox(height: 24),
                  const Text('PUBLIC ALERT',
                      style: TextStyle(color: Colors.white,
                          fontSize: 22, fontWeight: FontWeight.w900,
                          letterSpacing: 3)),
                  const SizedBox(height: 6),
                  Text('Emergency Notification System',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 13, letterSpacing: 1)),
                  const SizedBox(height: 40),
                  // Email field
                  Container(
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.15))),
                      child: TextField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                              hintText: 'Email Address',
                              hintStyle: TextStyle(
                                  color: Colors.white.withOpacity(0.4)),
                              prefixIcon: Icon(Icons.email_outlined,
                                  color: Colors.white.withOpacity(0.5)),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 18)))),
                  const SizedBox(height: 14),
                  // Password field
                  Container(
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.15))),
                      child: TextField(
                          controller: _pass,
                          obscureText: _obscure,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                              hintText: 'Password',
                              hintStyle: TextStyle(
                                  color: Colors.white.withOpacity(0.4)),
                              prefixIcon: Icon(Icons.lock_outline,
                                  color: Colors.white.withOpacity(0.5)),
                              suffixIcon: IconButton(
                                  icon: Icon(
                                      _obscure
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      color: Colors.white.withOpacity(0.5)),
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure)),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 18)))),
                  if (_error != null) Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10)),
                          child: Text(_error!,
                              style: const TextStyle(color: Colors.redAccent),
                              textAlign: TextAlign.center))),
                  const SizedBox(height: 24),
                  // Submit Button — PURPLE
                  SizedBox(
                      width: double.infinity, height: 56,
                      child: ElevatedButton(
                          onPressed: _loading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF7C3AED),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                              elevation: 0),
                          child: _loading
                              ? const CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2)
                              : Text(
                              _isRegister ? 'REGISTER' : 'SIGN IN',
                              style: const TextStyle(fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 3)))),
                  const SizedBox(height: 16),
                  // Toggle between login and register
                  GestureDetector(
                      onTap: () =>
                          setState(() => _isRegister = !_isRegister),
                      child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.15))),
                          child: Text(
                              _isRegister
                                  ? 'Already have account?  Sign In'
                                  : 'New user?  Register here',
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 14)))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}