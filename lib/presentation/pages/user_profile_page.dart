import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_providers.dart';

/// User profile page for viewing and editing user information
class UserProfilePage extends ConsumerStatefulWidget {
  const UserProfilePage({super.key});

  @override
  ConsumerState<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends ConsumerState<UserProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  bool _isEditing = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        actions: [
          if (!_isEditing)
            IconButton(
              onPressed: () => _toggleEditing(),
              icon: const Icon(Icons.edit),
              tooltip: 'Edit Profile',
            ),
        ],
      ),
      body: user.when(
        data: (userData) => _buildProfileContent(context, userData),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Error loading profile',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(currentUserProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, user) {
    if (user == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_off,
              size: 64,
              color: Theme.of(context).dividerColor,
            ),
            const SizedBox(height: 16),
            Text(
              'No user logged in',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      );
    }

    // Initialize controller with current data
    if (_displayNameController.text.isEmpty && user.displayName != null) {
      _displayNameController.text = user.displayName!;
    }

    return Form(
      key: _formKey,
      child: ListView(
        children: [
          // Profile Header
          _buildProfileHeader(context, user),
          
          const SizedBox(height: 24),
          
          // Account Information Section
          _buildSection(
            context,
            title: 'Account Information',
            children: [
              _buildInfoTile(
                context,
                icon: Icons.email,
                label: 'Email',
                value: user.email,
                isEditable: false,
              ),
              _buildDisplayNameTile(context, user),
              _buildInfoTile(
                context,
                icon: Icons.calendar_today,
                label: 'Member Since',
                value: _formatDate(user.createdAt),
                isEditable: false,
              ),
              if (user.lastLoginAt != null)
                _buildInfoTile(
                  context,
                  icon: Icons.access_time,
                  label: 'Last Login',
                  value: _formatDateTime(user.lastLoginAt!),
                  isEditable: false,
                ),
            ],
          ),

          // Subscription Status Section
          _buildSection(
            context,
            title: 'Subscription',
            children: [
              _buildSubscriptionTile(context, user),
            ],
          ),

          // Usage Statistics Section
          _buildSection(
            context,
            title: 'Usage Statistics',
            children: [
              _buildUsageTile(
                context,
                icon: Icons.download,
                label: 'Downloads Today',
                value: '${user.usage.downloadsCount}',
                maxValue: user.isPremium ? 'Unlimited' : '10',
              ),
              _buildUsageTile(
                context,
                icon: Icons.edit,
                label: 'Edits Today',
                value: '${user.usage.editsCount}',
                maxValue: user.isPremium ? 'Unlimited' : '5',
              ),
              if (user.usage.isTrialActive)
                _buildInfoTile(
                  context,
                  icon: Icons.timer,
                  label: 'Trial Expires',
                  value: _formatDate(user.usage.lastResetDate.add(const Duration(days: 7))),
                  isEditable: false,
                ),
            ],
          ),

          // Preferences Section
          _buildSection(
            context,
            title: 'Preferences',
            children: [
              _buildInfoTile(
                context,
                icon: Icons.language,
                label: 'Language',
                value: user.preferences.language,
                isEditable: false,
              ),
              _buildInfoTile(
                context,
                icon: Icons.palette,
                label: 'Theme',
                value: user.preferences.theme,
                isEditable: false,
              ),
              _buildInfoTile(
                context,
                icon: Icons.hd,
                label: 'Default Quality',
                value: user.preferences.defaultQuality,
                isEditable: false,
              ),
            ],
          ),

          // Action Buttons
          if (_isEditing) ...[
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : _cancelEditing,
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveProfile,
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Save'),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, user) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Avatar
          Stack(
            children: [
              CircleAvatar(
                radius: 60,
                backgroundImage: user.avatarUrl != null 
                    ? NetworkImage(user.avatarUrl!) 
                    : null,
                child: user.avatarUrl == null 
                    ? Text(
                        user.displayName?.substring(0, 1).toUpperCase() ?? 'U',
                        style: const TextStyle(fontSize: 48),
                      )
                    : null,
              ),
              if (_isEditing)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: _changeAvatar,
                      icon: const Icon(Icons.camera_alt, color: Colors.white),
                      iconSize: 20,
                    ),
                  ),
                ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Name and status
          Text(
            user.displayName ?? 'User',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Premium badge
          if (user.isPremium)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.amber.shade400, Colors.orange.shade400],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, color: Colors.white, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'PREMIUM MEMBER',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'FREE USER',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, {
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

  Widget _buildInfoTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required bool isEditable,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
      trailing: isEditable && _isEditing 
          ? const Icon(Icons.edit) 
          : null,
    );
  }

  Widget _buildDisplayNameTile(BuildContext context, user) {
    return ListTile(
      leading: const Icon(Icons.person),
      title: const Text('Display Name'),
      subtitle: _isEditing
          ? TextFormField(
              controller: _displayNameController,
              decoration: const InputDecoration(
                hintText: 'Enter your display name',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Display name is required';
                }
                return null;
              },
            )
          : Text(user.displayName ?? 'Not set'),
    );
  }

  Widget _buildSubscriptionTile(BuildContext context, user) {
    return ListTile(
      leading: Icon(
        user.isPremium ? Icons.star : Icons.star_border,
        color: user.isPremium ? Colors.amber : null,
      ),
      title: Text(user.isPremium ? 'Premium Subscription' : 'Free Plan'),
      subtitle: Text(
        user.isPremium 
            ? 'Unlimited downloads and edits'
            : 'Limited to 10 downloads and 5 edits per day',
      ),
      trailing: user.isPremium 
          ? null 
          : TextButton(
              onPressed: () => _upgradeToPremium(context),
              child: const Text('Upgrade'),
            ),
    );
  }

  Widget _buildUsageTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required String maxValue,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text('$value / $maxValue'),
      trailing: maxValue != 'Unlimited'
          ? CircularProgressIndicator(
              value: int.parse(value) / int.parse(maxValue),
              strokeWidth: 2,
            )
          : const Icon(Icons.all_inclusive),
    );
  }

  // Action methods
  void _toggleEditing() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  void _cancelEditing() {
    setState(() {
      _isEditing = false;
      _isLoading = false;
    });
    
    // Reset form
    final user = ref.read(currentUserProvider).value;
    if (user?.displayName != null) {
      _displayNameController.text = user!.displayName!;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Implement profile update
      await Future.delayed(const Duration(seconds: 1)); // Simulate API call
      
      setState(() {
        _isEditing = false;
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _changeAvatar() {
    // TODO: Implement avatar change
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Avatar change coming soon')),
    );
  }

  void _upgradeToPremium(BuildContext context) {
    // TODO: Implement premium upgrade
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Premium upgrade coming soon')),
    );
  }

  // Helper methods
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateTime(DateTime date) {
    return '${_formatDate(date)} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
