import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_flame_word_connect/app/presentations/app_view.dart';
import 'package:flutter_flame_word_connect/features/flame/logic/word_game_cubit.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => WordGameCubit(['CAT', 'ACT']),
      child: MaterialApp(
        title: 'Word Connect',
        theme: ThemeData(
          colorScheme: .fromSeed(seedColor: Colors.deepPurple),
        ),
        home: const AppView(),
      ),
    );
  }
}
