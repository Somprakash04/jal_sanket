import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  static const _prefKey = 'app_language';

  // Default language
  String _selectedLanguage = 'English';

  LanguageProvider() {
    _loadFromPrefs();
  }

  /// Currently selected language (English, Hindi, Bengali)
  String get selectedLanguage => _selectedLanguage;

  /// Return the short language code
  String get localeCode {
    switch (_selectedLanguage) {
      case 'Hindi':
        return 'hi';
      case 'Bengali':
        return 'bn';
      default:
        return 'en';
    }
  }

  /// Return a proper Locale for MaterialApp
  Locale get locale => Locale(localeCode);

  /// List of supported languages
  List<String> get supportedLanguages => const ['English', 'Hindi', 'Bengali'];

  /// Load saved language from SharedPreferences
  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _selectedLanguage = prefs.getString(_prefKey) ?? 'English';
    notifyListeners();
  }

  /// Set a new language
  Future<void> setLanguage(String language) async {
    if (!supportedLanguages.contains(language)) return;
    _selectedLanguage = language;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, language);
  }

  /// Simple translations (map-based)
  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'settings': 'Settings',
      'settings_subtitle': 'Manage your account and application preferences.',
      'display': 'Display',
      'language_label': 'Language',
      'theme_label': 'Theme',
      'account': 'Account',
      'sign_out': 'Sign Out',
      'delete_account': 'Delete Account',
      'cancel': 'Cancel',
      'confirm': 'Confirm',
      'sign_out_confirm': 'Are you sure you want to sign out?',
      'delete_account_confirm':
      'Permanently delete your account and all associated data. This action cannot be undone.',
      'dashboard_title': 'Dashboard',
      'welcome_message': 'Welcome to Jal Rakshak',
      'open_settings': 'Open Settings',
    },
    'hi': {
      'settings': 'सेटिंग्स',
      'settings_subtitle': 'अपने खाते और एप्लिकेशन प्राथमिकताएँ प्रबंधित करें।',
      'display': 'डिस्प्ले',
      'language_label': 'भाषा',
      'theme_label': 'थीम',
      'account': 'खाता',
      'sign_out': 'साइन आउट',
      'delete_account': 'खाता हटाएँ',
      'cancel': 'रद्द करें',
      'confirm': 'पुष्टि करें',
      'sign_out_confirm': 'क्या आप सुनिश्चित हैं कि आप साइन आउट करना चाहते हैं?',
      'delete_account_confirm':
      'अपने खाते और सभी संबंधित डेटा को स्थायी रूप से हटा दें। इसे पूर्ववत नहीं किया जा सकता।',
      'dashboard_title': 'डैशबोर्ड',
      'welcome_message': 'जल रक्षक में आपका स्वागत है',
      'open_settings': 'सेटिंग्स खोलें',
    },
    'bn': {
      'settings': 'সেটিংস',
      'settings_subtitle': 'আপনার অ্যাকাউন্ট এবং অ্যাপ্লিকেশন পছন্দগুলি পরিচালনা করুন।',
      'display': 'ডিসপ্লে',
      'language_label': 'ভাষা',
      'theme_label': 'থিম',
      'account': 'অ্যাকাউন্ট',
      'sign_out': 'সাইন আউট',
      'delete_account': 'অ্যাকাউন্ট মোছা',
      'cancel': 'বাতিল',
      'confirm': 'নিশ্চিত করুন',
      'sign_out_confirm': 'আপনি কি নিশ্চিত যে আপনি সাইন আউট করতে চান?',
      'delete_account_confirm':
      'আপনার অ্যাকাউন্ট এবং সম্পর্কিত সমস্ত ডেটা স্থায়ীভাবে মুছে ফেলুন। এটি পূর্বাবস্থায় ফেরত নেই।',
      'dashboard_title': 'ড্যাশবোর্ড',
      'welcome_message': 'জল রক্ষকের মধ্যে আপনাকে স্বাগত',
      'open_settings': 'সেটিংস খুলুন',
    },
  };

  /// Helper function to translate a key
  String t(String key) {
    final code = localeCode;
    final map = _localizedValues[code] ?? _localizedValues['en']!;
    return map[key] ?? _localizedValues['en']![key] ?? key;
  }
}
