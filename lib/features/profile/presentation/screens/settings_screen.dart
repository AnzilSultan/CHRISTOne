import 'package:flutter/material.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/buttons/secondary_button.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  ThemeMode _themeMode = ThemeMode.system;
  
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _budgetAlerts = true;
  bool _mealReminders = true;

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Account?'),
        content: Text('Are you sure you want to delete your account? This action cannot be undone and all your data will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel'),
          ),
          PrimaryButton(
            text: 'Delete',
            onPressed: () {
              Navigator.pop(ctx);
              // Handle deletion
            },
            
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(AppSpacing.md),
        children: [
          // Appearance
          SectionHeader(title: 'Appearance'),
          SizedBox(height: AppSpacing.sm),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: context.colorScheme.outlineVariant.withValues(alpha: 0.5)),
            ),
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Theme Mode', style: context.textTheme.titleMedium),
                  SizedBox(height: AppSpacing.md),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto)),
                      ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode)),
                      ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode)),
                    ],
                    selected: {_themeMode},
                    onSelectionChanged: (Set<ThemeMode> newSelection) {
                      setState(() {
                        _themeMode = newSelection.first;
                      });
                      // In a real app, update theme provider here
                    },
                  ),
                ],
              ),
            ),
          ),
          
          SizedBox(height: AppSpacing.lg),

          // Notifications
          SectionHeader(title: 'Notifications'),
          SizedBox(height: AppSpacing.sm),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: context.colorScheme.outlineVariant.withValues(alpha: 0.5)),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: Text('Push Notifications'),
                  value: _pushNotifications,
                  onChanged: (val) => setState(() => _pushNotifications = val),
                  activeThumbColor: context.colorScheme.primary,
                ),
                SwitchListTile(
                  title: Text('Email Notifications'),
                  value: _emailNotifications,
                  onChanged: (val) => setState(() => _emailNotifications = val),
                  activeThumbColor: context.colorScheme.primary,
                ),
                SwitchListTile(
                  title: Text('Budget Alerts'),
                  subtitle: Text('When nearing monthly limit'),
                  value: _budgetAlerts,
                  onChanged: (val) => setState(() => _budgetAlerts = val),
                  activeThumbColor: context.colorScheme.primary,
                ),
                SwitchListTile(
                  title: Text('Meal Reminders'),
                  value: _mealReminders,
                  onChanged: (val) => setState(() => _mealReminders = val),
                  activeThumbColor: context.colorScheme.primary,
                ),
              ],
            ),
          ),

          SizedBox(height: AppSpacing.lg),

          // Privacy & Data
          SectionHeader(title: 'Privacy & Data'),
          SizedBox(height: AppSpacing.sm),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: context.colorScheme.outlineVariant.withValues(alpha: 0.5)),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.privacy_tip_outlined),
                  title: Text('Privacy Policy'),
                  trailing: Icon(Icons.open_in_new, size: 16),
                  onTap: () {},
                ),
                ListTile(
                  leading: Icon(Icons.description_outlined),
                  title: Text('Terms of Service'),
                  trailing: Icon(Icons.open_in_new, size: 16),
                  onTap: () {},
                ),
                ListTile(
                  leading: Icon(Icons.download_outlined),
                  title: Text('Export Data'),
                  onTap: () {},
                ),
                ListTile(
                  leading: Icon(Icons.delete_sweep_outlined),
                  title: Text('Clear Cache'),
                  onTap: () {},
                ),
              ],
            ),
          ),

          SizedBox(height: AppSpacing.xl),

          // Danger Zone
          SecondaryButton(
            text: 'Delete Account',
            onPressed: _showDeleteConfirmation,
            icon: Icons.warning_amber_rounded,
            
            isFullWidth: true,
          ),

          SizedBox(height: AppSpacing.xl),

          // Version Info
          Center(
            child: Text(
              'CHRISTOne v1.0.0 (Build 42)',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ),
          SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
