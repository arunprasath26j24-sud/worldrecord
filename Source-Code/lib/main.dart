import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'widgets/async_state_views.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Replace raw red error screens with a friendly Lexivo fallback.
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      child: LexivoErrorView(
        title: 'Unexpected display issue',
        message: 'Please restart this screen or return to the Home tab.',
      ),
    );
  };

  runApp(const LexivoApp());
}
