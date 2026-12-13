// App entry point. Sets the theme and routes to the Home and Game screens.

import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/game_screen.dart';
import 'logic/game_logic.dart';

void main() {
  runApp(const NoughtsApp()); 
}

class NoughtsApp extends StatelessWidget {
  const NoughtsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Noughts & Crosses',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue), 
        useMaterial3: true,                                        
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const HomeScreen(), 
        '/game': (ctx) {
          final args = ModalRoute.of(ctx)?.settings.arguments;
          if (args is Difficulty) {
            return GameScreen(difficulty: args); 
          }
          return GameScreen(difficulty: Difficulty.easy);
        },
      },
    );
  }
}
