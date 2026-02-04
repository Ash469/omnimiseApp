import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user_model.dart';
import '../../services/user_service.dart';
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';

class EditProfileDialog extends ConsumerStatefulWidget {
  final UserModel user;
  const EditProfileDialog({super.key, required this.user});

  @override
  ConsumerState<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends ConsumerState<EditProfileDialog> {
  late TextEditingController nameCtrl;
  late TextEditingController usernameCtrl;

  bool loading = false;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.user.name);
    usernameCtrl = TextEditingController(text: widget.user.username);
  }

  Future<void> _save() async {
    setState(() => loading = true);
    try {
      await UserService().updateMe({
        'name': nameCtrl.text.trim(),
        'username': usernameCtrl.text.trim(),
      });

      await ref.read(authProvider.notifier).refreshUser();
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Dialog(
        backgroundColor: const Color(0xFF0A0F1C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Edit Profile',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              const SizedBox(height: 15),

              // Username
              TextField(
                controller: usernameCtrl,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
                textCapitalization: TextCapitalization.none, // 👈 no auto caps
                inputFormatters: [
                  FilteringTextInputFormatter.deny(RegExp(r'\s')), // 👈 no spaces
                  TextInputFormatter.withFunction((oldValue, newValue) {
                    return newValue.copyWith(
                      text: newValue.text.toLowerCase(), // 👈 force lowercase
                    );
                  }),
                ],
                decoration: const InputDecoration(
                  labelText: 'Username',
                  labelStyle: TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 16,
                  ),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white54),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Name
              TextField(
                controller: nameCtrl,
                style: const TextStyle(
                    color: Colors.white,fontSize: 13,
                    fontWeight: FontWeight.bold
                ), // 👈 typed text color
                decoration: const InputDecoration(
                  labelText: 'Name',
                  labelStyle: TextStyle(color: AppColors.textTertiary, fontSize: 16,
                  ), // 👈 label color
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white54),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Email (read-only)
              TextField(
                enabled: false,
                controller: TextEditingController(text: widget.user.email),
                style: const TextStyle(
                  color: Colors.white70, // 👈 SHOW EMAIL TEXT
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
                decoration: const InputDecoration(
                  labelText: 'Email',
                  labelStyle: TextStyle(
                    color: AppColors.textTertiary,
                    fontSize: 16,
                  ),
                  floatingLabelStyle: TextStyle(
                    color: AppColors.textTertiary,
                  ),
                  disabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
              ),


              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent, // 🟡 yellow background
                    foregroundColor: Colors.black,     // 🖤 text color
                    disabledBackgroundColor:
                    AppColors.accent.withOpacity(0.6),
                    disabledForegroundColor: Colors.black54,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: loading
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.black, // loader black
                    ),
                  )
                      : const Text(
                    'Save',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
