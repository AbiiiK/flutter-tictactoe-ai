// game_logic.dart: Game rules and state. Holds the board, validates moves, checks win or draw, and picks AI moves (Easy, Medium, Hard).
// Author: Abinayan Krishnamoorthy

import 'dart:math';

enum Player { x, o }          // X starts, O goes second
enum Difficulty { easy, medium, hard }  // AI levels

// Single match rules and state, UI calls this class
class GameLogic {
  final List<Player?> _board = List<Player?>.filled(9, null); // cells 0..8, null means empty
  final List<int> _moveHistory = [];                          // indices in play order, used for undo

  Player currentPlayer = Player.x; // whose turn right now
  Player? winner;                  // set when someone wins, stays null on draw
  bool _gameFinished = false;      // true after a win or a full board, blocks more moves
  int _mediumStrategyCounter = 0;  // medium alternates between random and strategy

  List<Player?> get board => List<Player?>.unmodifiable(_board); // read only board for UI and tests
  bool get isGameFinished => _gameFinished;                      // finished state, win or draw

  // Draw when the board is full and no winner
  bool get isDraw => winner == null && !_board.contains(null);

  // Collect empty indices from left to right
  List<int> _getEmptyCells() {
    final result = <int>[];
    for (int i = 0; i < 9; i++) {
      if (_board[i] == null) result.add(i);
    }
    return result;
  }

  // Start a fresh game, clear board and flags, reset to X
  void reset() {
    for (int i = 0; i < 9; i++) {
      _board[i] = null;
    }
    _moveHistory.clear();
    currentPlayer = Player.x;
    winner = null;
    _gameFinished = false;
    _mediumStrategyCounter = 0;
  }

  // Place the current mark at index 0..8, return false if finished, out of range, or occupied
  // Check win or draw immediately, if not finished switch turn
  bool makeMove(int index) {
    if (_gameFinished || index < 0 || index > 8 || _board[index] != null) return false;
    _board[index] = currentPlayer;
    _moveHistory.add(index);
    winner = _checkForWinner();
    if (winner != null || _isDraw()) {
      _gameFinished = true;
      return true;
    }
    currentPlayer = currentPlayer == Player.x ? Player.o : Player.x;
    return true;
  }

  // Scan all eight lines, if three match return that player, else null
  Player? _checkForWinner() {
    const lines = [
      [0,1,2],[3,4,5],[6,7,8],   // rows
      [0,3,6],[1,4,7],[2,5,8],   // columns
      [0,4,8],[2,4,6],           // diagonals
    ];
    for (final line in lines) {
      final a = _board[line[0]];
      final b = _board[line[1]];
      final c = _board[line[2]];
      if (a != null && a == b && b == c) return a;
    }
    return null;
  }

  // Full board and no winner means draw
  bool _isDraw() {
    for (final cell in _board) {
      if (cell == null) return false;
    }
    return winner == null;
  }

  // AI move for the given difficulty, returns 0..8, returns -1 if no legal moves
  // Easy is random, Medium alternates random and strategy, Hard uses the full order
  int getAIMove(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.easy:
        return _getRandomMove();
      case Difficulty.medium:
        _mediumStrategyCounter++;
        return (_mediumStrategyCounter % 2 == 1)
            ? _getRandomMove()
            : _getHardMove(Player.o);
      case Difficulty.hard:
        return _getHardMove(Player.o);
    }
  }

  // Pick a random empty cell, return -1 if none
  int _getRandomMove() {
    final empty = _getEmptyCells();
    if (empty.isEmpty) return -1;
    final r = Random();
    return empty[r.nextInt(empty.length)];
  }

  // If placing p somewhere wins right now, return that cell, else null
  int? _findWinningMove(Player p) {
    final empty = _getEmptyCells();
    for (final cell in empty) {
      _board[cell] = p;
      final w = _checkForWinner();
      _board[cell] = null;
      if (w == p) return cell;
    }
    return null;
  }

  // Try to make a fork, two separate one move wins next turn, else null
  int? _findForkMove(Player ai) {
    final empty = _getEmptyCells();
    const lines = <List<int>>[
      [0,1,2],[3,4,5],[6,7,8],
      [0,3,6],[1,4,7],[2,5,8],
      [0,4,8],[2,4,6],
    ];

    // Simulate playing at cell, count lines with two of mine and one empty
    int countChancesAfter(int cell) {
      int chances = 0;
      final tmp = List<Player?>.from(_board);
      tmp[cell] = ai;
      for (final line in lines) {
        final a = tmp[line[0]];
        final b = tmp[line[1]];
        final c = tmp[line[2]];
        final aiCount = (a == ai ? 1 : 0) + (b == ai ? 1 : 0) + (c == ai ? 1 : 0);
        final emptyCount = (a == null ? 1 : 0) + (b == null ? 1 : 0) + (c == null ? 1 : 0);
        if (aiCount == 2 && emptyCount == 1) chances++;
      }
      return chances;
    }

    for (final cell in empty) {
      if (countChancesAfter(cell) >= 2) return cell;
    }
    return null;
  }

  // Hard order, win, block, fork, center, opposite corner, any corner, side
  int _getHardMove(Player ai) {
    final opponent = ai == Player.x ? Player.o : Player.x;

    final win = _findWinningMove(ai);
    if (win != null) return win;

    final block = _findWinningMove(opponent);
    if (block != null) return block;

    final forkCell = _findForkMove(ai);
    if (forkCell != null) return forkCell;

    if (_board[4] == null) return 4;

    const corners = [0, 2, 6, 8];
    final opponentCorners = corners.where((c) => _board[c] == opponent).toList();
    if (opponentCorners.isNotEmpty) {
      for (final oppCorner in opponentCorners) {
        final opposite = 8 - oppCorner;
        if (_board[opposite] == null) return opposite;
      }
    }

    for (final c in corners) {
      if (_board[c] == null) return c;
    }

    final sides = [1, 3, 5, 7];
    for (final s in sides) {
      if (_board[s] == null) return s;
    }

    final empty = _getEmptyCells();
    return empty.isNotEmpty ? empty.first : -1;
  }

  // Undo the last full turn, remove AI and player moves, keep Medium in sync, restore X to move, clear winner and finished flags
  bool undoLastPair() {
    if (_moveHistory.length < 2 || _gameFinished) return false;
    final lastAIMove = _moveHistory.removeLast();
    final lastPlayerMove = _moveHistory.removeLast();
    _board[lastAIMove] = null;
    _board[lastPlayerMove] = null;
    if (_mediumStrategyCounter > 0) {
      _mediumStrategyCounter--;
    }
    currentPlayer = Player.x;
    winner = null;
    _gameFinished = false;
    return true;
  }
}