import 'package:flutter/material.dart';
import 'package:test_flutter_memory_card_game/enum/difficulty.dart';
import 'package:test_flutter_memory_card_game/models/game_config.dart';
import 'package:test_flutter_memory_card_game/screens/game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Map<Difficulty, GameConfig> configs = {
    Difficulty.easy: GameConfig(
      gridSize: 3,
      pairs: 4,
      name: 'easy',
      color: Colors.green,
      icon: Icons.sentiment_very_satisfied,
    ),
    Difficulty.medium: GameConfig(
      gridSize: 4,
      pairs: 8,
      name: 'medium',
      color: Colors.orange,
      icon: Icons.sentiment_satisfied,
    ),
    Difficulty.hard: GameConfig(
      gridSize: 5,
      pairs: 12,
      name: 'hard',
      color: Colors.redAccent,
      icon: Icons.sentiment_very_dissatisfied,
    ),
  };

  ///
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,

            colors: [Color(0xFF16213E), Color(0xFF0F3460), Color(0xFF543483)],
          ),
        ),

        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Container(
                margin: EdgeInsets.only(bottom: 60),

                child: Column(
                  children: [
                    Text('🧠', style: TextStyle(fontSize: 80)),

                    SizedBox(height: 20),

                    Text(
                      'memory master',

                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                    ),

                    Text('test your memory skills', style: TextStyle(fontSize: 18, color: Colors.white70)),
                  ],
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),

                child: Column(
                  children: Difficulty.values.map((e) {
                    var config = configs[e];

                    return Container(
                      margin: EdgeInsets.only(bottom: 20),
                      width: double.infinity,
                      child: _buildDifficultyButton(context, e, config),
                    );
                  }).toList(),
                ),
              ),

              SizedBox(height: 40),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),

                child: Text('choose your difficulty level', style: TextStyle(fontSize: 20, color: Colors.white70)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ///
  Widget _buildDifficultyButton(BuildContext context, Difficulty e, GameConfig? config) {
    String description = '${config?.gridSize}x${config?.gridSize} grid - ${config?.pairs} pairs';

    return ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GameScreen(difficulty: e, config: config),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: config?.color.withValues(alpha: 0.2),
        foregroundColor: Colors.white,
        padding: EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),

          side: BorderSide(color: config!.color, width: 2),
        ),
        elevation: 0,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),

            decoration: BoxDecoration(
              color: config.color.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(config.icon, size: 30, color: config.color),
          ),

          SizedBox(width: 20),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(config.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

                SizedBox(height: 5),

                Text(description, style: TextStyle(fontSize: 16, color: Colors.white70)),
              ],
            ),
          ),

          Icon(Icons.arrow_forward_ios, color: config.color, size: 20),
        ],
      ),
    );
  }
}
