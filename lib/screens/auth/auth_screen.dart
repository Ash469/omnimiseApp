import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../widgets/common/custom_button.dart';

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
    try {
      if (_isLogin) {
        await ref.read(authProvider.notifier).signIn(email, password);
      } else {
        await ref.read(authProvider.notifier).signUp(email, password, {
          'fullName': fullName,
          'username': username,
        });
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
      backgroundColor: const Color(0xFF000000),
      body: Stack(
        children: [
          // Black Background
          Container(
            color: const Color(0xFF000000),
            width: double.infinity,
            height: double.infinity,
          ),

          // // Top Right Glow Effect
          // Positioned(
          //   top: -100,
          //   right: -100,
          //   child: Container(
          //     height: 400,
          //     width: 400,
          //     decoration: BoxDecoration(
          //       shape: BoxShape.circle,
          //       gradient: RadialGradient(
          //         colors: [
          //           const Color(0xFF9ACD32).withOpacity(0.3),
          //           const Color(0xFF9ACD32).withOpacity(0.15),
          //           const Color(0xFF9ACD32).withOpacity(0.0),
          //         ],
          //         stops: const [0.0, 0.5, 1.0],
          //       ),
          //     ),
          //   ),
          // ),
          //
          // // Bottom Left Glow Effect
          // Positioned(
          //   bottom: 100,
          //   left: -150,
          //   child: Container(
          //     height: 350,
          //     width: 350,
          //     decoration: BoxDecoration(
          //       shape: BoxShape.circle,
          //       gradient: RadialGradient(
          //         colors: [
          //           const Color(0xFF9ACD32).withOpacity(0.25),
          //           const Color(0xFF9ACD32).withOpacity(0.1),
          //           const Color(0xFF9ACD32).withOpacity(0.0),
          //         ],
          //         stops: const [0.0, 0.5, 1.0],
          //       ),
          //     ),
          //   ),
          // ),

          SingleChildScrollView(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),

                    // Header Logo & Name
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            child: Image.asset(
                              'assets/playstore.png',
                              height: 20,
                              width: 20,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Omnimise',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 35),

                    // Main Title
                    Text(
                      'Get everything\nverified here.',
                      style: AppTextStyles.h1.copyWith(
                        color: const Color(0xFFDFFF00),
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        height: 1.1,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'Careers • Education • Research • Grants • Opportunities.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white60,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'All authenticated from trusted sources.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white60,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 35),

                    // Auth Card
                    _buildAuthCard(),

                    const SizedBox(height: 30),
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
      padding: const EdgeInsets.all(18),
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
          Center(
            child: Text(
              _isLogin ? 'Login to continue' : 'Get started',
              style: AppTextStyles.h3.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 17),
          _SocialButton(
            icon: FontAwesomeIcons.google,
            label: 'Continue with Google',
            onTap: _googleSignIn,
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              const Expanded(child: Divider(color: Colors.white10)),
              const Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('or', style: TextStyle(color: Colors.white30)),
              ),
              const Expanded(child: Divider(color: Colors.white10)),
            ],
          ),
          const SizedBox(height: 20),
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
            const SizedBox(height: 16),
          ],
          if (!_isLogin) ...[
            _InputField(
              label: 'Full Name',
              hint: 'Full Name',
              controller: _fullNameController,
              icon: FontAwesomeIcons.user,
            ),
            const SizedBox(height: 12),
          ],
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
          const SizedBox(height: 32),
          GestureDetector(
            onTap: _submit,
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
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        _isLogin ? 'Login' : 'Create account',
                        style: AppTextStyles.button.copyWith(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 24),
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
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, color: Colors.white30, size: 14),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Verification is read-only. Your data cannot be altered.',
                  style: TextStyle(color: Colors.white30, fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
        // child: Column(
        //   crossAxisAlignment: CrossAxisAlignment.stretch,
        //   children: [
        //     const Center(
        //       child: Text(
        //         'Get started',
        //         style: TextStyle(
        //           color: Colors.white,
        //           fontSize: 18,
        //           fontWeight: FontWeight.w600,
        //           letterSpacing: 0.2,
        //         ),
        //       ),
        //     ),
        //
        //     const SizedBox(height: 24),
        //
        //     // Google Sign In Button
        //     _SocialButton(
        //       icon: FontAwesomeIcons.google,
        //       label: 'Continue with Google',
        //       onTap: _googleSignIn,
        //     ),
        //
        //     const SizedBox(height: 20),
        //
        //     // Divider with "or"
        //     Row(
        //       children: [
        //         Expanded(
        //           child: Container(
        //             height: 1,
        //             color: Colors.white.withOpacity(0.1),
        //           ),
        //         ),
        //         Padding(
        //           padding: const EdgeInsets.symmetric(horizontal: 16),
        //           child: Text(
        //             'or',
        //             style: TextStyle(
        //               color: Colors.white.withOpacity(0.4),
        //               fontSize: 13,
        //               fontWeight: FontWeight.w400,
        //             ),
        //           ),
        //         ),
        //         Expanded(
        //           child: Container(
        //             height: 1,
        //             color: Colors.white.withOpacity(0.1),
        //           ),
        //         ),
        //       ],
        //     ),
        //
        //     const SizedBox(height: 20),
        //
        //     // Error Message
        //     if (_errorMessage != null) ...[
        //       Container(
        //         padding: const EdgeInsets.all(12),
        //         decoration: BoxDecoration(
        //           color: AppColors.error.withOpacity(0.1),
        //           borderRadius: BorderRadius.circular(12),
        //         ),
        //         child: Text(
        //           _errorMessage!,
        //           style: const TextStyle(color: AppColors.error, fontSize: 13),
        //           textAlign: TextAlign.center,
        //         ),
        //       ),
        //       const SizedBox(height: 16),
        //     ],
        //
        //     // Full Name Field (only for sign up)
        //     if (!_isLogin) ...[
        //       _InputField(
        //         hint: 'Full Name',
        //         controller: _fullNameController,
        //         icon: FontAwesomeIcons.user,
        //       ),
        //       const SizedBox(height: 12),
        //     ],
        //
        //     // Email Field
        //     _InputField(
        //       hint: 'Email',
        //       controller: _emailController,
        //       icon: FontAwesomeIcons.envelope,
        //       keyboardType: TextInputType.emailAddress,
        //     ),
        //
        //     const SizedBox(height: 12),
        //
        //     // Password Field
        //     _InputField(
        //       hint: 'Password',
        //       controller: _passwordController,
        //       icon: FontAwesomeIcons.lock,
        //       isPassword: true,
        //       obscureText: _obscurePassword,
        //       onToggleVisibility: () {
        //         setState(() => _obscurePassword = !_obscurePassword);
        //       },
        //     ),
        //
        //     const SizedBox(height: 24),
        //
        //     // Create Account / Login Button
        //     GestureDetector(
        //       onTap: _submit,
        //       child: Container(
        //         height: 54,
        //         decoration: BoxDecoration(
        //           gradient: const LinearGradient(
        //             colors: [
        //               AppColors.accent,
        //               Color(0xFFC0ED5C),
        //             ],
        //             begin: Alignment.topLeft,
        //             end: Alignment.bottomRight,
        //           ),
        //           borderRadius: BorderRadius.circular(14),
        //           boxShadow: [
        //             BoxShadow(
        //               color: AppColors.accent.withOpacity(0.5),
        //               blurRadius: 30,
        //               spreadRadius: 2,
        //               offset: const Offset(0, 10),
        //             ),
        //             BoxShadow(
        //               color: AppColors.accent.withOpacity(0.3),
        //               blurRadius: 50,
        //               spreadRadius: 0,
        //               offset: const Offset(0, 20),
        //             ),
        //           ],
        //         ),
        //         child: Center(
        //           child: _isLoading
        //               ? const SizedBox(
        //                   height: 20,
        //                   width: 20,
        //                   child: CircularProgressIndicator(
        //                     strokeWidth: 2,
        //                     color: Colors.white,
        //                   ),
        //                 )
        //               : Text(
        //                   _isLogin ? 'Log in' : 'Create account',
        //                   style: const TextStyle(
        //                     color: Colors.white,
        //                     fontSize: 16,
        //                     fontWeight: FontWeight.w600,
        //                     letterSpacing: 0.3,
        //                   ),
        //                 ),
        //         ),
        //       ),
        //     ),
        //
        //     const SizedBox(height: 24),
        //
        //     // Toggle Login/Signup
        //     Center(
        //       child: GestureDetector(
        //         onTap: () => setState(() {
        //           _isLogin = !_isLogin;
        //           _errorMessage = null;
        //         }),
        //         child: RichText(
        //           text: TextSpan(
        //             text: _isLogin
        //                 ? "Don't have an account? "
        //                 : "Already have an account? ",
        //             style: TextStyle(
        //               color: Colors.white.withOpacity(0.5),
        //               fontSize: 13,
        //               fontWeight: FontWeight.w400,
        //             ),
        //             children: [
        //               TextSpan(
        //                 text: _isLogin ? 'Sign up' : 'Log in',
        //                 style: const TextStyle(
        //                   color: Colors.white,
        //                   fontWeight: FontWeight.w600,
        //                 ),
        //               ),
        //             ],
        //           ),
        //         ),
        //       ),
        //     ),
        //
        //     const SizedBox(height: 24),
        //
        //     // Security Note
        //     Row(
        //       mainAxisAlignment: MainAxisAlignment.center,
        //       crossAxisAlignment: CrossAxisAlignment.start,
        //       children: [
        //         Icon(
        //           Icons.lock_outline,
        //           color: Colors.white.withOpacity(0.3),
        //           size: 14,
        //         ),
        //         const SizedBox(width: 8),
        //         Expanded(
        //           child: Text(
        //             'Verification is read-only. Your data cannot be altered.',
        //             style: TextStyle(
        //               color: Colors.white.withOpacity(0.3),
        //               fontSize: 11,
        //               height: 1.4,
        //               fontWeight: FontWeight.w400,
        //             ),
        //             textAlign: TextAlign.center,
        //           ),
        //         ),
        //       ],
        //     ),
        //   ],
        // ),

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
        height: 35,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(icon, color: Colors.black87, size: 18),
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

  const _InputField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.icon,
    this.isPassword = false,
    this.obscureText = false,
    this.onToggleVisibility,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (false) // Explicitly hide labels if they are not in the design
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
        TextField(
          controller: controller,
          obscureText: obscureText,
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
                      obscureText ? Icons.visibility : Icons.visibility_off,
                      color: Colors.white30,
                      size: 18,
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


// class _InputField extends StatelessWidget {
//   final String hint;
//   final TextEditingController controller;
//   final IconData icon;
//   final bool isPassword;
//   final bool obscureText;
//   final VoidCallback? onToggleVisibility;
//   final TextInputType keyboardType;
//
//   const _InputField({
//     required this.hint,
//     required this.controller,
//     required this.icon,
//     this.isPassword = false,
//     this.obscureText = false,
//     this.onToggleVisibility,
//     this.keyboardType = TextInputType.text,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return TextField(
//       controller: controller,
//       obscureText: obscureText,
//       keyboardType: keyboardType,
//       style: const TextStyle(
//         color: Colors.white,
//         fontSize: 15,
//         fontWeight: FontWeight.w400,
//       ),
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: TextStyle(
//           color: Colors.white.withOpacity(0.35),
//           fontSize: 15,
//           fontWeight: FontWeight.w400,
//         ),
//         prefixIcon: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: FaIcon(
//             icon,
//             color: Colors.white.withOpacity(0.35),
//             size: 16,
//           ),
//         ),
//         suffixIcon: isPassword
//             ? GestureDetector(
//                 onTap: onToggleVisibility,
//                 child: Icon(
//                   obscureText
//                       ? Icons.visibility_off_outlined
//                       : Icons.visibility_outlined,
//                   color: Colors.white.withOpacity(0.35),
//                   size: 20,
//                 ),
//               )
//             : null,
//         filled: true,
//         fillColor: const Color(0xFF1A1A1A),
//         contentPadding:
//             const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: BorderSide(
//             color: Colors.white.withOpacity(0.08),
//             width: 1,
//           ),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: BorderSide(
//             color: Colors.white.withOpacity(0.08),
//             width: 1,
//           ),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: const BorderSide(
//             color: Color(0xFF9ACD32),
//             width: 1.5,
//           ),
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import '../../providers/auth_provider.dart';
// import '../../utils/colors.dart';
// import '../../utils/text_styles.dart';
// import '../../widgets/common/custom_button.dart';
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
//     if (email.isEmpty || password.isEmpty) {
//       setState(() {
//         _errorMessage = 'Please enter both email and password';
//         _isLoading = false;
//       });
//       return;
//     }
//     if (!_isLogin && (fullName.isEmpty || username.isEmpty)) {
//       setState(() {
//         _errorMessage = 'Please enter both full name and username';
//         _isLoading = false;
//       });
//       return;
//     }
//     try {
//       if (_isLogin) {
//         await ref.read(authProvider.notifier).signIn(email, password);
//       } else {
//         await ref.read(authProvider.notifier).signUp(email, password, {
//           'fullName': fullName,
//           'username': username,
//         });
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
//       backgroundColor: Colors.black,
//       body: Stack(
//         children: [
//           // Background Glow Effects
//           Container(
//             color: Colors.black,
//             width: double.infinity,
//             height: double.infinity,
//           ),
//           Positioned(
//             top: -100,
//             left: -50,
//             child: Container(
//               height: 300,
//               width: 300,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: const Color(0xFFDFFF00).withOpacity(0.05),
//                 boxShadow: [
//                   BoxShadow(
//                     color: const Color(0xFFDFFF00).withOpacity(0.1),
//                     blurRadius: 100,
//                     spreadRadius: 50,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           Positioned(
//             bottom: 100,
//             right: -50,
//             child: Container(
//               height: 250,
//               width: 250,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: const Color(0xFFDFFF00).withOpacity(0.03),
//                 boxShadow: [
//                   BoxShadow(
//                     color: const Color(0xFFDFFF00).withOpacity(0.08),
//                     blurRadius: 100,
//                     spreadRadius: 40,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//           SingleChildScrollView(
//             child: SafeArea(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 24),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const SizedBox(height: 20),
//                     // Header Logo & Name
//                     Row(
//                       children: [
//                         Image.asset(
//                           'assets/playstore.png',
//                           height: 32,
//                           width: 32,
//                           fit: BoxFit.contain,
//                         ),
//                         const SizedBox(width: 12),
//                         Text(
//                           'Omnimise',
//                           style: AppTextStyles.h1.copyWith(
//                             color: Colors.white,
//                             fontSize: 24,
//                             fontWeight: FontWeight.bold,
//                             letterSpacing: 0.5,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 50),
//                     // Main Title
//                     Text(
//                       'Get verified\neverywhere.',
//                       style: AppTextStyles.h1.copyWith(
//                         color: const Color(0xFFDFFF00),
//                         fontSize: 34,
//                         fontWeight: FontWeight.bold,
//                         height: 1.1,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     // Subtitle
//                     Text(
//                       'One place to verify everything you\'ve earned.',
//                       style: AppTextStyles.bodyLarge.copyWith(
//                         color: Colors.white.withOpacity(0.9),
//                         fontSize: 16,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'Careers • Education • Research • Grants • Opportunities.',
//                       style: AppTextStyles.bodySmall.copyWith(
//                         color: Colors.white60,
//                         fontSize: 13,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'All authenticated from trusted sources.',
//                       style: AppTextStyles.bodySmall.copyWith(
//                         color: Colors.white60,
//                         fontSize: 13,
//                       ),
//                     ),
//                     const SizedBox(height: 40),
//
//                     // Auth Card Logic
//                     _buildAuthCard(),
//
//                     const SizedBox(height: 40),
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
//       padding: const EdgeInsets.all(24),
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
//           Center(
//             child: Text(
//               _isLogin ? 'Login to continue' : 'Get started',
//               style: AppTextStyles.h3.copyWith(
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           const SizedBox(height: 24),
//           _SocialButton(
//             icon: FontAwesomeIcons.google,
//             label: 'Continue with Google',
//             onTap: _googleSignIn,
//           ),
//           const SizedBox(height: 20),
//           Row(
//             children: [
//               const Expanded(child: Divider(color: Colors.white10)),
//               const Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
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
//           const SizedBox(height: 32),
//           GestureDetector(
//             onTap: _submit,
//             child: Container(
//               height: 56,
//               decoration: BoxDecoration(
//                 gradient: const LinearGradient(
//                   colors: [
//                     Color(0xFF88CC00),
//                     Color(0xFF558800),
//                   ],
//                 ),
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
//                           color: Colors.white,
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
//         ],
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
//         height: 56,
//         width: double.infinity,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             FaIcon(icon, color: Colors.blue, size: 20),
//             const SizedBox(width: 12),
//             Text(
//               label,
//               style: const TextStyle(
//                 fontWeight: FontWeight.w600,
//                 color: Colors.black87,
//                 fontSize: 15,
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
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (false) // Explicitly hide labels if they are not in the design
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
