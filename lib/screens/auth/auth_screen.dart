import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import 'forgot_password_screen.dart';
import 'verify_otp_screen.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});
  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  bool _isValidPassword(String password) {
    final hasUppercase = RegExp(r'[A-Z]').hasMatch(password);
    final hasNumber = RegExp(r'[0-9]').hasMatch(password);
    final hasSpecialChar = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password);
    final hasMinLength = password.length >= 8;

    return hasUppercase && hasNumber && hasSpecialChar && hasMinLength;
  }

  Future<void> _submit() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final fullName = _fullNameController.text.trim();
    final username = _usernameController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter both email and password';
        _isLoading = false;
      });
      return;
    }

    if (!_isLogin && (fullName.isEmpty || username.isEmpty)) {
      setState(() {
        _errorMessage = 'Please enter both full name and username';
        _isLoading = false;
      });
      return;
    }

    // ✅ Username space validation (SIGN UP ONLY)
    if (!_isLogin && username.contains(' ')) {
      setState(() {
        _errorMessage = 'Username cannot contain spaces';
        _isLoading = false;
      });
      return;
    }

    // ✅ Password validation (SIGN UP ONLY)
    if (!_isLogin && !_isValidPassword(password)) {
      setState(() {
        _errorMessage =
        'Password must be at least 8 characters and include 1 uppercase letter, 1 number, and 1 special character';
        _isLoading = false;
      });
      return;
    }

    try {
      if (_isLogin) {
        await ref.read(authProvider.notifier).signIn(email, password);
      } else {
        await ref.read(authProvider.notifier).registerWithBackend(
          email,
          password,
          {
            'fullName': fullName,
            'username': username,
          },
        );

        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VerifyOtpScreen(email: email),
            ),
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _errorMessage = _getFirebaseErrorMessage(e);
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getFirebaseErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'email-already-in-use':
        return 'An account already exists with this email';
      case 'weak-password':
        return 'Password is too weak';
      case 'invalid-email':
        return 'Invalid email address';
      default:
        return 'Authentication failed: ${e.message}';
    }
  }

  Future<void> _googleSignIn() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await ref.read(authProvider.notifier).signInWithGoogle();
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1C),
      body: Stack(
        children: [
          Container(
            color: const Color(0xFF0A0F1C),
            width: double.infinity,
            height: double.infinity,
          ),
          SingleChildScrollView(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            child: Image.asset(
                              'assets/playstore2.png',
                              height: 30,
                              width: 30,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Omnimise',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 35),
                    Text(
                      'Get everything\nverified here.',
                      style: AppTextStyles.h1.copyWith(
                        color: const Color(0xFFDFFF00),
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDFFF00).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: const Color(0xFFDFFF00).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified,
                                color: Color(0xFFDFFF00),
                                size: 14,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Verified sources',
                                style: TextStyle(
                                  color: Color(0xFFDFFF00),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 35),
                    _buildAuthCard(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF111111).withOpacity(0.8),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: const Color(0xFFDFFF00).withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: AppColors.error, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 20),
          ],
          // Sign Up specific fields
          if (!_isLogin) ...[
            _InputField(
              label: 'Full Name',
              hint: 'Full Name',
              controller: _fullNameController,
              icon: FontAwesomeIcons.user,
            ),
            const SizedBox(height: 12),
            _InputField(
              label: 'Username',
              hint: 'Username',
              controller: _usernameController,
              icon: FontAwesomeIcons.at,
              keyboardType: TextInputType.text,
              inputFormatters: [
                FilteringTextInputFormatter.deny(RegExp(r'\s')),
              ],
            ),
            const SizedBox(height: 12),
          ],
          // Common fields (Email & Password)
          _InputField(
            label: 'Email',
            hint: 'Email',
            controller: _emailController,
            icon: FontAwesomeIcons.envelope,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          _InputField(
            label: 'Password',
            hint: 'Password',
            controller: _passwordController,
            icon: FontAwesomeIcons.lock,
            isPassword: true,
            obscureText: _obscurePassword,
            onToggleVisibility: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
          ),
          if (_isLogin) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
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
                    color: Colors.white54,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          // Main Action Button (Login/Sign Up)
          GestureDetector(
            onTap: _isLoading ? null : _submit,
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFDFFF00).withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: _isLoading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.black,
                  ),
                )
                    : Text(
                  _isLogin ? 'Continue' : 'Create account',
                  style: AppTextStyles.button.copyWith(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Divider with "or continue with"
          Row(
            children: [
              const Expanded(child: Divider(color: Colors.white10)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Or continue with',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 13,
                  ),
                ),
              ),
              const Expanded(child: Divider(color: Colors.white10)),
            ],
          ),
          const SizedBox(height: 20),
          // Google Sign In Button
          _SocialButton(
            icon: FontAwesomeIcons.google,
            label: 'Continue with Google',
            onTap: _isLoading ? () {} : _googleSignIn,
          ),
          const SizedBox(height: 24),
          // Toggle Login/Sign Up
          Center(
            child: GestureDetector(
              onTap: () => setState(() {
                _isLogin = !_isLogin;
                _errorMessage = null;
              }),
              child: RichText(
                text: TextSpan(
                  text: _isLogin
                      ? "Don't have an account? "
                      : "Already have an account? ",
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                  children: [
                    TextSpan(
                      text: _isLogin ? 'Sign Up' : 'Log In',
                      style: const TextStyle(
                        color: Color(0xFFDFFF00),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Security Notice
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, color: Colors.white30, size: 14),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Verification is read-only. Your data cannot be altered.',
                  style: TextStyle(color: Colors.white30, fontSize: 11),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Legal Links
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegalLink('Privacy Policy', 'https://omnimise.com/privacy'),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('•', style: TextStyle(color: Colors.white30)),
              ),
              _buildLegalLink(
                  'Terms & Conditions', 'https://omnimise.com/terms'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegalLink(String text, String url) {
    return GestureDetector(
      onTap: () async {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
      },
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 12,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SocialButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(icon, color: Colors.black87, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
                fontSize: 15,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final IconData icon;
  final bool isPassword;
  final bool obscureText;
  final VoidCallback? onToggleVisibility;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _InputField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.icon,
    this.isPassword = false,
    this.obscureText = false,
    this.onToggleVisibility,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          obscureText: obscureText,
          inputFormatters: inputFormatters,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white30, fontSize: 15),
            prefixIcon: Padding(
              padding: const EdgeInsets.all(12.0),
              child: FaIcon(icon, color: Colors.white30, size: 16),
            ),
            suffixIcon: isPassword
                ? GestureDetector(
              onTap: onToggleVisibility,
              child: Icon(
                obscureText ? Icons.visibility_off : Icons.visibility,
                color: Colors.white30,
                size: 20,
              ),
            )
                : null,
            filled: true,
            fillColor: const Color(0xFF1A1A1A),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                  color: const Color(0xFFDFFF00).withOpacity(0.3), width: 1),
            ),
          ),
        ),
      ],
    );
  }
}





// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../../providers/auth_provider.dart';
// import '../../utils/colors.dart';
// import '../../utils/text_styles.dart';
// import 'forgot_password_screen.dart';
// import 'verify_otp_screen.dart';
//
// class AuthScreen extends ConsumerStatefulWidget {
//   const AuthScreen({super.key});
//   @override
//   ConsumerState<AuthScreen> createState() => _AuthScreenState();
// }
//
// class _AuthScreenState extends ConsumerState<AuthScreen> {
//   bool _isLogin = true;
//   bool _isLoading = false;
//   bool _obscurePassword = true;
//   String? _errorMessage;
//
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _fullNameController = TextEditingController();
//   final TextEditingController _usernameController = TextEditingController();
//
//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     _fullNameController.dispose();
//     _usernameController.dispose();
//     super.dispose();
//   }
//
//   bool _isValidPassword(String password) {
//     final hasUppercase = RegExp(r'[A-Z]').hasMatch(password);
//     final hasNumber = RegExp(r'[0-9]').hasMatch(password);
//     final hasSpecialChar = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password);
//     final hasMinLength = password.length >= 8;
//
//     return hasUppercase && hasNumber && hasSpecialChar && hasMinLength;
//   }
//
//
//   Future<void> _submit() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });
//
//     final email = _emailController.text.trim();
//     final password = _passwordController.text.trim();
//     final fullName = _fullNameController.text.trim();
//     final username = _usernameController.text.trim();
//
//     if (email.isEmpty || password.isEmpty) {
//       setState(() {
//         _errorMessage = 'Please enter both email and password';
//         _isLoading = false;
//       });
//       return;
//     }
//
//     if (!_isLogin && (fullName.isEmpty || username.isEmpty)) {
//       setState(() {
//         _errorMessage = 'Please enter both full name and username';
//         _isLoading = false;
//       });
//       return;
//     }
//
//     // ✅ Username space validation (SIGN UP ONLY)
//     if (!_isLogin && username.contains(' ')) {
//       setState(() {
//         _errorMessage = 'Username cannot contain spaces';
//         _isLoading = false;
//       });
//       return;
//     }
//
//     // ✅ Password validation (SIGN UP ONLY)
//     if (!_isValidPassword(password)) {
//       setState(() {
//         _errorMessage =
//         'Password must be at least 8 characters and include 1 uppercase letter,'
//             'and 1 special character';
//         _isLoading = false;
//       });
//       return;
//     }
//
//
//     try {
//       if (_isLogin) {
//         await ref.read(authProvider.notifier).signIn(email, password);
//       } else {
//         await ref.read(authProvider.notifier).registerWithBackend(
//           email,
//           password,
//           {
//             'fullName': fullName,
//             'username': username,
//           },
//         );
//
//         if (mounted) {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => VerifyOtpScreen(email: email),
//             ),
//           );
//         }
//       }
//     } on FirebaseAuthException catch (e) {
//       setState(() {
//         _errorMessage = _getFirebaseErrorMessage(e);
//       });
//     } catch (e) {
//       setState(() {
//         _errorMessage = e.toString();
//       });
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }
//
//
//   // Future<void> _submit() async {
//   //   setState(() {
//   //     _isLoading = true;
//   //     _errorMessage = null;
//   //   });
//   //
//   //   final email = _emailController.text.trim();
//   //   final password = _passwordController.text.trim();
//   //   final fullName = _fullNameController.text.trim();
//   //   final username = _usernameController.text.trim();
//   //   if (email.isEmpty || password.isEmpty) {
//   //     setState(() {
//   //       _errorMessage = 'Please enter both email and password';
//   //       _isLoading = false;
//   //     });
//   //     return;
//   //   }
//   //   if (!_isLogin && (fullName.isEmpty || username.isEmpty)) {
//   //     setState(() {
//   //       _errorMessage = 'Please enter both full name and username';
//   //       _isLoading = false;
//   //     });
//   //     return;
//   //   }
//   //   try {
//   //     if (_isLogin ) {
//   //       await ref.read(authProvider.notifier).signIn(email, password);
//   //     } else {
//   //       await ref
//   //           .read(authProvider.notifier)
//   //           .registerWithBackend(email, password, {
//   //         'fullName': fullName,
//   //         'username': username,
//   //       });
//   //       if (mounted) {
//   //         Navigator.push(
//   //           context,
//   //           MaterialPageRoute(
//   //             builder: (context) => VerifyOtpScreen(email: email),
//   //           ),
//   //         );
//   //       }
//   //     }
//   //   } on FirebaseAuthException catch (e) {
//   //     setState(() {
//   //       _errorMessage = _getFirebaseErrorMessage(e);
//   //     });
//   //   } catch (e) {
//   //     setState(() {
//   //       _errorMessage = e.toString();
//   //     });
//   //   } finally {
//   //     if (mounted) {
//   //       setState(() {
//   //         _isLoading = false;
//   //       });
//   //     }
//   //   }
//   // }
//
//   String _getFirebaseErrorMessage(FirebaseAuthException e) {
//     switch (e.code) {
//       case 'user-not-found':
//         return 'No user found with this email';
//       case 'wrong-password':
//         return 'Incorrect password';
//       case 'email-already-in-use':
//         return 'An account already exists with this email';
//       case 'weak-password':
//         return 'Password is too weak';
//       case 'invalid-email':
//         return 'Invalid email address';
//       default:
//         return 'Authentication failed: ${e.message}';
//     }
//   }
//
//   Future<void> _googleSignIn() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });
//     try {
//       await ref.read(authProvider.notifier).signInWithGoogle();
//     } catch (e) {
//       setState(() {
//         _errorMessage = e.toString();
//       });
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF0A0F1C),
//       body: Stack(
//         children: [
//           Container(
//             color: const Color(0xFF0A0F1C),
//             width: double.infinity,
//             height: double.infinity,
//           ),
//           SingleChildScrollView(
//             child: SafeArea(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Center(
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Container(
//                             child: Image.asset(
//                               'assets/playstore2.png',
//                               height: 30,
//                               width: 30,
//                               fit: BoxFit.contain,
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           const Text(
//                             'Omnimise',
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 26,
//                               fontWeight: FontWeight.w600,
//                               letterSpacing: 0.3,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 35),
//                     Text(
//                       'Get everything\nverified here.',
//                       style: AppTextStyles.h1.copyWith(
//                         color: const Color(0xFFDFFF00),
//                         fontSize: 25,
//                         fontWeight: FontWeight.bold,
//                         height: 1.1,
//                       ),
//                     ),
//                     // const SizedBox(height: 10),
//                     // Text(
//                     //   'Careers • Education • Research • Grants • Opportunities.',
//                     //   style: AppTextStyles.bodySmall.copyWith(
//                     //     color: Colors.white60,
//                     //     fontSize: 13,
//                     //   ),
//                     // ),
//                     // const SizedBox(height: 10),
//                     // Text(
//                     //   'All authenticated from trusted sources.',
//                     //   style: AppTextStyles.bodySmall.copyWith(
//                     //     color: Colors.white60,
//                     //     fontSize: 13,
//                     //   ),
//                     // ),
//                     const SizedBox(height: 35),
//                     _buildAuthCard(),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildAuthCard() {
//     return Container(
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: const Color(0xFF111111).withOpacity(0.8),
//         borderRadius: BorderRadius.circular(28),
//         border: Border.all(
//           color: const Color(0xFFDFFF00).withOpacity(0.15),
//           width: 1,
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           // Center(
//           //   child: Text(
//           //     _isLogin ? 'Login to continue' : 'Get started',
//           //     style: AppTextStyles.h3.copyWith(
//           //       color: Colors.white,
//           //       fontWeight: FontWeight.bold,
//           //     ),
//           //   ),
//           // ),
//           const SizedBox(height: 17),
//           _SocialButton(
//             icon: FontAwesomeIcons.google,
//             label: 'Continue with Google',
//             onTap: _googleSignIn,
//           ),
//           const SizedBox(height: 15),
//           Row(
//             children: [
//               const Expanded(child: Divider(color: Colors.white10)),
//               const Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 16),
//                 child: Text('or', style: TextStyle(color: Colors.white30)),
//               ),
//               const Expanded(child: Divider(color: Colors.white10)),
//             ],
//           ),
//           const SizedBox(height: 20),
//           if (_errorMessage != null) ...[
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: AppColors.error.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Text(
//                 _errorMessage!,
//                 style: const TextStyle(color: AppColors.error, fontSize: 13),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//             const SizedBox(height: 16),
//           ],
//           if (!_isLogin) ...[
//             _InputField(
//               label: 'Full Name',
//               hint: 'Full Name',
//               controller: _fullNameController,
//               icon: FontAwesomeIcons.user,
//             ),
//             const SizedBox(height: 12),
//             // _InputField(
//             //   label: 'Username',
//             //   hint: 'Username',
//             //   controller: _usernameController,
//             //   icon: FontAwesomeIcons.at,
//             //
//             // ),
//             _InputField(
//               label: 'Username',
//               hint: 'Username',
//               controller: _usernameController,
//               icon: FontAwesomeIcons.at,
//               keyboardType: TextInputType.text,
//               inputFormatters: [
//                 FilteringTextInputFormatter.deny(RegExp(r'\s')),
//               ],
//             ),
//
//             const SizedBox(height: 12),
//           ],
//           _InputField(
//             label: 'Email',
//             hint: 'Email',
//             controller: _emailController,
//             icon: FontAwesomeIcons.envelope,
//             keyboardType: TextInputType.emailAddress,
//           ),
//           const SizedBox(height: 12),
//           _InputField(
//             label: 'Password',
//             hint: 'Password',
//             controller: _passwordController,
//             icon: FontAwesomeIcons.lock,
//             isPassword: true,
//             obscureText: _obscurePassword,
//             onToggleVisibility: () {
//               setState(() => _obscurePassword = !_obscurePassword);
//             },
//           ),
//           if (_isLogin) ...[
//             const SizedBox(height: 12),
//             Align(
//               alignment: Alignment.centerRight,
//               child: GestureDetector(
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => const ForgotPasswordScreen(),
//                     ),
//                   );
//                 },
//                 child: const Text(
//                   'Forgot Password?',
//                   style: TextStyle(
//                     color: Colors.white54,
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//           const SizedBox(height: 32),
//           GestureDetector(
//             onTap: _submit,
//             child: Container(
//               height: 56,
//               decoration: BoxDecoration(
//                 color: AppColors.accent,
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color: const Color(0xFFDFFF00).withOpacity(0.2),
//                     blurRadius: 12,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Center(
//                 child: _isLoading
//                     ? const SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                     : Text(
//                         _isLogin ? 'Login' : 'Create account',
//                         style: AppTextStyles.button.copyWith(
//                           color: Colors.black,
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 24),
//           Center(
//             child: GestureDetector(
//               onTap: () => setState(() {
//                 _isLogin = !_isLogin;
//                 _errorMessage = null;
//               }),
//               child: RichText(
//                 text: TextSpan(
//                   text: _isLogin
//                       ? "Don't have an account? "
//                       : "Already have an account? ",
//                   style: const TextStyle(color: Colors.white54, fontSize: 13),
//                   children: [
//                     TextSpan(
//                       text: _isLogin ? 'Sign Up' : 'Log In',
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 24),
//           const Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.lock_outline, color: Colors.white30, size: 14),
//               SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   'Verification is read-only. Your data cannot be altered.',
//                   style: TextStyle(color: Colors.white30, fontSize: 11),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 24),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               _buildLegalLink('Privacy Policy', 'https://omnimise.com/privacy'),
//               const Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 8),
//                 child: Text('•', style: TextStyle(color: Colors.white30)),
//               ),
//               _buildLegalLink(
//                   'Terms & Conditions', 'https://omnimise.com/terms'),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildLegalLink(String text, String url) {
//     return GestureDetector(
//       onTap: () async {
//         final uri = Uri.parse(url);
//         if (await canLaunchUrl(uri)) {
//           await launchUrl(uri);
//         }
//       },
//       child: Text(
//         text,
//         style: const TextStyle(
//           color: Colors.white54,
//           fontSize: 12,
//           decoration: TextDecoration.underline,
//         ),
//       ),
//     );
//   }
// }
//
// class _SocialButton extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final VoidCallback onTap;
//
//   const _SocialButton({
//     required this.icon,
//     required this.label,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         height: 35,
//         width: double.infinity,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(14),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             FaIcon(icon, color: Colors.black87, size: 18),
//             const SizedBox(width: 12),
//             Text(
//               label,
//               style: const TextStyle(
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black87,
//                 fontSize: 15,
//                 letterSpacing: 0.2,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _InputField extends StatelessWidget {
//   final String label;
//   final String hint;
//   final TextEditingController controller;
//   final IconData icon;
//   final bool isPassword;
//   final bool obscureText;
//   final VoidCallback? onToggleVisibility;
//   final TextInputType keyboardType;
//   final List<TextInputFormatter>? inputFormatters;
//
//
//   const _InputField({
//     required this.label,
//     required this.hint,
//     required this.controller,
//     required this.icon,
//     this.isPassword = false,
//     this.obscureText = false,
//     this.onToggleVisibility,
//     this.keyboardType = TextInputType.text,
//     this.inputFormatters,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (false)
//           // ignore: dead_code
//           Padding(
//             padding: const EdgeInsets.only(left: 4, bottom: 8),
//             child: Text(
//               label,
//               style: const TextStyle(color: Colors.white70, fontSize: 13),
//             ),
//           ),
//         TextField(
//           controller: controller,
//           obscureText: obscureText,
//           inputFormatters: inputFormatters,
//           keyboardType: keyboardType,
//           style: const TextStyle(color: Colors.white, fontSize: 15),
//           decoration: InputDecoration(
//             hintText: hint,
//             hintStyle: const TextStyle(color: Colors.white30, fontSize: 15),
//             prefixIcon: Padding(
//               padding: const EdgeInsets.all(12.0),
//               child: FaIcon(icon, color: Colors.white30, size: 16),
//             ),
//             suffixIcon: isPassword
//                 ? GestureDetector(
//                     onTap: onToggleVisibility,
//                     child: Icon(
//                       obscureText ? Icons.visibility : Icons.visibility_off,
//                       color: Colors.white30,
//                       size: 18,
//                     ),
//                   )
//                 : null,
//             filled: true,
//             fillColor: const Color(0xFF1A1A1A),
//             contentPadding:
//                 const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide(
//                   color: const Color(0xFFDFFF00).withOpacity(0.3), width: 1),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
