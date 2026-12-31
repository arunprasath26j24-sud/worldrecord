import 'package:material_ui/material_ui.dart';

import '../models/auth_session.dart';
import '../services/achievement_service.dart';
import '../services/bookmark_service.dart';
import '../services/history_service.dart';
import '../services/progress_service.dart';
import '../services/streak_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';
import 'achievements_screen.dart';
import 'learning_history_screen.dart';
import 'progress_dashboard_screen.dart';
import 'streak_screen.dart';

/// Profile screen displaying user account, learning summary, and session controls.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.session,
    this.progressService,
    this.historyService,
    this.bookmarkService,
    this.streakService,
    this.achievementService,
    this.onLogout,
  });

  final AuthSession? session;
  final ProgressService? progressService;
  final HistoryService? historyService;
  final BookmarkService? bookmarkService;
  final StreakService? streakService;
  final AchievementService? achievementService;
  final Future<void> Function()? onLogout;

  String _formatDate(DateTime dt) {
    final year = dt.year.toString().padLeft(4, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'L';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out'),
        content: const Text(
          'Your vocabulary stays saved on this device. Do you want to sign out?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirm-logout-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirmed == true && onLogout != null) {
      await onLogout!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeSession = session;
    final displayName = activeSession?.name ?? 'Lexivo Learner';
    final displayEmail = activeSession?.email ?? 'Offline guest session';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          LexivoCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                  child: Text(
                    _initials(displayName),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayName, style: theme.textTheme.titleLarge),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(displayEmail, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          LexivoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (achievementService != null) ...[
                  ListTile(
                    leading: const Icon(Icons.emoji_events_outlined),
                    title: const Text('Achievements & Rewards'),
                    subtitle: Text(
                      'Level ${achievementService!.level} • ${achievementService!.totalXp} XP • ${achievementService!.unlockedCount}/${achievementService!.totalCount} badges',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      final metrics = AchievementMetrics(
                        learnedWords: progressService?.learnedWordsCount ?? 0,
                        bookmarkedWords: bookmarkService?.count ?? 0,
                        completedQuizzes:
                            progressService?.completedQuizzes ?? 0,
                        quizAccuracyPercent:
                            progressService?.accuracyPercent ?? 0,
                        longestStreak: streakService?.longestStreak ?? 0,
                        completedActivities:
                            historyService?.completedActivities.length ?? 0,
                      );
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AchievementsScreen(
                            achievementService: achievementService!,
                            metrics: metrics,
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(),
                ],
                if (streakService != null) ...[
                  ListTile(
                    leading: const Icon(Icons.local_fire_department_outlined),
                    title: const Text('Learning Streak'),
                    subtitle: Text(
                      '${streakService!.currentStreak} day streak • ${streakService!.unlockedAchievements.length} badges',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => StreakScreen(
                            streakService: streakService!,
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(),
                ],
                if (progressService != null) ...[
                  ListTile(
                    leading: const Icon(Icons.insights_rounded),
                    title: const Text('Learning Progress'),
                    subtitle: Text(
                      '${progressService!.learnedWordsCount} words learned • ${progressService!.completedQuizzes} quizzes',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ProgressDashboardScreen(
                            progressService: progressService!,
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(),
                ],
                if (historyService != null) ...[
                  ListTile(
                    leading: const Icon(Icons.history_rounded),
                    title: const Text('Learning History'),
                    subtitle: Text(
                      '${historyService!.items.length} recorded items',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LearningHistoryScreen(
                            historyService: historyService!,
                            bookmarkService: bookmarkService,
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(),
                ],
                if (activeSession != null) ...[
                  ListTile(
                    leading: const Icon(Icons.schedule_outlined),
                    title: const Text('Active session'),
                    subtitle: Text(
                      'Signed in on ${_formatDate(activeSession.signedInAt)}',
                    ),
                  ),
                  const Divider(),
                ],
                const ListTile(
                  leading: Icon(Icons.shield_outlined),
                  title: Text('Storage mode'),
                  subtitle: Text('Offline-first on device'),
                ),
                const Divider(),
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Lexivo'),
                  subtitle: Text('Version 1.0.0'),
                ),
              ],
            ),
          ),
          if (onLogout != null) ...[
            const SizedBox(height: AppSpacing.lg),
            LexivoButton(
              key: const ValueKey('profile-logout-button'),
              label: 'Sign out',
              icon: Icons.logout_rounded,
              variant: LexivoButtonVariant.secondary,
              expand: true,
              onPressed: () => _confirmLogout(context),
            ),
          ],
        ],
      ),
    );
  }
}
