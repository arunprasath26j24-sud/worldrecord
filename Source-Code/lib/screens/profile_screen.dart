import 'package:material_ui/material_ui.dart';

import '../models/auth_session.dart';
import '../services/achievement_service.dart';
import '../services/bookmark_service.dart';
import '../services/history_service.dart';
import '../services/progress_service.dart';
import '../services/settings_service.dart';
import '../services/streak_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';
import 'achievements_screen.dart';
import 'learning_history_screen.dart';
import 'progress_dashboard_screen.dart';
import 'settings_screen.dart';
import 'streak_screen.dart';

/// User profile screen showing personal details, learning statistics, and account info.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.session,
    this.progressService,
    this.historyService,
    this.bookmarkService,
    this.streakService,
    this.achievementService,
    this.settingsService,
    this.onLogout,
  });

  final AuthSession? session;
  final ProgressService? progressService;
  final HistoryService? historyService;
  final BookmarkService? bookmarkService;
  final StreakService? streakService;
  final AchievementService? achievementService;
  final SettingsService? settingsService;
  final Future<void> Function()? onLogout;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _editedName;
  String? _bio = 'Building stronger vocabulary one word at a time.';

  String _formatDate(DateTime dt) {
    final year = dt.year.toString().padLeft(4, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'L';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _editProfile(String currentName) async {
    final nameController = TextEditingController(text: currentName);
    final bioController = TextEditingController(text: _bio ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Personal Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('profile-edit-name-field'),
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Full name'),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              key: const ValueKey('profile-edit-bio-field'),
              controller: bioController,
              decoration: const InputDecoration(labelText: 'Learning goal / bio'),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('profile-save-details-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true && mounted) {
      final newName = nameController.text.trim();
      setState(() {
        if (newName.isNotEmpty) _editedName = newName;
        _bio = bioController.text.trim();
      });
    }

    nameController.dispose();
    bioController.dispose();
  }

  Future<void> _confirmLogout() async {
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

    if (confirmed == true && widget.onLogout != null) {
      await widget.onLogout!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeSession = widget.session;
    final displayName = _editedName ?? activeSession?.name ?? 'Lexivo Learner';
    final displayEmail = activeSession?.email ?? 'Offline guest session';

    final learned = widget.progressService?.learnedWordsCount ?? 0;
    final quizzes = widget.progressService?.completedQuizzes ?? 0;
    final accuracy = widget.progressService?.accuracyPercent ?? 0;
    final saved = widget.bookmarkService?.count ?? 0;
    final level = widget.achievementService?.level ?? 1;
    final streak = widget.streakService?.currentStreak ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (widget.settingsService != null)
            IconButton(
              key: const ValueKey('profile-settings-button'),
              tooltip: 'Settings',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SettingsScreen(
                      settingsService: widget.settingsService!,
                      userName: displayName,
                      userEmail: activeSession?.email,
                      onLogout: widget.onLogout == null
                          ? null
                          : () {
                              Navigator.of(context).pop();
                              widget.onLogout!();
                            },
                    ),
                  ),
                );
              },
            ),
          IconButton(
            key: const ValueKey('profile-edit-button'),
            tooltip: 'Edit profile',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editProfile(displayName),
          ),
        ],
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          // Personal Details Hero Card
          LexivoCard(
            variant: LexivoCardVariant.hero,
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  child: Text(
                    _initials(displayName),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  displayName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  displayEmail,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                if (_bio != null && _bio!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _bio!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  alignment: WrapAlignment.center,
                  children: [
                    _heroChip(Icons.emoji_events_outlined, 'Level $level'),
                    _heroChip(
                      Icons.local_fire_department_rounded,
                      '$streak d streak',
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Learning Statistics Grid
          Text('Learning Statistics', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _ProfileStatTile(
                  icon: Icons.menu_book_outlined,
                  color: AppColors.primary,
                  value: '$learned',
                  label: 'Words learned',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ProfileStatTile(
                  icon: Icons.quiz_outlined,
                  color: AppColors.tertiary,
                  value: '$quizzes',
                  label: 'Quizzes done',
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _ProfileStatTile(
                  icon: Icons.insights_rounded,
                  color: AppColors.success,
                  value: '$accuracy%',
                  label: 'Accuracy',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ProfileStatTile(
                  icon: Icons.bookmark_border_rounded,
                  color: AppColors.secondary,
                  value: '$saved',
                  label: 'Saved words',
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),

          // Learning Sections Shortcuts
          Text('Your Progress', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          LexivoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (widget.achievementService != null) ...[
                  ListTile(
                    leading: const Icon(Icons.emoji_events_outlined),
                    title: const Text('Achievements & Rewards'),
                    subtitle: Text(
                      'Level ${widget.achievementService!.level} • ${widget.achievementService!.totalXp} XP • ${widget.achievementService!.unlockedCount}/${widget.achievementService!.totalCount} badges',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      final metrics = AchievementMetrics(
                        learnedWords: learned,
                        bookmarkedWords: saved,
                        completedQuizzes: quizzes,
                        quizAccuracyPercent: accuracy,
                        longestStreak: widget.streakService?.longestStreak ?? 0,
                        completedActivities:
                            widget.historyService?.completedActivities.length ??
                                0,
                      );
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AchievementsScreen(
                            achievementService: widget.achievementService!,
                            metrics: metrics,
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(),
                ],
                if (widget.streakService != null) ...[
                  ListTile(
                    leading: const Icon(Icons.local_fire_department_outlined),
                    title: const Text('Learning Streak'),
                    subtitle: Text(
                      '${widget.streakService!.currentStreak} day streak • ${widget.streakService!.unlockedAchievements.length} badges',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => StreakScreen(
                            streakService: widget.streakService!,
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(),
                ],
                if (widget.progressService != null) ...[
                  ListTile(
                    leading: const Icon(Icons.insights_rounded),
                    title: const Text('Learning Progress'),
                    subtitle: Text('$learned words learned • $quizzes quizzes'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ProgressDashboardScreen(
                            progressService: widget.progressService!,
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(),
                ],
                if (widget.historyService != null) ...[
                  ListTile(
                    leading: const Icon(Icons.history_rounded),
                    title: const Text('Learning History'),
                    subtitle: Text(
                      '${widget.historyService!.items.length} recorded items',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LearningHistoryScreen(
                            historyService: widget.historyService!,
                            bookmarkService: widget.bookmarkService,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Account Information Section
          Text('Account Information', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          LexivoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline_rounded),
                  title: const Text('Display name'),
                  subtitle: Text(displayName),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email address'),
                  subtitle: Text(displayEmail),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: const Text('Account status'),
                  subtitle: Text(
                    activeSession != null
                        ? 'Active local session'
                        : 'Guest offline mode',
                  ),
                ),
                if (activeSession != null) ...[
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.schedule_outlined),
                    title: const Text('Signed in on'),
                    subtitle: Text(_formatDate(activeSession.signedInAt)),
                  ),
                ],
                const Divider(),
                const ListTile(
                  leading: Icon(Icons.shield_outlined),
                  title: Text('Data storage'),
                  subtitle: Text('Offline-first on device'),
                ),
                const Divider(),
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('App version'),
                  subtitle: Text('Lexivo v1.0.0'),
                ),
              ],
            ),
          ),

          if (widget.onLogout != null) ...[
            const SizedBox(height: AppSpacing.lg),
            LexivoButton(
              key: const ValueKey('profile-logout-button'),
              label: 'Sign out',
              icon: Icons.logout_rounded,
              variant: LexivoButtonVariant.secondary,
              expand: true,
              onPressed: _confirmLogout,
            ),
          ],
        ],
      ),
    );
  }

  Widget _heroChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 1,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: AppSpacing.borderPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 15),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStatTile extends StatelessWidget {
  const _ProfileStatTile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LexivoCard(
      padding: AppSpacing.cardPaddingCompact,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: AppSpacing.borderSm,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: theme.textTheme.titleLarge),
                Text(
                  label,
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
