import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_flame_word_connect/features/flame/games/word_connect_game.dart';

class LetterNode extends CircleComponent
    with HasGameReference<WordConnectGame> {
  final String letter;
  bool isSelected = false;

  // Colors for different states
  final Color _defaultColor = Colors.white;
  final Color _selectedColor = Colors.orangeAccent;
  late TextComponent textComponent;

  LetterNode({
    required this.letter,
    required double radius,
    required Vector2 position,
  }) : super(radius: radius, position: position, anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    super.onLoad();

    // Visual setup for the circle background
    paint = Paint()
      ..color = _defaultColor
      ..style = PaintingStyle.fill;

    // Add a border/shadow effect
    add(
      CircleComponent(
        radius: radius,
        paint: Paint()
          ..color = Colors.black.withAlpha((0.2 * 255).truncate())
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      ),
    );

    // Add the Letter Text in the center
    textComponent = TextComponent(
      text: letter,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.black54,
        ),
      ),
      anchor: Anchor.center,
      position: size / 2, // Centers text within the circle
    );
    add(textComponent);
  }

  void select() {
    isSelected = true;
    paint.color = _selectedColor;
  }

  void reset() {
    isSelected = false;
    paint.color = _defaultColor;
  }
}
