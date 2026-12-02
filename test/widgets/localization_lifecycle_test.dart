import 'package:codlivo_snake/app/codlivo_snake_app.dart';
import 'package:codlivo_snake/game/models/game_rules.dart';
import 'package:codlivo_snake/game/rendering/snake_board.dart';
import 'package:codlivo_snake/localization/app_localizations.dart';
import 'package:codlivo_snake/services/preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<PreferencesController> mount(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await PreferencesController.load();
    addTearDown(preferences.dispose);
    await tester.pumpWidget(CodlivoSnakeApp(preferences: preferences));
    await tester.pumpAndSettle();
    return preferences;
  }

  testWidgets('Persian changes the app direction and formats scores', (
    tester,
  ) async {
    final preferences = await mount(tester);
    expect(
      Directionality.of(tester.element(find.text('Play'))),
      TextDirection.ltr,
    );

    await tester.tap(find.byKey(const ValueKey('settings-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-choice')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فارسی').last);
    await tester.pumpAndSettle();

    expect(preferences.language, AppLanguage.persian);
    final settings = tester.element(find.text('تنظیمات'));
    expect(Directionality.of(settings), TextDirection.rtl);
    expect(AppLocalizations.of(settings).number(120), '۱۲۰');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('بازی'), findsOneWidget);
  });

  testWidgets('game remains paused after the app returns to foreground', (
    tester,
  ) async {
    await mount(tester);
    await tester.tap(find.byKey(const ValueKey('play-button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final board = tester.widget<SnakeBoard>(
      find.byKey(const ValueKey('game-board')),
    );
    expect(board.engine.status, GameStatus.running);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    final position = board.engine.body.first;
    expect(board.engine.status, GameStatus.paused);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(board.engine.body.first, position);
    await tester.tap(find.byKey(const ValueKey('resume-button')));
    await tester.pump();
    expect(board.engine.status, GameStatus.running);
  });
}
