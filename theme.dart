import 'package:flutter/material.dart';
import 'models.dart';

const ink = Color(0xFF0F2A3A);
const paper = Color(0xFFEEF2F4);

Color catColor(Cat c) => switch (c) {
      Cat.opening => const Color(0xFF5B6B76),
      Cat.situation => const Color(0xFF2F6FED),
      Cat.problem => const Color(0xFFD98A0B),
      Cat.implication => const Color(0xFFC8383F),
      Cat.needPayoff => const Color(0xFF2E9E6B),
      Cat.pitch => const Color(0xFF7A52C7),
      Cat.close => const Color(0xFF3D4F5C),
    };

String catLabel(Cat c) => switch (c) {
      Cat.opening => 'Open',
      Cat.situation => 'Situation',
      Cat.problem => 'Problem',
      Cat.implication => 'Implication',
      Cat.needPayoff => 'Need-payoff',
      Cat.pitch => 'Pitch',
      Cat.close => 'Close',
    };

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF16506B)),
      scaffoldBackgroundColor: paper,
      appBarTheme: const AppBarTheme(
        backgroundColor: paper,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
