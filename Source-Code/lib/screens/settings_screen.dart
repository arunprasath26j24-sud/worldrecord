import 'package:material_ui/material_ui.dart';

import '../services/settings_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';

/// Settings screen with light/dark mode, notification preferences, and sound controls.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settingsService,
    this.userName,
    this.userEmail,
    this.onLogout,
  });

  final SettingsService settingsService;
  final String? userName;
  final String? userEmail;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: settingsService,
        builder: (context, _) {
          final mode = settingsService.themeMode;
          final notificationsOn = settingsService.notificationsEnabled;
          final soundOn = settingsService.soundEnabled;
          final volume = settingsService.soundVolume;

          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              // Appearance (Light / Dark / System)
              Text('Appearance', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              LexivoCard(
                padding: AppSpacing.cardPaddingCompact,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          mode == ThemeMode.dark
                              ? Icons.dark_mode_outlined
                              : Icons.light_mode_outlined,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Theme mode', style: theme.textTheme.titleMedium),
                              Text(
                                'Switch between Light, Dark, or System appearance.',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            label: Text('Light'),
                            icon: Icon(Icons.light_mode_outlined, size: 18),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            label: Text('Dark'),
                            icon: Icon(Icons.dark_mode_outlined, size: 18),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            label: Text('System'),
                            icon: Icon(Icons.settings_brightness_outlined, size: 18),
                          ),
                        ],
                        selected: {mode},
                        onSelectionChanged: (selection) {
                          if (selection.isNotEmpty) {
                            settingsService.setThemeMode(selection.first);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Notification Preferences
              Text('Notifications', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              LexivoCard(
                padding: EdgeInsets.zero,
                child: SwitchListTile(
                  key: const ValueKey('settings-notifications-switch'),
                  secondary: const Icon(
                    Icons.notifications_outlined,
                    color: AppColors.secondary,
                  ),
                  title: const Text('Daily reminders'),
                  subtitle: Text(
                    notificationsOn
                        ? 'Get nudges to keep your streak alive.'
                        : 'Learning notifications are turned off.',
                  ),
                  value: notificationsOn,
                  onChanged: settingsService.setNotificationsEnabled,
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // Sound Controls
              Text('Sound', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              LexivoCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      key: const ValueKey('settings-sound-switch'),
                      secondary: Icon(
                        soundOn
                            ? Icons.volume_up_outlined
                            : Icons.volume_off_outlined,
                        color: AppColors.tertiary,
                      ),
                      title: const Text('Pronunciation & effects'),
                      subtitle: Text(
                        soundOn
                            ? 'Audio playback and feedback sounds enabled.'
                            : 'App audio is muted.',
                      ),
                      value: soundOn,
                      onChanged: settingsService.setSoundEnabled,
                    ),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.xs,
                        AppSpacing.md,
                        AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Volume',
                            style: theme.textTheme.labelLarge,
                          ),
                          Expanded(
                            child: Slider(
                              key: const ValueKey('settings-volume-slider'),
                              value: volume,
                              onChanged: soundOn
                                  ? settingsService.setSoundVolume
                                  : null,
                            ),
                          ),
                          SizedBox(
                            width: 42,
                            child: Text(
                              '${(volume * 100).round()}%',
                              style: theme.textTheme.labelMedium,
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // About & Session
              if (userEmail != null) ...[
                LexivoCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(Icons.account_circle_outlined),
                    title: Text(
                      userName?.isNotEmpty == true ? userName! : 'Signed in',
                    ),
                    subtitle: Text(userEmail!),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              const LexivoCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Lexivo'),
                  subtitle: Text('Version 1.0.0'),
                ),
              ),
              if (onLogout != null) ...[
                const SizedBox(height: AppSpacing.lg),
                LexivoButton(
                  label: 'Sign out',
                  icon: Icons.logout_rounded,
                  variant: LexivoButtonVariant.secondary,
                  expand: true,
                  onPressed: onLogout,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
