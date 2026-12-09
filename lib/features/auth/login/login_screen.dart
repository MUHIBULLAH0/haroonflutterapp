import 'package:flutter/material.dart';
import 'package:gym_app/core/constants/app_colors.dart';
import 'package:gym_app/core/services/firebase_auth_service.dart';
import 'package:gym_app/core/services/user_profile_service.dart';
import 'package:gym_app/features/auth/forgot_password/forgot_password_screen.dart';
import 'package:gym_app/features/auth/signupScreen/signup_screen.dart';
import 'package:gym_app/features/auth/widgets/auth_widgets.dart';
import 'package:gym_app/features/member/homescreen.dart';
import 'package:gym_app/features/profile/screens/profile_setup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirebaseAuthService _authService = FirebaseAuthService();
  bool hidePassword = true;
  bool isLoading = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleEmailLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password')),
      );
      return;
    }

    setState(() => isLoading = true);
    try {
      await _authService.signInWithEmailPassword(email, password);
      final completed = await UserProfileService.instance.checkProfileCompleted();
      if (mounted) {
        final nextScreen =
            completed ? const HomeScreen() : const ProfileSetupScreen();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => nextScreen),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => isLoading = true);
    try {
      final userCred = await _authService.signInWithGoogle();
      if (userCred != null) {
        final completed =
            await UserProfileService.instance.checkProfileCompleted();
        if (mounted) {
          final nextScreen =
              completed ? const HomeScreen() : const ProfileSetupScreen();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => nextScreen),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Google Sign-In failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _handleAppleSignIn() async {
    setState(() => isLoading = true);
    try {
      final userCred = await _authService.signInWithApple();
      if (userCred != null) {
        final completed =
            await UserProfileService.instance.checkProfileCompleted();
        if (mounted) {
          final nextScreen =
              completed ? const HomeScreen() : const ProfileSetupScreen();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => nextScreen),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Apple Sign-In failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 28, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Heading
              const Text(
                'Login',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Merriweather Sans',
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Fill out the following details or use social\n'
                'accounts to quick login',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 10.5,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 30),

              // Email Field
              AuthInputField(
                hint: 'Email',
                icon: Icons.mail_outline,
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 12),

              // Password Field
              AuthInputField(
                hint: 'Password',
                icon: Icons.lock_outline,
                controller: passwordController,
                isPassword: true,
                obscureText: hidePassword,
                onToggleVisibility: () {
                  setState(() => hidePassword = !hidePassword);
                },
              ),

              const SizedBox(height: 22),

              // Left-aligned white Forgot Password? link above Login button
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ForgotPasswordScreen(),
                    ),
                  );
                },
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Pill Login Button
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _handleEmailLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Login',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 14),

              // SignUp Navigation right under Login button
              Center(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SignUpScreen(),
                      ),
                    );
                  },
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(color: Colors.white70, fontSize: 11.5),
                      children: [
                        TextSpan(text: "Don't have an account? "),
                        TextSpan(
                          text: 'SignUp',
                          style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              const AuthOrDivider(),

              const SizedBox(height: 28),

              AuthSocialButton(
                text: 'Continue with Google',
                imagePath: 'assets/images/socialmedia/google.png',
                onPressed: isLoading ? null : _handleGoogleSignIn,
              ),

              const SizedBox(height: 12),

              AuthSocialButton(
                text: 'Continue with Apple',
                imagePath: 'assets/images/socialmedia/apple.png',
                onPressed: isLoading ? null : _handleAppleSignIn,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
