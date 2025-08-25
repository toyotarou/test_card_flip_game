import 'dart:math';

import 'package:flutter/material.dart';
import 'package:test_flutter_memory_card_game/enum/difficulty.dart';
import 'package:test_flutter_memory_card_game/models/game_card.dart';
import 'package:test_flutter_memory_card_game/models/game_config.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.difficulty, required this.config});

  final Difficulty difficulty;
  final GameConfig config;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  List<GameCard> cards = [];
  List<int> flippedCards = [];
  int moves = 0;
  int matches = 0;
  bool canFlip = true;
  bool gameStarted = false;
  DateTime? gameStartTime;
  late AnimationController flipAnimationController;
  late AnimationController matchAnimationController;
  late AnimationController wrongAnimationController;

  final List<String> symbols = [
    '01',
    '02',
    '03',
    '04',
    '05',
    '06',
    '07',
    '08',
    '09',
    '10',

    '11',
    '12',
    '13',
    '14',
    '15',
    '16',
    '17',
    '18',
    '19',
    '20',

    '21',
    '22',
    '23',
    '24',
  ];

  ///
  @override
  void initState() {
    super.initState();

    _initControllers();

    _initGame();
  }

  ///
  void _initControllers() {
    flipAnimationController = AnimationController(vsync: this, duration: Duration(milliseconds: 300));

    matchAnimationController = AnimationController(vsync: this, duration: Duration(milliseconds: 400));

    wrongAnimationController = AnimationController(vsync: this, duration: Duration(milliseconds: 500));
  }

  @override
  void dispose() {
    flipAnimationController.dispose();
    matchAnimationController.dispose();
    wrongAnimationController.dispose();

    super.dispose();
  }

  ///
  void _initGame() {
    flippedCards.clear();

    cards.clear();

    moves = 0;
    matches = 0;
    canFlip = true;
    gameStarted = false;
    gameStartTime = null;

    List<String> gameSymbols = symbols.take(widget.config.pairs).toList();

    List<String> cardPairs = [...gameSymbols, ...gameSymbols];

    int totalCards = widget.config.gridSize * widget.config.gridSize;

    while (cardPairs.length < totalCards) {
      cardPairs.add('99');
    }

    cardPairs.shuffle(Random());

    for (int i = 0; i < totalCards; i++) {
      cards.add(GameCard(id: i, symbol: cardPairs[i]));
    }

    setState(() {});
  }

  ///
  void _flipCard({required int index}) {
    if (!canFlip ||
        cards[index].isFlipped ||
        cards[index].isMatched ||
        cards[index].isAnimating ||
        flippedCards.length >= 2) {
      return;
    }

    if (!gameStarted) {
      gameStarted = true;
      gameStartTime = DateTime.now();
    }

    setState(() {
      cards[index].isFlipped = true;
      cards[index].isAnimating = true;
      flippedCards.add(index);
    });

    flipAnimationController.forward().then((_) {
      flipAnimationController.reset();

      cards[index].isAnimating = false;
    });

    if (flippedCards.length == 2) {
      moves++;
      _checkForMatch();
    }
  }

  ///
  void _checkForMatch() {
    canFlip = false;

    Future.delayed(Duration(milliseconds: 600), () {
      if (!mounted) {
        return;
      }

      int firstIndex = flippedCards[0];
      int secondIndex = flippedCards[1];

      if (cards[firstIndex].symbol == cards[secondIndex].symbol) {
        setState(() {
          cards[firstIndex].isMatched = true;
          cards[secondIndex].isMatched = true;
          matches++;
        });

        matchAnimationController.forward().then((_) {
          if (mounted) {
            matchAnimationController.reset();
          }
        });

        if (matches == widget.config.pairs) {
          _showWinDialog();
        }
      } else {
        wrongAnimationController.forward().then((_) {
          if (mounted) {
            wrongAnimationController.reset();

            setState(() {
              cards[firstIndex].isFlipped = false;
              cards[secondIndex].isFlipped = false;
            });
          }
        });
      }

      if (mounted) {
        flippedCards.clear();
        canFlip = true;
      }
    });
  }

  ///
  String getGameTime() {
    if (gameStartTime == null) {
      return '00:00';
    }

    final duration = DateTime.now().difference(gameStartTime!);
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  ///
  void _showWinDialog() {
    final gameTime = getGameTime();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Color(0xFF1A1A2E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),

          title: Column(
            children: [
              Text('😀', style: TextStyle(fontSize: 40)),
              SizedBox(height: 10),

              Text(
                'congratulations',

                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStatRow('Difficulty', widget.config.name, widget.config.color),
              _buildStatRow('Timer', gameTime, Colors.blueAccent),
              _buildStatRow('Moves', moves.toString(), Colors.orange),
              _buildStatRow('Matches', '$matches / ${widget.config.pairs}', Colors.green),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: Text('menu', style: TextStyle(color: Colors.white70)),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _initGame();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.config.color,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('play again'),
            ),
          ],
        );
      },
    );
  }

  ///
  Widget _buildStatRow(String label, String value, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.white70, fontSize: 16)),

          Text(
            value,

            style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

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

            colors: [Color(0xFF16213E), Color(0xFF0F3460), Color(0xFF533483)],
          ),
        ),

        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.arrow_back, color: Colors.white70),
                    ),

                    Expanded(
                      child: Text(
                        widget.config.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),

                    IconButton(
                      onPressed: () {
                        _initGame();
                      },
                      icon: Icon(Icons.refresh, color: Colors.white70),
                    ),
                  ],
                ),
              ),

              Container(
                margin: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.2),

                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1),
                ),

                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatCard('Time', getGameTime(), Colors.blue, Icons.timer),

                    _buildStatCard('Moves', moves.toString(), Colors.orange, Icons.touch_app),
                    _buildStatCard('Matches', '$matches / ${widget.config.pairs}', Colors.green, Icons.check_circle),
                  ],
                ),
              ),

              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(20),

                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: widget.config.gridSize,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: cards.length,
                    itemBuilder: (context, index) {
                      return _buildCard(index);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ///
  Widget _buildStatCard(String title, String value, MaterialColor color, IconData icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 30, color: color),

        SizedBox(height: 5),
        Text(title, style: TextStyle(fontSize: 16, color: Colors.white70)),

        SizedBox(height: 5),

        Text(
          value,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  ///
  Widget _buildCard(int index) {
    GameCard card = cards[index];

    bool showFront = card.isFlipped || card.isMatched;

    return GestureDetector(
      onTap: () {
        _flipCard(index: index);
      },
      child: AnimatedBuilder(
        animation: Listenable.merge([matchAnimationController, wrongAnimationController]),
        builder: (context, child) {
          double scale = 1.0;
          double shake = 0.0;

          if (card.isMatched) {
            scale = 1.0 + (matchAnimationController.value * 0.15);
          }

          if (flippedCards.contains(index) && !card.isMatched) {
            shake = wrongAnimationController.value * 5;
          }

          return Transform.translate(
            offset: Offset(shake, 0),
            child: Transform.scale(
              scale: scale,
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),

                decoration: BoxDecoration(
                  gradient: showFront
                      ? card.isMatched
                            ? LinearGradient(
                                colors: [Colors.green[400]!, Colors.green[600]!],

                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : LinearGradient(
                                colors: [Colors.white, Colors.grey[100]!],

                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                      : LinearGradient(
                          colors: [
                            widget.config.color.withValues(alpha: 0.8),
                            widget.config.color.withValues(alpha: 0.6),
                          ],

                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),

                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: Offset(0, 5)),
                  ],
                ),

                child: Center(
                  child: showFront
                      ? Text(
                          card.symbol,
                          style: TextStyle(
                            fontSize: widget.config.gridSize == 3
                                ? 70
                                : widget.config.gridSize == 4
                                ? 50
                                : 40,
                          ),
                        )
                      : Icon(
                          Icons.question_mark,
                          color: Colors.white.withValues(alpha: 0.8),
                          size: widget.config.gridSize == 3
                              ? 70
                              : widget.config.gridSize == 4
                              ? 50
                              : 40,
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
