import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/drawer_menu.dart';

class SettingsScreen extends StatefulWidget {
  static const routeName = '/settings';
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _processing = false;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    t(String key) => languageProvider.t(key);

    return Scaffold(
      appBar: AppBar(
        title: Text(t('settings')),
        backgroundColor: Colors.teal[400],
        elevation: 0,
      ),
      drawer: const DrawerMenu(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('settings'),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              t('settings_subtitle'),
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 24),

            _buildSettingsCard(
              title: t('display'),
              description: t('settings_subtitle'),
              children: [
                _buildDropdown(
                  label: t('language_label'),
                  value: languageProvider.selectedLanguage,
                  items: languageProvider.supportedLanguages,
                  onChanged: (value) {
                    if (value != null) {
                      languageProvider.setLanguage(value);
                      // Show a toast/snackbar to notify user that language changed
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('$value selected'),
                        duration: const Duration(seconds: 1),
                      ));
                    }
                  },
                ),
                const SizedBox(height: 20),
                _buildDropdown(
                  label: t('theme_label'),
                  value: themeProvider.themeModeName,
                  items: const [ 'Light', 'Dark'],
                  onChanged: (value) {
                    if (value != null) {
                      themeProvider.setThemeMode(value);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('$value theme applied'),
                        duration: const Duration(milliseconds: 900),
                      ));
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            _buildSettingsCard(
              title: t('account'),
              description: '',
              children: [
                _buildButton(
                  label: t('sign_out'),
                  color: Theme.of(context).colorScheme.surface,
                  textColor: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black,
                  borderColor: Colors.grey.shade300,
                  onPressed: () => _confirmAction(
                    context,
                    title: t('sign_out'),
                    message: t('sign_out_confirm'),
                    onConfirm: () async {
                      setState(() => _processing = true);
                      await authProvider.signOut(context);
                      setState(() => _processing = false);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                _buildButton(
                  label: t('delete_account'),
                  color: Colors.red,
                  textColor: Colors.white,
                  borderColor: Colors.red.shade700,
                  onPressed: () => _confirmAction(
                    context,
                    title: t('delete_account'),
                    message: t('delete_account_confirm'),
                    onConfirm: () async {
                      setState(() => _processing = true);
                      await authProvider.deleteAccount(context);
                      setState(() => _processing = false);
                    },
                  ),
                ),
                if (_processing) ...[
                  const SizedBox(height: 12),
                  const Center(child: CircularProgressIndicator()),
                ]
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard({
    required String title,
    required String description,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(description, style: const TextStyle(color: Colors.black54, fontSize: 14)),
          ],
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: items.contains(value) ? value : items.first,
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildButton({
    required String label,
    required Color color,
    required Color textColor,
    required Color borderColor,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          side: BorderSide(color: borderColor),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
        ),
        onPressed: onPressed,
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _confirmAction(BuildContext context,
      {required String title, required String message, required VoidCallback onConfirm}) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            child: Text(Provider.of<LanguageProvider>(context, listen: false).t('cancel')),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            child: Text(Provider.of<LanguageProvider>(context, listen: false).t('confirm'),
                style: TextStyle(color: title == 'Delete Account' || title.contains('Delete') ? Colors.red : null)),
            onPressed: () {
              Navigator.of(ctx).pop();
              onConfirm();
            },
          ),
        ],
      ),
    );
  }
}