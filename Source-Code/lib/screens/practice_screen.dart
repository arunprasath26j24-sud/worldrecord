import 'package:material_ui/material_ui.dart';

import '../widgets/empty_state_card.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Practice')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: EmptyStateCard(
            icon: Icons.style_outlined,
            title: 'Practice sessions',
            subtitle: 'Flashcards and quick quizzes will appear here.',
          ),
        ),
      ),
    );
  }
}
