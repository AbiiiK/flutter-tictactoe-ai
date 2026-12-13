// Unit tests for the game logic. Covers moves, wins, draws, AI basics, undo, and reset.
// Author: Abinayan Krishnamoorthy

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tictactoe_ai/logic/game_logic.dart';

void main() {
  // core gameplay, basic rules and state
  group('Core gameplay', () {
    // checks starting state: empty board, X to move, no winner, not finished
    test('Initial state: empty board, X to move, no winner', () {
      final g = GameLogic();
      expect(g.board.where((c) => c != null).length, 0);
      expect(g.currentPlayer, Player.x);
      expect(g.winner, isNull);
      expect(g.isGameFinished, false);
    });

    // placing a valid move marks the cell and flips turn to O
    test('Valid move places mark and alternates turn', () {
      final g = GameLogic();
      expect(g.makeMove(0), isTrue);
      expect(g.board[0], Player.x);
      expect(g.currentPlayer, Player.o);
    });

    // attempting to play on an occupied cell is rejected and turn does not change
    test('Invalid move on occupied cell is rejected and turn unchanged', () {
      final g = GameLogic();
      expect(g.makeMove(0), isTrue);  // X
      expect(g.makeMove(0), isFalse); // still O to move
      expect(g.currentPlayer, Player.o);
    });

    // three across the top row should declare X the winner and finish the game
    test('Horizontal win detection (0-1-2)', () {
      final g = GameLogic();
      g.makeMove(0); g.makeMove(3);
      g.makeMove(1); g.makeMove(4);
      g.makeMove(2);
      expect(g.winner, Player.x);
      expect(g.isGameFinished, true);
    });

    // three in the left column should declare X the winner and finish the game
    test('Vertical win detection (0-3-6)', () {
      final g = GameLogic();
      g.makeMove(0); g.makeMove(1);
      g.makeMove(3); g.makeMove(2);
      g.makeMove(6);
      expect(g.winner, Player.x);
      expect(g.isGameFinished, true);
    });

    // main diagonal should declare X the winner and finish the game
    test('Diagonal win detection (0-4-8)', () {
      final g = GameLogic();
      g.makeMove(0); g.makeMove(1);
      g.makeMove(4); g.makeMove(2);
      g.makeMove(8);
      expect(g.winner, Player.x);
      expect(g.isGameFinished, true);
    });

    // fills the board with a safe pattern that avoids any 3-in-a-row, should end as a draw
    test('Detects a full-board draw (safe sequence)', () {
      final g = GameLogic();
      // Safe pattern, avoids any 3-in-a-row
      for (final i in [0, 1, 2, 5, 4, 6, 7, 8, 3]) {
        expect(g.makeMove(i), isTrue);
      }
      expect(g.board.any((c) => c == null), isFalse);
      expect(g.winner, isNull);
      expect(g.isGameFinished, true);
    });

    // after a win, no further moves should be accepted
    test('No moves allowed after game is finished', () {
      final g = GameLogic();
      g.makeMove(0); g.makeMove(3);
      g.makeMove(1); g.makeMove(4);
      g.makeMove(2); // X wins
      expect(g.isGameFinished, true);
      expect(g.makeMove(5), isFalse);
    });

    // reset should clear the board and state, and allow moves again from X
    test('Reset clears board and state', () {
      final g = GameLogic();
      g.makeMove(0);
      g.makeMove(1);

      g.reset();

      expect(g.board.where((c) => c != null).length, 0);
      expect(g.currentPlayer, Player.x);
      expect(g.winner, isNull);
      expect(g.isGameFinished, false);

      expect(g.makeMove(0), isTrue);
      expect(g.board[0], Player.x);
    });
  });

  // AI behaviour, quick sanity checks for each level
  group('AI behaviour', () {
    // easy should return a legal empty index
    test('Easy AI returns a legal empty index', () {
      final g = GameLogic();
      g.makeMove(0);               // X
      final move = g.getAIMove(Difficulty.easy);
      expect(move, inInclusiveRange(0, 8));
      expect(g.board[move], isNull);
    });

    // medium should keep producing legal moves across turns (we only assert legality here)
    test('Medium AI returns legal moves across turns', () {
      final g = GameLogic();
      g.makeMove(0);               // X
      final m1 = g.getAIMove(Difficulty.medium);
      expect(g.board[m1], isNull);
      expect(g.makeMove(m1), isTrue); // O plays

      g.makeMove(1);               // X
      final m2 = g.getAIMove(Difficulty.medium);
      expect(g.board[m2], isNull);
    });

    // hard should block the 0-1-2 row threat by playing index 1
    test('Hard AI blocks opponent immediate row win (block at 1)', () {
      final g = GameLogic();
      g.makeMove(0); // X
      g.makeMove(4); // O
      g.makeMove(2); // X threatens row 0-1-2
      final move = g.getAIMove(Difficulty.hard);
      expect(move, 1);
    });

    // hard should take center when X opens a corner
    test('Hard AI takes center when available after X opens corner', () {
      final g = GameLogic();
      g.makeMove(0); // X corner
      final move = g.getAIMove(Difficulty.hard);
      expect(move, 4);
    });

    // hard should take the winning move when it exists (row 3-4-5 -> play 5)
    test('Hard AI plays winning move when available', () {
      final g = GameLogic();
      // Build O: two in a row at 3,4, should take 5
      g.makeMove(0); // X
      g.makeMove(3); // O
      g.makeMove(1); // X
      g.makeMove(4); // O
      g.makeMove(8); // X
      final move = g.getAIMove(Difficulty.hard);
      expect(move, 5);
    });
  });

  // undo behaviour, removes a full player+AI turn
  group('Undo last pair', () {
    // undo removes both recent marks, restores X, and clears finish flags
    test('undoLastPair removes both marks and restores X', () {
      final g = GameLogic();
      g.makeMove(0); // X
      final ai = g.getAIMove(Difficulty.easy);
      expect(g.makeMove(ai), isTrue); // O

      expect(g.board.where((c) => c != null).length, 2);

      final ok = g.undoLastPair();
      expect(ok, true);
      expect(g.board.where((c) => c != null).length, 0);
      expect(g.currentPlayer, Player.x);
      expect(g.winner, isNull);
      expect(g.isGameFinished, false);
    });

    // undo returns false if there are fewer than two moves to remove
    test('undoLastPair returns false when fewer than two moves exist', () {
      final g = GameLogic();
      g.makeMove(0); // only one move
      expect(g.undoLastPair(), false);
    });
  });
}


