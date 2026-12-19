import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freecodecamp/routing/settings.dart';
import 'package:freecodecamp/services/auth_service.dart';
import 'package:freecodecamp/settings/ui/data_and_account/data_and_account_viewmodel.dart';
import 'package:freecodecamp/settings/ui/widgets/settings_tiles.dart';
import 'package:freecodecamp/widgets/dialog/confirm_dialog.dart';

class DataAndAccountView extends ConsumerWidget {
  const DataAndAccountView({super.key});

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Reset app data?',
      description:
          'Remove downloaded episodes, saved articles, listening history, settings and reminders from this device, and sign out. Your freeCodeCamp account and online learning progress will be kept.',
      confirmLabel: 'Reset app data',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final message = await ref
        .read(dataAndAccountProvider.notifier)
        .resetLocalData();
    if (message == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(dataAndAccountProvider);
    final loggedIn = ref.watch(authProvider).isLoggedIn;
    return PopScope(
      canPop: !busy,
      child: Stack(
        children: [
          Scaffold(
            appBar: AppBar(
              title: const Text('Data and account'),
              leading: BackButton(
                onPressed: busy ? null : () => Navigator.of(context).maybePop(),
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
                      SettingsGroup(
                        children: [
                          SettingsTile(
                            title: 'Reset app data',
                            subtitle: 'Clears all local data and progress',
                            destructive: true,
                            onTap: busy
                                ? null
                                : () => _confirmReset(context, ref),
                          ),
                          if (loggedIn)
                            SettingsTile(
                              title: 'Delete account',
                              subtitle:
                                  'Permanently deletes your account and progress',
                              destructive: true,
                              onTap: busy
                                  ? null
                                  : () => const SettingsDeleteAccountRoute()
                                        .push<void>(context),
                            ),
                        ],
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
              child: CircularProgressIndicator(semanticsLabel: 'Resetting'),
            ),
          ],
        ],
      ),
    );
  }
}
