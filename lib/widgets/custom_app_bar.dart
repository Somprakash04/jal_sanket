import 'package:flutter/material.dart';

enum AuthScreen { login, signup }

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showAuthActions;
  final VoidCallback? onMenuPressed;
  final VoidCallback? onUserPressed;
  final AuthScreen? currentScreen;

  const CustomAppBar({
    super.key,
    this.showAuthActions = true,
    this.onMenuPressed,
    this.onUserPressed,
    this.currentScreen,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Color(0xff2ca58d);
    final backgroundColor = Color(0xFFF8FAFB);
    final textLightColor = Colors.black54;

    return AppBar(
      backgroundColor: backgroundColor,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.menu, color: textLightColor),
        onPressed: onMenuPressed ?? () {},
      ),
      actions: showAuthActions
          ? [
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: currentScreen == AuthScreen.login ? Colors.white : primaryColor, backgroundColor:
            currentScreen == AuthScreen.login ? primaryColor : Colors.transparent,
            side: BorderSide(color: primaryColor),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          ),
          icon: Icon(Icons.login, size: 20,
              color: currentScreen == AuthScreen.login ? Colors.white : primaryColor),
          label: Text("Login", style: TextStyle(fontWeight: FontWeight.w600)),
          onPressed: () {
            if (currentScreen != AuthScreen.login) {
              Navigator.pushReplacementNamed(context, '/login');
            }
          },
        ),
        SizedBox(width: 10),
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: currentScreen == AuthScreen.signup ? Colors.white : primaryColor, backgroundColor:
            currentScreen == AuthScreen.signup ? primaryColor : Colors.transparent,
            side: BorderSide(color: primaryColor),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          ),
          icon: Icon(Icons.person_add, size: 20,
              color: currentScreen == AuthScreen.signup ? Colors.white : primaryColor),
          label: Text("Sign Up", style: TextStyle(fontWeight: FontWeight.w600)),
          onPressed: () {
            if (currentScreen != AuthScreen.signup) {
              Navigator.pushReplacementNamed(context, '/signup');
            }
          },
        ),
        SizedBox(width: 10),
      ]
          : [
        IconButton(
          icon: Icon(Icons.person_outline, color: textLightColor),
          onPressed: onUserPressed ?? () {},
        )
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}