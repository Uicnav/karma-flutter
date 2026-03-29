import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/karma_colors.dart';

enum LoginAuthState { loading, notAuthenticated, codeSent, authenticated, error }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  LoginAuthState _authState = LoginAuthState.notAuthenticated;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    setState(() {
      _authState = LoginAuthState.loading;
      _errorMessage = null;
    });
    try {
      await Supabase.instance.client.auth.signInWithOtp(
        email: _emailController.text.trim(),
      );
      setState(() => _authState = LoginAuthState.codeSent);
    } catch (e) {
      setState(() {
        _authState = LoginAuthState.error;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _verifyOtp() async {
    setState(() {
      _authState = LoginAuthState.loading;
      _errorMessage = null;
    });
    try {
      await Supabase.instance.client.auth.verifyOTP(
        email: _emailController.text.trim(),
        token: _otpController.text.trim(),
        type: OtpType.email,
      );
      // Auth state listener in main.dart will handle navigation
    } catch (e) {
      setState(() {
        _authState = LoginAuthState.error;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _signInWithGoogle() async {
    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'karma://login',
      );
    } catch (e) {
      setState(() {
        _authState = LoginAuthState.error;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _signInWithApple() async {
    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: 'karma://login',
      );
    } catch (e) {
      setState(() {
        _authState = LoginAuthState.error;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KarmaColors.cream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Karma',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      color: KarmaColors.amber)),
              const SizedBox(height: 8),
              Text('Give something good,\nget something good',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 16, color: KarmaColors.charcoalLight)),
              const SizedBox(height: 32),
              if (_authState == LoginAuthState.codeSent) ...[
                Text('We sent a code to',
                    style: TextStyle(color: KarmaColors.charcoalLight)),
                Text(_emailController.text,
                    style: TextStyle(
                        fontSize: 16, color: KarmaColors.charcoal)),
                const SizedBox(height: 24),
                TextField(
                  controller: _otpController,
                  decoration: const InputDecoration(
                    labelText: 'Verification Code',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  onSubmitted: (_) {
                    if (_otpController.text.length == 6) _verifyOtp();
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _otpController.text.length == 6
                        ? _verifyOtp
                        : null,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: KarmaColors.amber,
                        foregroundColor: Colors.white),
                    child: const Text('Verify'),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => setState(() {
                        _authState = LoginAuthState.notAuthenticated;
                        _otpController.clear();
                      }),
                      child: Text('Change email',
                          style:
                              TextStyle(color: KarmaColors.charcoalLight)),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _sendOtp,
                      child: Text('Resend code',
                          style: TextStyle(color: KarmaColors.teal)),
                    ),
                  ],
                ),
              ] else if (_authState == LoginAuthState.loading) ...[
                CircularProgressIndicator(color: KarmaColors.amber),
              ] else ...[
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  onSubmitted: (_) {
                    if (_emailController.text.isNotEmpty) _sendOtp();
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _emailController.text.isNotEmpty
                        ? _sendOtp
                        : null,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: KarmaColors.amber,
                        foregroundColor: Colors.white),
                    child: const Text('Continue'),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _signInWithGoogle,
                        style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48)),
                        child: const Text('Google'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _signInWithApple,
                        style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48)),
                        child: const Text('Apple'),
                      ),
                    ),
                  ],
                ),
              ],
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(_errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: KarmaColors.coral)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
