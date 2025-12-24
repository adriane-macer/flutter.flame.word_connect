import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_flame_word_connect/features/flame/games/word_connect_game.dart';
import 'package:flutter_flame_word_connect/features/flame/logic/word_game_cubit.dart';

class WordConnectGameWidgets extends StatelessWidget {
  const WordConnectGameWidgets({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WordGameCubit>();
    final game = WordConnectGame(cubit: cubit);

    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: game),
          Positioned(
            top: 50,
            child: BlocBuilder<WordGameCubit, WordGameState>(
              builder: (context, state) {
                return Text(
                  "Current Word: ${state.currentDraft}",
                  style: TextStyle(fontSize: 32),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
