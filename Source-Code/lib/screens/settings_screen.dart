import 'package:material_ui/material_ui.dart';

import '../models/auth_session.dart';
import '../theme/app_spacing.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    this.session,
    this.onLogout,
  });

  final AuthSession? session;
  final Future<void> Function()? onLogout;

  String _formatDate(DateTime dt) {
    final year = dt.year.toString().padLeft(4, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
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
    final activeSession = session;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          if (activeSession != null) ...[
            LexivoCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.account_circle_outlined),
                    title: Text(activeSession.name),
                    subtitle: Text(activeSession.email),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.schedule_outlined),
                    title: const Text('Active session'),
                    subtitle: Text(
                      'Signed in on ${_formatDate(activeSession.signedInAt)}',
                    ),
                  ),
                ],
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
              key: const ValueKey('settings-logout-button'),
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
