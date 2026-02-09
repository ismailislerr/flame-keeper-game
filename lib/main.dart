import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game/flame_keeper_game.dart';
import 'ui/hud/hud_overlay.dart';
import 'ui/menus/main_menu.dart';
import 'ui/menus/pause_menu.dart';
import 'ui/menus/game_over_screen.dart';
import 'ui/menus/inventory_screen.dart';
import 'ui/menus/skill_tree_screen.dart';
import 'ui/dialogs/dialog_overlay.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const FlameKeeperApp());
}

class FlameKeeperApp extends StatelessWidget {
  const FlameKeeperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flame Keeper',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const GamePage(),
    );
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late FlameKeeperGame _game;

  @override
  void initState() {
    super.initState();
    _game = FlameKeeperGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameWidget<FlameKeeperGame>(
        game: _game,
        overlayBuilderMap: {
          'mainMenu': (context, game) => MainMenu(game: game),
          'hud': (context, game) => HudOverlay(game: game),
          'pauseMenu': (context, game) => PauseMenu(game: game),
          'gameOver': (context, game) => GameOverScreen(game: game),
          'inventory': (context, game) => InventoryScreen(game: game),
          'skillTree': (context, game) => SkillTreeScreen(game: game),
          'dialog': (context, game) => ValueListenableBuilder(
            valueListenable: game.npcDataNotifier,
            builder: (context, npcData, _) {
              if (npcData != null) {
                return DialogOverlay(game: game, npcData: npcData);
              }
              return SizedBox.shrink();
            },
          ),
        },
      ),
    );
  }
}
