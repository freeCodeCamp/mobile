import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/auth/ui/widgets/log_out_dialog.dart';
import 'package:freecodecamp/routing/auth.dart';
import 'package:freecodecamp/routing/settings.dart';
import 'package:freecodecamp/services/app_preferences_service.dart';
import 'package:freecodecamp/services/auth_service.dart';
import 'package:freecodecamp/settings/controllers/local_data_controller.dart';
import 'package:freecodecamp/settings/ui/settings/settings_viewmodel.dart';
import 'package:freecodecamp/settings/ui/widgets/settings_tiles.dart';
import 'package:freecodecamp/utils/custom_tab.dart';
import 'package:freecodecamp/utils/storage_format.dart';
import 'package:freecodecamp/widgets/error_retry.dart';
import 'package:freecodecamp/widgets/fcc_switch.dart';
import 'package:go_router/go_router.dart';

void _showMessage(BuildContext context, String? message) {
  if (message == null || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  Future<void> _confirmLogOut(BuildContext context, WidgetRef ref) async {
    if (ref.read(settingsProvider).busy) return;
    final confirmed = await showLogOutDialog(context);
    if (!confirmed || !context.mounted) return;
    final message = await ref.read(settingsProvider.notifier).signOut();
    if (context.mounted) _showMessage(context, message);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final storage = ref.watch(downloadedStorageBytesProvider);
    final version = ref.watch(appVersionProvider);
    final busy = ref.watch(settingsProvider.select((s) => s.busy));
    final colors = Theme.of(context).colorScheme;
    // Destructive actions sit a tap away, on their own screen.
    final dataAndAccount = SettingsTile(
      title: 'Data and account',
      subtitle: auth.isLoggedIn
          ? 'Reset app data or delete your account'
          : 'Reset app data on this device',
      onTap: () => const SettingsDataRoute().push<void>(context),
    );
    return PopScope(
      canPop: !busy,
      child: Stack(
        children: [
          Scaffold(
            appBar: AppBar(
              title: const Text('Settings'),
              leading: BackButton(
                onPressed: busy
                    ? null
                    : () => context.canPop()
                          ? context.pop()
                          : const AccountRoute().go(context),
              ),
            ),
            body: SafeArea(
              top: false,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    children: [
                      if (auth.value case final user?)
                        SettingsGroup(
                          title: 'Privacy',
                          children: [
                            SettingsTile(
                              title: 'Profile visibility',
                              subtitle:
                                  'Choose who sees your profile and what it shows',
                              trailingLabel: user.profileUI.isLocked
                                  ? 'Private'
                                  : 'Public',
                              onTap: () => const ProfileVisibilityRoute()
                                  .push<void>(context),
                            ),
                          ],
                        ),
                      SettingsGroup(
                        title: 'Storage',
                        children: [
                          SettingsTile(
                            title: 'Downloads',
                            subtitle: storage.when(
                              data: (bytes) =>
                                  '${formatStorageBytes(bytes)} on this device',
                              loading: () => 'Calculating storage…',
                              error: (_, _) =>
                                  'Manage downloads on this device',
                            ),
                            onTap: () async {
                              await const DownloadsRoute().push<void>(context);
                              if (context.mounted) {
                                ref.invalidate(downloadedStorageBytesProvider);
                              }
                            },
                          ),
                        ],
                      ),
                      // Lower down, so the reminder isn't switched off on
                      // reflex.
                      SettingsGroup(
                        title: 'Learning',
                        children: [
                          const _ReminderRow(),
                          const SettingsTile(
                            title: 'Language',
                            trailingLabel: 'English',
                          ),
                        ],
                      ),
                      SettingsGroup(
                        title: 'About',
                        children: [
                          SettingsTile(
                            title: 'Privacy Policy',
                            external: true,
                            onTap: () => openInCustomTab(
                              'https://www.freecodecamp.org/news/privacy-policy/',
                            ),
                          ),
                          SettingsTile(
                            title: 'Terms of Service',
                            external: true,
                            onTap: () => openInCustomTab(
                              'https://www.freecodecamp.org/news/terms-of-service/',
                            ),
                          ),
                        ],
                      ),
                      if (!auth.isLoading && !auth.hasError)
                        SettingsGroup(
                          title: 'Account',
                          children: auth.isLoggedIn
                              ? [
                                  SettingsTile(
                                    title: 'Log out',
                                    onTap: () => _confirmLogOut(context, ref),
                                  ),
                                  dataAndAccount,
                                ]
                              : [
                                  SettingsTile(
                                    title: 'Sign in',
                                    onTap: () =>
                                        const LoginRoute().push<void>(context),
                                  ),
                                  dataAndAccount,
                                ],
                        ),
                      version.when(
                        data: (info) => Text(
                          'Version ${info.version}${info.buildNumber.isEmpty ? '' : ' (${info.buildNumber})'}',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        loading: () => const SizedBox.shrink(),
                        error: (_, _) => ErrorRetry(
                          message: 'Could not load version information.',
                          onRetry: () => ref.invalidate(appVersionProvider),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (busy) ...[
            const ModalBarrier(dismissible: false, color: Colors.black26),
            const Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Updating settings',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReminderRow extends ConsumerWidget {
  const _ReminderRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(
      appPreferencesProvider.select((p) => p.value?.dailyReminder),
    );
    final pending = ref.watch(
      settingsProvider.select((s) => s.pendingReminder),
    );
    final busy = ref.watch(settingsProvider.select((s) => s.busy));
    return _SettingsSwitchRow(
      title: 'Daily learning reminder',
      subtitle: 'A nudge to keep learning every day',
      value: pending ?? saved ?? false,
      onChanged: saved == null || busy
          ? null
          : (enabled) async {
              final message = await ref
                  .read(settingsProvider.notifier)
                  .setDailyReminder(enabled);
              if (context.mounted) _showMessage(context, message);
            },
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onChanged != null;
    return MergeSemantics(
      child: ListTile(
        minTileHeight: 76,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        title: Text(
          title,
          style: theme.textTheme.bodyLarge?.copyWith(
            height: 1.35,
            fontWeight: FontWeight.w700,
            color: enabled
                ? theme.colorScheme.onSurface
                : theme.colorScheme.outline,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: enabled
                ? theme.colorScheme.onSurfaceVariant
                : theme.colorScheme.outline,
          ),
        ),
        trailing: FccSwitch(
          value: value,
          onChanged: onChanged,
          semanticLabel: title,
        ),
        onTap: enabled ? () => onChanged!(!value) : null,
      ),
    );
  }
}
