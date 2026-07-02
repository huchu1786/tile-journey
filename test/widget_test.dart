import 'package:flutter_test/flutter_test.dart';
import 'package:tiles_club/main.dart';
import 'package:provider/provider.dart';
import 'package:tiles_club/providers/game_provider.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => GameProvider()),
        ],
        child: const TileExplorerApp(),
      ),
    );

    expect(find.text('Tile Explorer'), findsOneWidget);
    expect(find.text('Start Game'), findsOneWidget);
  });
}
