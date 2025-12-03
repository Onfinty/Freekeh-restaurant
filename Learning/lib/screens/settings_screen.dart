// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onfinty_store/constants/app_constants.dart';
import 'package:onfinty_store/providers/settings_provider.dart';
import 'package:onfinty_store/providers/favorites_provider.dart';
import 'package:onfinty_store/services/hive_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: AppConstants.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Settings',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppConstants.getTextColor(context),
          ),
        ),
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(2.0),
          child: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppConstants.primaryViolet.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppConstants.primaryViolet.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                color: AppConstants.primaryViolet,
                size: 18,
              ),
            ),
            onPressed: () => context.pop(),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSection(context, 'Notifications', [
            _buildSwitchTile(
              context,
              ref,
              'Push Notifications',
              'Receive push notifications',
              Icons.notifications_active_rounded,
              settings.pushNotifications,
              (value) => ref
                  .read(settingsProvider.notifier)
                  .togglePushNotifications(value),
            ),
            const Divider(height: 1),
            _buildSwitchTile(
              context,
              ref,
              'Email Notifications',
              'Receive email updates',
              Icons.email_rounded,
              settings.emailNotifications,
              (value) => ref
                  .read(settingsProvider.notifier)
                  .toggleEmailNotifications(value),
            ),
          ]),
          const SizedBox(height: 24),

          _buildSection(context, 'Data Management', [
            _buildListTile(
              context,
              'Clear Cache',
              'Clear favorites and reset coupons',
              Icons.cleaning_services_rounded,
              () => _showClearCacheDialog(context, ref),
              isDestructive: true,
            ),
          ]),
          const SizedBox(height: 24),

          _buildSection(context, 'Language', [
            _buildListTile(
              context,
              'Language',
              settings.language,
              Icons.language_rounded,
              () => _showLanguageDialog(context, ref),
            ),
          ]),
          const SizedBox(height: 24),

          _buildSection(context, 'About', [
            _buildListTile(
              context,
              'Version',
              '1.0.1',
              Icons.info_rounded,
              null,
            ),
            const Divider(height: 1),
            _buildListTile(
              context,
              'Terms of Service',
              '',
              Icons.description_rounded,
              () => _showSnackBar(
                context,
                'Opening Terms of Service...',
                AppConstants.primaryViolet,
              ),
            ),
            const Divider(height: 1),
            _buildListTile(
              context,
              'Privacy Policy',
              '',
              Icons.privacy_tip_rounded,
              () => _showSnackBar(
                context,
                'Opening Privacy Policy...',
                AppConstants.primaryViolet,
              ),
            ),
          ]),
          const SizedBox(height: 32),

          Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppConstants.primaryViolet,
                      AppConstants.primaryViolet.withOpacity(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppConstants.primaryViolet.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.support_agent_rounded,
                        size: 48,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Need Help?',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Our support team is here to assist you',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => context.push('/support'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppConstants.primaryViolet,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.chat_bubble_rounded, size: 20),
                          const SizedBox(width: 12),
                          Text(
                            'Contact Support',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
              .animate()
              .fadeIn(duration: 800.ms)
              .scale(
                begin: const Offset(0.9, 0.9),
                end: const Offset(1.0, 1.0),
              ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 12),
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppConstants.primaryViolet,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppConstants.getCardColor(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppConstants.primaryViolet.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Column(children: children),
        ),
      ],
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildSwitchTile(
    BuildContext context,
    WidgetRef ref,
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Function(bool) onChanged,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppConstants.primaryViolet.withOpacity(0.2),
              AppConstants.primaryViolet.withOpacity(0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppConstants.primaryViolet, size: 24),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppConstants.getTextColor(context),
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppConstants.getSecondaryTextColor(context),
          ),
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppConstants.primaryViolet,
      ),
    );
  }

  Widget _buildListTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback? onTap, {
    bool isDestructive = false,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDestructive
                ? [Colors.red.withOpacity(0.2), Colors.red.withOpacity(0.1)]
                : [
                    AppConstants.primaryViolet.withOpacity(0.2),
                    AppConstants.primaryViolet.withOpacity(0.1),
                  ],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: isDestructive ? Colors.red : AppConstants.primaryViolet,
          size: 24,
        ),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: isDestructive
              ? Colors.red
              : AppConstants.getTextColor(context),
        ),
      ),
      subtitle: subtitle.isNotEmpty
          ? Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                subtitle,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: isDestructive
                      ? Colors.red.withOpacity(0.7)
                      : AppConstants.getSecondaryTextColor(context),
                ),
              ),
            )
          : null,
      trailing: onTap != null
          ? Icon(
              Icons.arrow_forward_ios_rounded,
              size: 18,
              color: isDestructive
                  ? Colors.red.withOpacity(0.5)
                  : AppConstants.getSecondaryTextColor(context),
            )
          : null,
      onTap: onTap,
    );
  }

  void _showClearCacheDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppConstants.getCardColor(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_rounded,
                color: Colors.red,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Clear Cache?',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.getTextColor(context),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This action will:',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppConstants.getTextColor(context),
              ),
            ),
            const SizedBox(height: 12),
            _buildWarningItem(context, '• Clear all favorite items'),
            _buildWarningItem(context, '• Reset all coupons to unused'),
            _buildWarningItem(context, '• Clear recent searches'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.orange.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_rounded,
                    color: Colors.orange,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Your cart will not be affected',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.orange.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: AppConstants.getSecondaryTextColor(context),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              // Store the parent context before closing dialog
              final parentContext = context;
              Navigator.pop(dialogContext);

              // Clear favorites
              ref.read(favoritesProvider.notifier).clearAll();

              

              // Reset coupons and clear searches
              await HiveService.clearCacheData();

              // Check if widget is still mounted before showing snackbar
              if (parentContext.mounted) {
                _showSnackBar(
                  parentContext,
                  'Cache cleared successfully! ✨',
                  Colors.green,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              'Clear Cache',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningItem(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: AppConstants.getSecondaryTextColor(context),
          height: 1.5,
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppConstants.getCardColor(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppConstants.primaryViolet.withOpacity(0.2),
                    AppConstants.primaryViolet.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.language_rounded,
                color: AppConstants.primaryViolet,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Select Language',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppConstants.getTextColor(context),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption(
              dialogContext,
              context,
              ref,
              'English',
              '🇬🇧',
            ),
            _buildLanguageOption(
              dialogContext,
              context,
              ref,
              'Spanish',
              '🇪🇸',
            ),
            _buildLanguageOption(dialogContext, context, ref, 'French', '🇫🇷'),
            _buildLanguageOption(dialogContext, context, ref, 'German', '🇩🇪'),
            _buildLanguageOption(dialogContext, context, ref, 'Arabic', '🇸🇦'),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(
    BuildContext dialogContext,
    BuildContext parentContext,
    WidgetRef ref,
    String language,
    String flag,
  ) {
    final settings = ref.watch(settingsProvider);
    final isSelected = settings.language == language;

    return ListTile(
      leading: Text(flag, style: const TextStyle(fontSize: 24)),
      title: Text(
        language,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          color: AppConstants.getTextColor(parentContext),
        ),
      ),
      trailing: isSelected
          ? Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppConstants.primaryViolet,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 18,
              ),
            )
          : null,
      onTap: () {
        ref.read(settingsProvider.notifier).changeLanguage(language);
        Navigator.pop(dialogContext);

        if (parentContext.mounted) {
          _showSnackBar(
            parentContext,
            'Language changed to $language',
            AppConstants.primaryViolet,
          );
        }
      },
    );
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 14),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1500),
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
