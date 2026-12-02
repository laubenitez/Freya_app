enum CardSuit { hearts, diamonds, clubs, spades }

class PlayingCard {
  final CardSuit suit;
  final int rank; // 1 = A, 11 = J, 12 = Q, 13 = K
  bool faceUp;

  PlayingCard({
    required this.suit,
    required this.rank,
    this.faceUp = false,
  });

  bool get isRed => suit == CardSuit.hearts || suit == CardSuit.diamonds;

  String get rankLabel {
    switch (rank) {
      case 1:
        return 'A';
      case 11:
        return 'J';
      case 12:
        return 'Q';
      case 13:
        return 'K';
      default:
        return '$rank';
    }
  }

  String get suitSymbol {
    switch (suit) {
      case CardSuit.hearts:
        return '♥';
      case CardSuit.diamonds:
        return '♦';
      case CardSuit.clubs:
        return '♣';
      case CardSuit.spades:
        return '♠';
    }
  }

  PlayingCard copy() => PlayingCard(suit: suit, rank: rank, faceUp: faceUp);
}