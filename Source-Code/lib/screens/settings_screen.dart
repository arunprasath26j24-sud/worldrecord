import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../widgets/lexivo_button.dart';
import '../widgets/lexivo_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    this.userName,
    this.userEmail,
    this.onLogout,
  });

  final String? userName;
  final String? userEmail;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          if (userEmail != null) ...[
            LexivoCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.account_circle_outlined),
                title: Text(userName?.isNotEmpty == true ? userName! : 'Signed in'),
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
      ),
    );
  }
}
