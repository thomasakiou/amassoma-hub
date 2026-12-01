import 'package:flutter/material.dart';
import '../services/learning_api.dart';
import '../theme.dart';
import '../widgets/tactile_button.dart';
import '../models/learner_profile.dart';

class AuthPage extends StatefulWidget {
  final void Function(LearnerProfile) onLoginSuccess;
  final void Function() onRequiresOnboarding;

  const AuthPage({
    super.key,
    required this.onLoginSuccess,
    required this.onRequiresOnboarding,
  });

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  static const _api = LearningApi();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController(text: 'learner@example.com');
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = _usernameController.text.trim();
    final pass = _passwordController.text.trim();
    final email = _emailController.text.trim();

    if (user.isEmpty || pass.isEmpty) return;

    setState(() => _isLoading = true);

    bool success = false;
    if (_isLogin) {
      success = await _api.login(user, pass);
    } else {
      success = await _api.register(user, email, pass);
    }

    if (success) {
      final profile = await _api.getProfile();
      if (profile != null && profile.goal.isNotEmpty) {
        widget.onLoginSuccess(profile);
      } else {
        // Needs onboarding setup
        widget.onRequiresOnboarding();
      }
    } else {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Authentication failed. Please check credentials.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: primary),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: SafeArea(
        top: false,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: primary))
            : ListView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                children: [
                  const Icon(Icons.flutter_dash, size: 64, color: primary),
                  const SizedBox(height: 24),
                  Text(_isLogin ? 'Welcome Back!' : 'Start Learning',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _usernameController,
                    decoration: InputDecoration(
                      labelText: 'Username',
                      filled: true,
                      fillColor: surfaceContainerLowest,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!_isLogin) ...[
                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        filled: true,
                        fillColor: surfaceContainerLowest,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      filled: true,
                      fillColor: surfaceContainerLowest,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  TactileButton(
                    label: _isLogin ? 'Sign In' : 'Sign Up',
                    icon: Icons.login,
                    onTap: _submit,
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => setState(() => _isLogin = !_isLogin),
                    child: Text(_isLogin
                        ? "Don't have an account? Sign up"
                        : "Already have an account? Sign in"),
                  ),
                ],
              ),
      ),
    );
  }
}
