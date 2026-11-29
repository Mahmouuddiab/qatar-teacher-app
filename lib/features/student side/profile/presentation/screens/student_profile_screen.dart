import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qatar_teachers/core/router/app_routes.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';
import '../../domain/entities/student_profile_entity.dart';
import '../providers/student_profile_providers.dart';
import '../providers/student_settings_provider.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/profile_action_tile.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_info_tile.dart';
import '../widgets/profile_section.dart';

class StudentProfileScreen extends ConsumerWidget {
  const StudentProfileScreen({super.key});

  // Space for the floating bottom nav bar
  static const double _bottomSpace = 120;

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final current = ref.read(studentSettingsProvider).languageCode;
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            for (final o in const [('en', 'English'), ('ar', 'العربية')])
              ListTile(
                title: Text(o.$2),
                trailing: current == o.$1
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () => Navigator.pop(context, o.$1),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked != null) {
      ref.read(studentSettingsProvider.notifier).setLanguage(picked);
      // TODO: apply the locale in your MaterialApp.
    }
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;

    await ref.read(logoutProvider.notifier).logout();
    if (!context.mounted) return;

    // Remove every previous route so Back can't return to the app.
    Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
      AppRoutes.login, // adjust to your login route name
      (_) => false,
    );

    // The old screens are gone, so nothing refetches. The next login reads
    // fresh data instead of the previous account's profile.
    ref.invalidate(studentProfileProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(studentProfileProvider);
    final settings = ref.watch(studentSettingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: profile.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 48,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 12),
              const Text(
                "Couldn't load your profile",
                style: TextStyle(color: AppColors.textSecondary),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                onPressed: () => ref.invalidate(studentProfileProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (StudentProfileEntity p) => RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(studentProfileProvider);
            try {
              await ref.read(studentProfileProvider.future);
            } catch (_) {}
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, _bottomSpace),
            children: [
              ProfileHeader(name: p.fullName, role: p.role),
              const SizedBox(height: 28),
              ProfileSection(
                title: 'Profile information',
                children: [
                  ProfileInfoTile(
                    icon: Icons.person_outline_rounded,
                    label: 'Full name',
                    value: p.fullName,
                  ),
                  ProfileInfoTile(
                    icon: Icons.mail_outline_rounded,
                    label: 'Email',
                    value: p.email,
                  ),
                  ProfileInfoTile(
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: p.phoneNumber,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ProfileSection(
                title: 'Account',
                children: [
                  ProfileActionTile(
                    icon: Icons.edit_outlined,
                    title: 'Edit profile',
                    onTap: () => showEditProfileSheet(context, p),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ProfileSection(
                title: 'Settings',
                children: [
                  ProfileActionTile(
                    icon: Icons.language_rounded,
                    title: 'Language',
                    subtitle: settings.languageCode == 'ar'
                        ? 'العربية'
                        : 'English',
                    onTap: () => _pickLanguage(context, ref),
                  ),
                  ProfileActionTile(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifications',
                    trailing: Switch(
                      value: settings.notifications,
                      activeColor: AppColors.primary,
                      onChanged: ref
                          .read(studentSettingsProvider.notifier)
                          .setNotifications,
                    ),
                    onTap: () => ref
                        .read(studentSettingsProvider.notifier)
                        .setNotifications(!settings.notifications),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ProfileSection(
                title: 'Session',
                children: [
                  ProfileActionTile(
                    icon: Icons.logout_rounded,
                    title: 'Log out',
                    destructive: true,
                    onTap: () => _logout(context, ref),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
