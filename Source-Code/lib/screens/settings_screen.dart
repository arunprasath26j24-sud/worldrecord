import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../widgets/lexivo_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: const [
          LexivoCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Lexivo'),
              subtitle: Text('Version 1.0.0'),
            ),
          ),
        ],
      ),
    );
  }
}
