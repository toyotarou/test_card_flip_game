class GameCard {
  final int id;
  final String symbol;
  bool isFlipped;
  bool isMatched;
  bool isAnimating;

  GameCard({
    required this.id,
    required this.symbol,
    this.isFlipped = false,
    this.isMatched = false,
    this.isAnimating = false,
  });
}
