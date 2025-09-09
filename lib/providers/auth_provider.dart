import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;

  AuthProvider();

  bool get isAuthenticated => _isAuthenticated;

  // Call this when user signs in after successful login
  Future<void> setAuthenticated(bool value) async {
    _isAuthenticated = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_authenticated', value);
    notifyListeners();
  }

  // Sign out logic: clear persisted user session and go to login screen
  Future<void> signOut(BuildContext context) async {
    try {
      // If you use FirebaseAuth:
      // await FirebaseAuth.instance.signOut();

      // Clear any stored tokens or preferences you need removed:
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('is_authenticated');
      // Clear any other user-specific keys as needed
      _isAuthenticated = false;
      notifyListeners();

      // Navigate to login and remove all previous routes
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    } catch (e) {
      // Handle error gracefully and show a snack
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Sign out failed: ${e.toString()}'),
      ));
    }
  }

  // Delete account logic placeholder:
  // If you are using FirebaseAuth: call currentUser.delete() after re-auth if required.
  // For demonstration we clear local data and navigate to login.
  Future<void> deleteAccount(BuildContext context) async {
    final scaffold = ScaffoldMessenger.of(context);
    try {
      // Example Firebase deletion (requires firebase_auth and reauth in some cases):
      // final user = FirebaseAuth.instance.currentUser;
      // if (user != null) {
      //   await user.delete();
      // }

      // Clear persisted data
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      _isAuthenticated = false;
      notifyListeners();

      scaffold.showSnackBar(const SnackBar(content: Text('Account deleted (local placeholder).')));

      // Navigate to login and remove back stack
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    } catch (e) {
      scaffold.showSnackBar(SnackBar(content: Text('Failed to delete account: ${e.toString()}')));
    }
  }
}