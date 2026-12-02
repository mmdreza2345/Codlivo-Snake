import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/game_session.dart';
import '../app/snake_theme.dart';
import '../game/engine/snake_engine.dart';
import '../game/input/game_controls.dart';
import '../game/rendering/snake_board.dart';
import '../localization/app_localizations.dart';
import '../services/platform_services.dart';
import '../services/preferences.dart';
import '../widgets/snake_chrome.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.preferences,
    required this.platform,
  });

  final PreferencesController preferences;
  final PlatformServices platform;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final GameSession _session;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _session = GameSession(
      tickerProvider: this,
      preferences: widget.preferences,
      platform: widget.platform,
    )..start();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        if (state != AppLifecycleState.resumed) _session.pause();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _session.interpolate = !MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _session.dispose();
    super.dispose();
  }

  void _back() {
    if (_session.engine.status == GameStatus.running) {
      _session.pause();
    } else {
      Navigator.of(context).pop();
    }
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final status = _session.engine.status;
    final direction = directionForKey(key);
    if (direction != null && status == GameStatus.running) {
      _session.turn(direction);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      _back();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.space) {
      if (status == GameStatus.running) {
        _session.pause();
        return KeyEventResult.handled;
      }
      if (status == GameStatus.paused) {
        _session.resume();
        return KeyEventResult.handled;
      }
    }
    if (key == LogicalKeyboardKey.keyR && status != GameStatus.running) {
      _session.restart();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final desktop = usesDesktopLayout(Theme.of(context).platform);

    return Focus(
      autofocus: true,
      onKeyEvent: _handleKey,
      child: ListenableBuilder(
        listenable: _session,
        builder: (context, child) {
          final engine = _session.engine;
          final running = engine.status == GameStatus.running;
          return PopScope(
            canPop: !running,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _session.pause();
            },
            child: Scaffold(
              body: SafeArea(
                minimum: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                child: Stack(
                  children: [
                    ExcludeSemantics(
                      excluding: !running,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 700),
                          child: Column(
                            children: [
                              _GameHeader(
                                strings: strings,
                                running: running,
                                onBack: _back,
                                onPause: _session.pause,
                              ),
                              const SizedBox(height: 7),
                              _ScoreStrip(
                                strings: strings,
                                score: engine.score,
                                highScore: _session.highScore,
                              ),
                              const SizedBox(height: 8),
                              Expanded(
                                child: _PlayArea(
                                  session: _session,
                                  running: running,
                                  buttons: widget
                                      .preferences
                                      .directionButtonsEnabled,
                                ),
                              ),
                              if (!widget.preferences.directionButtonsEnabled)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    strings.text(
                                      desktop ? 'desktopHint' : 'mobileHint',
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: snakeMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (!running)
                      _GameOverlay(
                        strings: strings,
                        status: engine.status,
                        score: engine.score,
                        newHighScore: _session.newHighScore,
                        onResume: _session.resume,
                        onRestart: _session.restart,
                        onExit: _back,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GameHeader extends StatelessWidget {
  const _GameHeader({
    required this.strings,
    required this.running,
    required this.onBack,
    required this.onPause,
  });

  final AppLocalizations strings;
  final bool running;
  final VoidCallback onBack;
  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        BackButton(onPressed: onBack),
        const BrandLockup(),
        SizedBox.square(
          dimension: 48,
          child: running
              ? HeaderIcon(
                  key: const ValueKey('pause-button'),
                  icon: Icons.pause_rounded,
                  label: strings.text('pause'),
                  onPressed: onPause,
                )
              : null,
        ),
      ],
    );
  }
}

class _ScoreStrip extends StatelessWidget {
  const _ScoreStrip({
    required this.strings,
    required this.score,
    required this.highScore,
  });

  final AppLocalizations strings;
  final int score;
  final int highScore;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _Stat(
            label: strings.text('score'),
            value: strings.number(score),
            valueKey: const ValueKey('game-score'),
          ),
          _Stat(
            label: strings.text('highScore'),
            value: strings.number(highScore),
            valueKey: const ValueKey('game-high-score'),
            muted: true,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.valueKey,
    this.muted = false,
  });

  final String label;
  final String value;
  final Key valueKey;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: snakeMuted, fontSize: 12),
          ),
          Text(
            value,
            key: valueKey,
            style: TextStyle(
              color: muted ? snakeMuted : snakeInk,
              fontSize: 26,
              fontWeight: FontWeight.w700,
              height: 1.14,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayArea extends StatelessWidget {
  const _PlayArea({
    required this.session,
    required this.running,
    required this.buttons,
  });

  final GameSession session;
  final bool running;
  final bool buttons;

  @override
  Widget build(BuildContext context) {
    final engine = session.engine;
    final board = Center(
      child: AspectRatio(
        aspectRatio: engine.columns / engine.rows,
        child: SwipeInput(
          key: const ValueKey('board-input'),
          enabled: running,
          onDirection: session.turn,
          child: SnakeBoard(
            key: const ValueKey('game-board'),
            engine: engine,
            progress: session.interpolation,
          ),
        ),
      ),
    );
    if (!buttons) return board;

    final controls = DirectionPad(onDirection: session.turn);
    return LayoutBuilder(
      builder: (context, size) {
        if (size.maxWidth >= 440 && size.maxWidth > size.maxHeight * 1.25) {
          return Row(
            children: [
              Expanded(child: board),
              const SizedBox(width: 10),
              controls,
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: board),
            const SizedBox(height: 8),
            controls,
          ],
        );
      },
    );
  }
}

class _GameOverlay extends StatelessWidget {
  const _GameOverlay({
    required this.strings,
    required this.status,
    required this.score,
    required this.newHighScore,
    required this.onResume,
    required this.onRestart,
    required this.onExit,
  });

  final AppLocalizations strings;
  final GameStatus status;
  final int score;
  final bool newHighScore;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final paused = status == GameStatus.paused;
    final title = switch (status) {
      GameStatus.victory => 'victory',
      GameStatus.gameOver => 'gameOver',
      _ => 'paused',
    };
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0xb508090b),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: snakeSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(21, 22, 21, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        liveRegion: true,
                        child: Text(
                          strings.text(title),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (!paused) ...[
                        const SizedBox(height: 5),
                        Text(
                          "${strings.text('score')}  ${strings.number(score)}",
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: snakeMuted),
                        ),
                        if (newHighScore)
                          Text(
                            strings.text('newHighScore'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xffa6c0ff),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                      const SizedBox(height: 17),
                      if (paused)
                        FilledButton(
                          key: const ValueKey('resume-button'),
                          onPressed: onResume,
                          child: Text(strings.text('resume')),
                        ),
                      if (paused)
                        TextButton(
                          key: const ValueKey('restart-button'),
                          onPressed: onRestart,
                          child: Text(strings.text('restart')),
                        )
                      else
                        FilledButton(
                          key: const ValueKey('restart-button'),
                          onPressed: onRestart,
                          child: Text(strings.text('restart')),
                        ),
                      TextButton(
                        key: const ValueKey('main-menu-button'),
                        onPressed: onExit,
                        child: Text(strings.text('mainMenu')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
