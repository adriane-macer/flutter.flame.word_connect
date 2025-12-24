import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_flame_word_connect/features/flame/components/letter_node.dart';
import 'package:flutter_flame_word_connect/features/flame/logic/word_game_cubit.dart';

class WordConnectGame extends FlameGame with PanDetector, HasGameReference<WordConnectGame> {
  final WordGameCubit cubit;
  List<LetterNode> letters = [];
  List<LetterNode> selectedNodes = [];

  // Track the current finger position for the "active" line
  Vector2? dragPosition;

  final Paint linePaint = Paint()
    ..color = Colors.orange
    ..strokeWidth = 8
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0) // Softens the edges
    ..strokeCap = StrokeCap.round;

  WordConnectGame({super.children, super.world, super.camera, required this.cubit});


  Vector2 _visualLastPoint = Vector2.zero(); // For smooth line interpolation

  @override
  void onPanUpdate(DragUpdateInfo info) {
    dragPosition = info.eventPosition.widget;

    for (var node in letters) {
      if (node.containsPoint(dragPosition!) && !selectedNodes.contains(node)) {
        node.select();
        selectedNodes.add(node);
        // Initialize visual point so it doesn't jump from (0,0)
        if (selectedNodes.length == 1) _visualLastPoint = node.position.clone();

        cubit.updateDraft(node.letter);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (selectedNodes.isEmpty) return;

    final path = Path();
    path.moveTo(selectedNodes[0].position.x, selectedNodes[0].position.y);

    for (int i = 1; i < selectedNodes.length; i++) {
      path.lineTo(selectedNodes[i].position.x, selectedNodes[i].position.y);
    }

    // Draw to the "Visual Last Point" which is snapping/interpolating
    if (dragPosition != null) {
      path.lineTo(_visualLastPoint.x, _visualLastPoint.y);
    }

    canvas.drawPath(path, linePaint);
  }

  @override
  void onPanEnd(DragEndInfo info) {
    cubit.submitWord();

    // Clean up
    for (var node in selectedNodes) {
      node.reset();
    }
    selectedNodes.clear();
    dragPosition = null;
  }

  void setupLetterCircle(List<String> alphabet) {
    final double radius = 120; // Radius of the entire wheel
    final Vector2 center = game.size / 2;
    final double angleStep = (2 * 3.14159) / alphabet.length;

    for (int i = 0; i < alphabet.length; i++) {
      // Calculate (x,y) using Cos and Sin
      double x = center.x + radius * math.cos(i * angleStep);
      double y = center.y + radius * math.sin(i * angleStep);

      var node = LetterNode(
        letter: alphabet[i],
        radius: 30, // Size of individual letter circle
        position: Vector2(x, y),
      );

      letters.add(node);
      add(node);
    }
  }

  @override
  Future onLoad() async{
    final alphabet = ['A', 'T', 'C', ];
    setupLetterCircle(alphabet);
  }

  void onWordSuccess(String word) {
    // 1. Identify which nodes were part of the success
    // In a real game, you'd match the specific LetterNode instances
    for (var node in selectedNodes) {
      // Create a "ghost" copy of the letter to fly to the grid
      final ghost = TextComponent(
        text: node.letter,
        position: node.position.clone(),
        anchor: Anchor.center,
        textRenderer: node.textComponent.textRenderer, // Use same style
      );
      add(ghost);

      // 2. Add the "Fly and Fade" effect
      ghost.add(
        MoveEffect.to(
          Vector2(size.x / 2, -100), // Target position (e.g., the top grid)
          EffectController(duration: 0.6, curve: Curves.easeInCubic),
          onComplete: () => ghost.removeFromParent(),
        ),
      );

      ghost.add(
        OpacityEffect.fadeOut(
          EffectController(duration: 0.6),
        ),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (selectedNodes.isNotEmpty && dragPosition != null) {
      final lastNodePos = selectedNodes.last.position;

      // Determine if we should snap or follow finger
      LetterNode? hoveringNode;
      for (var node in letters) {
        // If finger is within 40 pixels of any node
        if (node.position.distanceTo(dragPosition!) < 40) {
          hoveringNode = node;
          break;
        }
      }

      // Logic: If hovering over a node, target its center.
      // Otherwise, target the finger.
      Vector2 target = hoveringNode?.position ?? dragPosition!;

      // Smoothly interpolate the line end (Linear Interpolation)
      // This creates a "rubber band" feel
      _visualLastPoint += (target - _visualLastPoint) * 20 * dt;
    }
  }
}