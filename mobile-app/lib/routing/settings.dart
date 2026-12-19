import 'package:flutter/material.dart';
import 'package:freecodecamp/settings/ui/data_and_account/data_and_account_view.dart';
import 'package:freecodecamp/settings/ui/downloads/downloads_view.dart';
import 'package:freecodecamp/settings/ui/settings/delete_account/delete_account_view.dart';
import 'package:freecodecamp/settings/ui/settings/settings_view.dart';
import 'package:go_router/go_router.dart';

part 'settings.g.dart';

const settingsPath = '/settings';
const settingsDataPath = '/settings/data';
const settingsDeleteAccountPath = '/settings/delete-account';
const settingsDownloadsPath = '/settings/downloads';

@TypedGoRoute<SettingsRoute>(path: settingsPath)
class SettingsRoute extends GoRouteData with $SettingsRoute {
  const SettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SettingsView();
}

@TypedGoRoute<SettingsDataRoute>(path: settingsDataPath)
class SettingsDataRoute extends GoRouteData with $SettingsDataRoute {
  const SettingsDataRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const DataAndAccountView();
}

@TypedGoRoute<SettingsDeleteAccountRoute>(path: settingsDeleteAccountPath)
class SettingsDeleteAccountRoute extends GoRouteData
    with $SettingsDeleteAccountRoute {
  const SettingsDeleteAccountRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const DeleteAccountView();
}

@TypedGoRoute<DownloadsRoute>(path: settingsDownloadsPath)
class DownloadsRoute extends GoRouteData with $DownloadsRoute {
  const DownloadsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const DownloadsView();
}
