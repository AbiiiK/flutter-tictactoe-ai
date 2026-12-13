# Tic-Tac-Toe with AI (Flutter)

A cross-platform Noughts and Crosses (Tic-Tac-Toe) game built with Flutter. You play against the computer.

## Features

- Three AI difficulty levels: **Easy**, **Medium** and **Hard**
- Undo moves and start a new game
- Win, draw and loss detection
- Win/loss/draw statistics saved on the device with `shared_preferences`, with a reset option
- Game logic kept separate from the UI and covered by unit tests

## Run

Requires the Flutter SDK (Dart `^3.9.2`).

```bash
flutter pub get
flutter run        # pick a device: Android, iOS, web or desktop
flutter test       # run the game-logic unit tests
```

## Structure

```text
lib/
  main.dart                  # app entry point, theme and routes
  logic/game_logic.dart      # board state, rules, win/draw checks, AI moves, undo
  screens/home_screen.dart   # how to play, stats, difficulty selection
  screens/game_screen.dart   # 3x3 board UI, AI turns, undo/new game
test/
  game_logic_test.dart       # unit tests for the game logic
```

## Author

Abinayan Krishnamoorthy
