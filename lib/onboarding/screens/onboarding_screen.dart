import 'package:clock_app/common/widgets/icon_tile.dart';
import 'package:clock_app/navigation/screens/nav_scaffold.dart';
import 'package:clock_app/settings/data/settings_schema.dart';
import 'package:clock_app/settings/screens/settings_group_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:get_storage/get_storage.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  void _finish(BuildContext context) {
    GetStorage().write('onboarded', true);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const NavScaffold()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 72),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(38),
                          child: Image.asset('assets/images/logo.png',
                              width: 128, height: 128),
                        ),
                        const SizedBox(height: 24),
                        Text('YoloChrono',
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontSize: 34)),
                        const SizedBox(height: 8),
                        Text(
                          l10n.onboardingTagline,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        Material(
                          color: colorScheme.surface,
                          borderRadius: BorderRadius.circular(28),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const IconTile(Icons.battery_alert_rounded),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(l10n.onboardingReliability,
                                      style: theme.textTheme.bodyMedium),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.tonal(
                          style: _buttonStyle(theme),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SettingGroupScreen(
                                  settingGroup:
                                      appSettings.getGroup("Reliability")),
                            ),
                          ),
                          child: Text(l10n.onboardingCheck),
                        ),
                        const SizedBox(height: 8),
                        FilledButton(
                          style: _buttonStyle(theme),
                          onPressed: () => _finish(context),
                          child: Text(l10n.onboardingStart),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  ButtonStyle _buttonStyle(ThemeData theme) => FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(60),
        textStyle: theme.textTheme.labelLarge,
      );
}
