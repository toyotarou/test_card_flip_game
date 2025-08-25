import 'package:flutter/material.dart';

class GameConfig {
  final int gridSize;
  final int pairs;
  final String name;
  final Color color;
  final IconData icon;

  GameConfig({
    required this.gridSize,
    required this.pairs,
    required this.name,
    required this.color,
    required this.icon,
  });
}
