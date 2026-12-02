import 'dart:convert';
import 'dart:io';

import 'package:codlivo_snake/game/models/game_rules.dart';
import 'package:codlivo_snake/main.dart' as app;
import 'package:codlivo_snake/services/preferences.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const useNativePreferences = bool.fromEnvironment(
    'CODLIVO_TEST_NATIVE_PREFERENCES',
  );
  if (useNativePreferences) {
    testWidgets('writes a high score to the isolated Linux store', (
      tester,
    ) async {
      final dataHome = Platform.environment['XDG_DATA_HOME'];
      expect(
        Platform.isLinux && dataHome != null && dataHome.startsWith('/'),
        isTrue,
        reason: 'Run with XDG_DATA_HOME set to a new temporary directory.',
      );
      final directory = Directory(dataHome!);
      expect(await directory.list().isEmpty, isTrue);

      final preferences = await PreferencesController.load();
      addTearDown(preferences.dispose);
      const winningScore = 70;
      expect(
        await preferences.recordHighScore(
          GameMode.endless,
          Difficulty.hard,
          winningScore,
        ),
        isTrue,
      );
      final preferencesFile = await directory
          .list(recursive: true)
          .where(
            (entry) =>
                entry is File &&
                entry.path.endsWith('/shared_preferences.json'),
          )
          .cast<File>()
          .single;
      expect(
        jsonDecode(await preferencesFile.readAsString()),
        containsPair('flutter.high_score.endless.hard', winningScore),
      );
    });
  }

  testWidgets('launch, play, pause, resume, and restart', (tester) async {
    if (!useNativePreferences) SharedPreferences.setMockInitialValues({});
    await app.main();
    await tester.pumpAndSettle();

    final play = find.byKey(const Key('play-button'));
    final board = find.byKey(const Key('game-board'));
    final pause = find.byKey(const Key('pause-button'));
    final resume = find.byKey(const Key('resume-button'));
    final restart = find.byKey(const Key('restart-button'));

    expect(play, findsOneWidget);
    await tester.tap(play);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(board, findsOneWidget);

    await tester.tap(pause);
    await tester.pumpAndSettle();
    expect(resume, findsOneWidget);

    await tester.tap(resume);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(resume, findsNothing);

    await tester.tap(pause);
    await tester.pumpAndSettle();
    await tester.tap(restart);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(resume, findsNothing);
    expect(board, findsOneWidget);
    expect(find.byKey(const Key('game-score')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
