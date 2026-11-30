
import 'package:flutter/material.dart';
import 'package:gym_app/core/services/firebase_auth_service.dart';
import 'package:gym_app/features/member/homescreen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final FirebaseAuthService _authService = FirebaseAuthService();
  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isLoading = false;

  final Color blue = const Color(0xFF2196F3);
  final Color fieldColor = const Color(0xFF1D1D1D);

  final TextEditingController usernameController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final TextEditingController confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Widget inputField(
    String hint,
    IconData icon, {
    bool password = false,
    bool confirm = false,
    TextEditingController? controller,
  }) {
    bool hidden =
        confirm ? hideConfirmPassword : hidePassword;

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: fieldColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 16,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: TextField(
              controller: controller,
              obscureText: password && hidden,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),

          if (password)
            GestureDetector(
              onTap: () {
                setState(() {
                  if (confirm) {
                    hideConfirmPassword =
                        !hideConfirmPassword;
                  } else {
                    hidePassword = !hidePassword;
                  }
                });
              },
              child: Icon(
                hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.white,
                size: 16,
              ),
            ),
        ],
      ),
    );
  }

  Widget divider() {
    return Row(
      children: [
        const Expanded(
          child: Divider(color: Colors.white24),
        ),

        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            'OR',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
            ),
          ),
        ),

        const Expanded(
          child: Divider(color: Colors.white24),
        ),
      ],
    );
  }

  Widget socialButton(
    String text,
    String imagePath, {
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 40,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              imagePath,
              width: 18,
              height: 18,
              fit: BoxFit.contain,
            ),

            const SizedBox(width: 12),

            Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 17),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const SizedBox(height: 12),

              // Status Bar Design
              const Row(
                children: [
                  Text(
                    '9:41',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),

                  Spacer(),

                  Icon(
                    Icons.signal_cellular_alt,
                    color: Colors.white,
                    size: 15,
                  ),

                  SizedBox(width: 4),

                  Icon(
                    Icons.wifi,
                    color: Colors.white,
                    size: 15,
                  ),

                  SizedBox(width: 5),

                  Icon(
                    Icons.battery_full,
                    color: Colors.white,
                    size: 19,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Heading
              const Text(
                'SignUp',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                'Fill out the following details or use social\n'
                'accounts to quick login',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 27),

              // Username
              inputField(
                'Username',
                Icons.person_outline,
                controller: usernameController,
              ),

              const SizedBox(height: 10),

              // Email
              inputField(
                'Email Address',
                Icons.mail_outline,
                controller: emailController,
              ),

              const SizedBox(height: 10),

              // Password
              inputField(
                'Password',
                Icons.lock_outline,
                password: true,
                controller: passwordController,
              ),

              const SizedBox(height: 10),

              // Confirm Password
              inputField(
                'Confirm Password',
                Icons.lock_outline,
                password: true,
                confirm: true,
                controller: confirmPasswordController,
              ),

              const SizedBox(height: 26),

              // Signup Button
              SizedBox(
                height: 43,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          final username = usernameController.text.trim();
                          final email = emailController.text.trim();
                          final password = passwordController.text;
                          final confirmPassword =
                              confirmPasswordController.text;

                          if (email.isEmpty || password.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please enter email and password',
                                ),
                              ),
                            );
                            return;
                          }

                          if (password != confirmPassword) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Passwords do not match!',
                                ),
                              ),
                            );
                            return;
                          }

                          setState(() => isLoading = true);
                          try {
                            await _authService.signUpWithEmailPassword(
                              email,
                              password,
                              displayName: username,
                            );
                            if (context.mounted) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const HomeScreen(),
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Signup failed: $e'),
                                ),
                              );
                            }
                          } finally {
                            if (mounted) setState(() => isLoading = false);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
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
                          'SignUp',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 10),

              // Login Navigation
              Center(
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                      children: [
                        TextSpan(
                          text: 'Already have an account? ',
                        ),

                        TextSpan(
                          text: 'Login',
                          style: TextStyle(
                            color: Color(0xFF2196F3),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 27),

              // OR Divider
              divider(),

              const SizedBox(height: 27),

              // Google Button
              socialButton(
                'Continue with Google',
                'assets/images/socialmedia/google.png',
                onPressed: () async {
                  setState(() => isLoading = true);
                  try {
                    final userCred = await _authService.signInWithGoogle();
                    if (userCred != null && context.mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomeScreen(),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Google Sign-In failed: $e')),
                      );
                    }
                  } finally {
                    if (mounted) setState(() => isLoading = false);
                  }
                },
              ),

              const SizedBox(height: 10),

              // Apple Button
              socialButton(
                'Continue with Apple',
                'assets/images/socialmedia/apple.png',
                onPressed: () async {
                  setState(() => isLoading = true);
                  try {
                    final userCred = await _authService.signInWithApple();
                    if (userCred != null && context.mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomeScreen(),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Apple Sign-In failed: $e')),
                      );
                    }
                  } finally {
                    if (mounted) setState(() => isLoading = false);
                  }
                },
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
