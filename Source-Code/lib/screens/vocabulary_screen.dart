import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state_card.dart';

class VocabularyScreen extends StatelessWidget {
  const VocabularyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Words')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: EmptyStateCard(
            icon: Icons.menu_book_outlined,
            title: 'No words saved yet',
            subtitle: 'Add vocabulary entries here to review and organize them.',
          ),
        ),
      ),
    );
  }
}
