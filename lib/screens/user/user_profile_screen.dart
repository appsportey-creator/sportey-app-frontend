import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import '../auth/login_screen.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final user = authService.currentUser;

    if (user == null) {
      return const Center(child: Text('Please log in'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Header
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  child: Icon(
                    Icons.person,
                    size: 50,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 8),
                Chip(
                  label: Text(
                    user.userType == UserType.player ? 'Player' : 'Organizer',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: user.userType == UserType.player
                      ? Colors.green
                      : Colors.blue,
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Player-specific info
          if (user.userType == UserType.player) ...[
            _buildInfoCard(
              context,
              title: 'Player Details',
              children: [
                _buildInfoRow(Icons.star, 'Skill Level', user.skillLevel ?? 'Not set'),
                const SizedBox(height: 12),
                const Text(
                  'Preferred Sports',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: user.preferredSports
                      .map((sport) => Chip(
                            label: Text(sport, style: const TextStyle(fontSize: 12)),
                            padding: EdgeInsets.zero,
                          ))
                      .toList(),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],

          // Organizer-specific info
          if (user.userType == UserType.organizer) ...[
            _buildInfoCard(
              context,
              title: 'Organization Details',
              children: [
                _buildInfoRow(Icons.business, 'Organization', user.organizationName ?? 'Not set'),
              ],
            ),
            const SizedBox(height: 16),
          ],

          // Contact Info
          _buildInfoCard(
            context,
            title: 'Contact Information',
            children: [
              _buildInfoRow(Icons.phone, 'Phone', user.phone),
              const SizedBox(height: 12),
              _buildInfoRow(Icons.email, 'Email', user.email),
            ],
          ),

          const SizedBox(height: 16),

          // Account Info
          _buildInfoCard(
            context,
            title: 'Account Information',
            children: [
              _buildInfoRow(Icons.calendar_today, 'Member Since',
                  '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}'),
              const SizedBox(height: 12),
              _buildInfoRow(Icons.login, 'Status', user.isActive ? 'Active' : 'Inactive'),
            ],
          ),

          const SizedBox(height: 32),

          // Actions
          _buildActionButton(
            context,
            icon: Icons.edit,
            label: 'Edit Profile',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Edit profile feature coming soon')),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildActionButton(
            context,
            icon: Icons.settings,
            label: 'Settings',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings feature coming soon')),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildActionButton(
            context,
            icon: Icons.help,
            label: 'Help & Support',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Help & Support feature coming soon')),
              );
            },
            isOutlined: true,
          ),
          const SizedBox(height: 12),
          _buildActionButton(
            context,
            icon: Icons.logout,
            label: 'Logout',
            onTap: () async {
              await authService.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            isOutlined: true,
            isDanger: true,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, {required String title, required List<Widget> children}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isOutlined = false,
    bool isDanger = false,
  }) {
    if (isOutlined) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, color: isDanger ? Colors.red : null),
          label: Text(label, style: TextStyle(color: isDanger ? Colors.red : null)),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            side: isDanger ? const BorderSide(color: Colors.red) : null,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}