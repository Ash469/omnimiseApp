import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/colors.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBackButton;
  final bool showDrawer;
  const CustomAppBar({
    Key? key,
    required this.title,
    this.actions,
    this.leading,
    this.showBackButton = true,
    this.showDrawer = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AppBar(
        primary: false,
        backgroundColor: AppColors.glassDark,
        elevation: 0,
        centerTitle: true,
        leading: leading ??
            (showBackButton && Navigator.canPop(context)
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  )
                : showDrawer
                    ? Builder(
                        builder: (context) => IconButton(
                          icon: const Icon(Icons.menu_rounded,
                              color: Colors.white, size: 26),
                          onPressed: () => Scaffold.of(context).openDrawer(),
                        ),
                      )
                    : null),
        title: Text(
          title,
          style: GoogleFonts.robotoSlab(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: actions,
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
