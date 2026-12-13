// home_screen.dart: Home screen. Shows how to play, your stats, and buttons to pick a difficulty and start a game.
// Author: Abinayan Krishnamoorthy

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '/logic/game_logic.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Totals stored across runs, loaded from SharedPreferences, shown on the card.
  int wins = 0, losses = 0, draws = 0;

  @override
  void initState() {
    super.initState();
    _loadStats(); // load saved totals on open
  }

  // Fetch counts, update UI.
  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      wins = prefs.getInt('wins') ?? 0;
      losses = prefs.getInt('losses') ?? 0;
      draws = prefs.getInt('draws') ?? 0;
    });
  }

  // Clear counts, refresh card.
  Future<void> _resetStats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('wins', 0);
    await prefs.setInt('losses', 0);
    await prefs.setInt('draws', 0);
    await _loadStats();
  }

  // Go to the game screen with a chosen difficulty, refresh stats on return.
  void _startGame(Difficulty d) {
    Navigator.pushNamed(context, '/game', arguments: d).then((_) => _loadStats());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Noughts & Crosses')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'How to Play',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "You’re X, the AI is O. X goes first.\n" 
              "Tap an empty square to place your mark.\n" 
              "Get three in a row to win - across, down, or diagonally\n " 
              "If all 9 squares fill up with no winner, it’s a draw.\n",
            ),
            const SizedBox(height: 16),

            // Stats card, shows wins, losses, draws, with a clear button.
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    const Text('Your Stats', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Wins: $wins   Losses: $losses   Draws: $draws'),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _resetStats,
                      child: const Text('Clear Stats'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Difficulty picker, easy, medium, hard.
            const Text('Pick Difficulty', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton(onPressed: () => _startGame(Difficulty.easy), child: const Text('Easy')),
                ElevatedButton(onPressed: () => _startGame(Difficulty.medium), child: const Text('Medium')),
                ElevatedButton(onPressed: () => _startGame(Difficulty.hard), child: const Text('Hard')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
