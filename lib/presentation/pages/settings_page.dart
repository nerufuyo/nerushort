import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_providers.dart';

/// Settings page for app configuration and user preferences
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: user.when(
        data: (userData) => _buildSettingsContent(context, userData),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            Center(child: Text('Error loading settings: $error')),
      ),
    );
  }

  Widget _buildSettingsContent(BuildContext context, user) {
    return ListView(
      children: [
        // User Account Section
        _buildSection(
          context,
          title: 'Account',
          children: [
            _buildUserTile(context, user),
            _buildSettingTile(
              context,
              icon: Icons.security,
              title: 'Privacy & Security',
              subtitle: 'Manage your privacy settings',
              onTap: () => _showPrivacySettings(context),
            ),
            _buildSettingTile(
              context,
              icon: Icons.logout,
              title: 'Sign Out',
              subtitle: 'Sign out of your account',
              onTap: () => _showSignOutDialog(context),
              textColor: Colors.red,
            ),
          ],
        ),

        // Download Settings Section
        _buildSection(
          context,
          title: 'Download Settings',
          children: [
            _buildSettingTile(
              context,
              icon: Icons.hd,
              title: 'Default Quality',
              subtitle: '720p HD',
              onTap: () => _showQualitySelector(context),
            ),
            _buildSettingTile(
              context,
              icon: Icons.folder,
              title: 'Download Location',
              subtitle: '/Downloads/NeruShort',
              onTap: () => _showDownloadLocationPicker(context),
            ),
            _buildSwitchTile(
              context,
              icon: Icons.cleaning_services,
              title: 'Auto-cleanup',
              subtitle: 'Automatically delete old downloads',
              value: true,
              onChanged: (value) {
                // TODO: Update auto-cleanup setting
              },
            ),
            _buildSwitchTile(
              context,
              icon: Icons.wifi,
              title: 'WiFi only downloads',
              subtitle: 'Download only when connected to WiFi',
              value: false,
              onChanged: (value) {
                // TODO: Update WiFi only setting
              },
            ),
          ],
        ),

        // Video Processing Section
        _buildSection(
          context,
          title: 'Video Processing',
          children: [
            _buildSwitchTile(
              context,
              icon: Icons.water_drop_outlined,
              title: 'Remove watermarks',
              subtitle: 'Automatically remove watermarks (Premium)',
              value: false,
              onChanged: user?.isPremium == true
                  ? (value) {
                      // TODO: Update watermark removal setting
                    }
                  : null,
            ),
            _buildSettingTile(
              context,
              icon: Icons.video_settings,
              title: 'Video Format',
              subtitle: 'MP4 (Recommended)',
              onTap: () => _showFormatSelector(context),
            ),
            _buildSwitchTile(
              context,
              icon: Icons.compress,
              title: 'Compress videos',
              subtitle: 'Reduce file size while maintaining quality',
              value: false,
              onChanged: (value) {
                // TODO: Update compression setting
              },
            ),
          ],
        ),

        // App Settings Section
        _buildSection(
          context,
          title: 'App Settings',
          children: [
            _buildSettingTile(
              context,
              icon: Icons.dark_mode,
              title: 'Theme',
              subtitle: 'System default',
              onTap: () => _showThemeSelector(context),
            ),
            _buildSettingTile(
              context,
              icon: Icons.language,
              title: 'Language',
              subtitle: 'English',
              onTap: () => _showLanguageSelector(context),
            ),
            _buildSwitchTile(
              context,
              icon: Icons.notifications,
              title: 'Notifications',
              subtitle: 'Get notified when downloads complete',
              value: true,
              onChanged: (value) {
                // TODO: Update notification setting
              },
            ),
          ],
        ),

        // Premium Section
        if (user?.isPremium != true)
          _buildSection(
            context,
            title: 'Premium',
            children: [_buildPremiumTile(context)],
          ),

        // About Section
        _buildSection(
          context,
          title: 'About',
          children: [
            _buildSettingTile(
              context,
              icon: Icons.info,
              title: 'App Version',
              subtitle: '1.0.0',
              onTap: () => _showAboutDialog(context),
            ),
            _buildSettingTile(
              context,
              icon: Icons.help,
              title: 'Help & Support',
              subtitle: 'Get help with using the app',
              onTap: () => _showHelpPage(context),
            ),
            _buildSettingTile(
              context,
              icon: Icons.gavel,
              title: 'Terms & Privacy',
              subtitle: 'Legal information',
              onTap: () => _showLegalPage(context),
            ),
          ],
        ),

        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
            ),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildUserTile(BuildContext context, user) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: user?.avatarUrl != null
            ? NetworkImage(user!.avatarUrl!)
            : null,
        child: user?.avatarUrl == null
            ? Text(user?.displayName?.substring(0, 1).toUpperCase() ?? 'U')
            : null,
      ),
      title: Text(user?.displayName ?? 'User'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(user?.email ?? ''),
          if (user?.isPremium == true)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber),
              ),
              child: const Text(
                'PREMIUM',
                style: TextStyle(
                  color: Colors.amber,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      trailing: const Icon(Icons.edit),
      onTap: () => _showEditProfile(context),
    );
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor),
      title: Text(title, style: TextStyle(color: textColor)),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    ValueChanged<bool>? onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _buildPremiumTile(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.shade400, Colors.orange.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.star, color: Colors.white, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Upgrade to Premium',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Unlimited downloads, no ads, HD quality',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _showPremiumUpgrade(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.orange,
            ),
            child: const Text('Upgrade'),
          ),
        ],
      ),
    );
  }

  // Dialog and page navigation methods
  void _showPrivacySettings(BuildContext context) {
    // TODO: Implement privacy settings
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Privacy settings coming soon')),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final authUseCase = ref.read(authUseCaseProvider);
              await authUseCase.logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showQualitySelector(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Default Quality'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile(
              title: const Text('720p HD'),
              value: '720p',
              groupValue: '720p',
              onChanged: (value) => Navigator.pop(context),
            ),
            RadioListTile(
              title: const Text('1080p Full HD'),
              value: '1080p',
              groupValue: '720p',
              onChanged: (value) => Navigator.pop(context),
            ),
            RadioListTile(
              title: const Text('Auto (Best Available)'),
              value: 'auto',
              groupValue: '720p',
              onChanged: (value) => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showDownloadLocationPicker(BuildContext context) {
    // TODO: Implement download location picker
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Download location picker coming soon')),
    );
  }

  void _showFormatSelector(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Video Format'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile(
              title: const Text('MP4 (Recommended)'),
              subtitle: const Text('Best compatibility'),
              value: 'mp4',
              groupValue: 'mp4',
              onChanged: (value) => Navigator.pop(context),
            ),
            RadioListTile(
              title: const Text('WebM'),
              subtitle: const Text('Smaller file size'),
              value: 'webm',
              groupValue: 'mp4',
              onChanged: (value) => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeSelector(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile(
              title: const Text('System Default'),
              value: 'system',
              groupValue: 'system',
              onChanged: (value) => Navigator.pop(context),
            ),
            RadioListTile(
              title: const Text('Light'),
              value: 'light',
              groupValue: 'system',
              onChanged: (value) => Navigator.pop(context),
            ),
            RadioListTile(
              title: const Text('Dark'),
              value: 'dark',
              groupValue: 'system',
              onChanged: (value) => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageSelector(BuildContext context) {
    // TODO: Implement language selector
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Language selector coming soon')),
    );
  }

  void _showEditProfile(BuildContext context) {
    // TODO: Implement edit profile
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Edit profile coming soon')));
  }

  void _showPremiumUpgrade(BuildContext context) {
    // TODO: Implement premium upgrade
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Premium upgrade coming soon')),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'NeruShort',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2025 NeruShort Team',
      children: [
        const Text(
          'Download and edit videos from your favorite social platforms.',
        ),
      ],
    );
  }

  void _showHelpPage(BuildContext context) {
    // TODO: Implement help page
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Help page coming soon')));
  }

  void _showLegalPage(BuildContext context) {
    // TODO: Implement legal page
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Legal page coming soon')));
  }
}
