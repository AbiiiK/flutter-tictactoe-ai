// game_screeen.dart: UI for the game. Shows the 3x3 grid, handles taps, runs the AI turn, and lets you undo or start a new game. Updates stats.
// Author: Abinayan Krishnamoorthy

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '/logic/game_logic.dart';

class GameScreen extends StatefulWidget {
  final Difficulty difficulty;
  const GameScreen({super.key, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final GameLogic game = GameLogic(); // single match instance, reused per screen
  bool _alreadySaved = false;         // prevent double-saving results

  @override
  void initState() {
    super.initState();
    _checkAITurn(); // if AI should start (or move first), let it respond
  }

  // If it’s the AI’s turn, wait briefly, ask for a move, play once, then check end state.
  Future<void> _checkAITurn() async {
    if (game.currentPlayer != Player.o || game.isDraw || game.winner != null) return;

    await Future.delayed(const Duration(milliseconds: 400)); // small delay to make the game feel natural

    final aiMove = game.getAIMove(widget.difficulty);
    if (aiMove < 0) return; // no legal moves

    if (mounted) {
      setState(() {
        game.makeMove(aiMove);
        _alreadySaved = false; // allow saving if this move ended the game
      });
      _handleGameEnd();
    }
  }

  // Handle a user tap but only when it’s X’s turn and the game is ongoing.
  void _handleCellTap(int index) {
    if (game.currentPlayer != Player.x || game.winner != null || game.isDraw) return;

    final moved = game.makeMove(index);
    if (!moved) return; // ignore invalid or blocked cells

    setState(() {
      _alreadySaved = false; // reset save guard for this round
    });

    _handleGameEnd(); // save if ended by player move
    _checkAITurn();   // otherwise let AI reply
  }

  // Save once per finished game for wins, losses for draws, avoid duplicate writes.
  Future<void> _handleGameEnd() async {
    if ((game.winner != null || game.isDraw) && !_alreadySaved) {
      await _updateStats();
      setState(() {
        _alreadySaved = true;
      });
    }
  }

  // Update persistent counters for wins, losses for draws.
  Future<void> _updateStats() async {
    final prefs = await SharedPreferences.getInstance();

    if (game.winner == Player.x) {
      final current = prefs.getInt('wins') ?? 0;
      await prefs.setInt('wins', current + 1);
    } else if (game.winner == Player.o) {
      final current = prefs.getInt('losses') ?? 0;
      await prefs.setInt('losses', current + 1);
    } else if (game.isDraw) {
      final current = prefs.getInt('draws') ?? 0;
      await prefs.setInt('draws', current + 1);
    }
  }

  // Start over, clear flags, let AI move again if it’s O to start.
  void _restartGame() {
    setState(() {
      game.reset();
      _alreadySaved = false;
    });
    _checkAITurn();
  }

  // Undo the last full turn (player + AI), enable again if available.
  void _undoMove() {
    final undone = game.undoLastPair();
    if (undone) {
      setState(() {
        _alreadySaved = false;
      });
    }
  }

  // One grid tile, shows X or O, forwards taps.
  Widget _buildGridCell(int index) {
    final cell = game.board[index];
    String symbol = '';
    Color color = Colors.black;

    if (cell == Player.x) {
      symbol = 'X';
      color = Colors.blue;
    } else if (cell == Player.o) {
      symbol = 'O';
      color = Colors.red;
    }

    return GestureDetector(
      onTap: () => _handleCellTap(index),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Center(
          child: Text(
            symbol,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  // Short status line, user-friendly.
  String _getStatusMessage() {
    if (game.winner == Player.x) return 'You win!';
    if (game.winner == Player.o) return 'AI wins!';
    if (game.isDraw) return 'Draw game!';
    return game.currentPlayer == Player.x ? 'Your turn' : 'AI thinking...';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Game - ${widget.difficulty.name}'), // show chosen difficulty
        actions: [
          IconButton(
            onPressed: _restartGame,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              _getStatusMessage(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            AspectRatio(
              aspectRatio: 1,
              child: GridView.builder(
                itemCount: 9,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
                itemBuilder: (_, i) => _buildGridCell(i),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: (game.winner != null || game.isDraw) ? null : _undoMove,
                    icon: const Icon(Icons.undo),
                    label: const Text('Undo'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _restartGame,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('New Game'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.home),
                label: const Text('Back to Home'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
