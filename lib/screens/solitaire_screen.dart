// lib/screens/solitaire_screen.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/freya_card_back.dart';

enum Suit { hearts, diamonds, clubs, spades }

class FreyaCard {
  final Suit suit;
  final int rank;
  bool faceUp;

  FreyaCard({
    required this.suit,
    required this.rank,
    this.faceUp = false,
  });

  bool get isRed => suit == Suit.hearts || suit == Suit.diamonds;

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
      case Suit.hearts:
        return '♥';
      case Suit.diamonds:
        return '♦';
      case Suit.clubs:
        return '♣';
      case Suit.spades:
        return '♠';
    }
  }

  FreyaCard copy() => FreyaCard(suit: suit, rank: rank, faceUp: faceUp);
}

class _GameSnapshot {
  final List<List<FreyaCard>> tableau;
  final List<List<FreyaCard>> foundations;
  final List<FreyaCard> stock;
  final List<FreyaCard> waste;
  final int moves;
  final int secondsElapsed;

  _GameSnapshot({
    required this.tableau,
    required this.foundations,
    required this.stock,
    required this.waste,
    required this.moves,
    required this.secondsElapsed,
  });
}

class SolitaireScreen extends StatefulWidget {
  const SolitaireScreen({super.key});

  @override
  State<SolitaireScreen> createState() => _SolitaireScreenState();
}

class _SolitaireScreenState extends State<SolitaireScreen> {
  List<List<FreyaCard>> _tableau = List.generate(7, (_) => []);
  List<List<FreyaCard>> _foundations = List.generate(4, (_) => []);
  List<FreyaCard> _stock = [];
  List<FreyaCard> _waste = [];
  final List<_GameSnapshot> _history = [];

  Timer? _timer;
  int _secondsElapsed = 0;
  int _moves = 0;
  (int col, int cardIdx)? _selectedTableau;
  bool _wasteSelected = false;

  @override
  void initState() {
    super.initState();
    _newGame();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secondsElapsed++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formattedTime {
    final mins = (_secondsElapsed ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsElapsed % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _newGame() {
    final deck = <FreyaCard>[];
    for (final suit in Suit.values) {
      for (int rank = 1; rank <= 13; rank++) {
        deck.add(FreyaCard(suit: suit, rank: rank, faceUp: false));
      }
    }
    deck.shuffle(Random());

    final nextTableau = List.generate(7, (_) => <FreyaCard>[]);
    int cursor = 0;
    for (int col = 0; col < 7; col++) {
      for (int row = 0; row <= col; row++) {
        final card = deck[cursor++];
        card.faceUp = row == col;
        nextTableau[col].add(card);
      }
    }

    setState(() {
      _tableau = nextTableau;
      _foundations = List.generate(4, (_) => <FreyaCard>[]);
      _stock = deck.sublist(cursor);
      _waste = [];
      _history.clear();
      _moves = 0;
      _secondsElapsed = 0;
      _selectedTableau = null;
      _wasteSelected = false;
    });
  }

  void _pushSnapshot() {
    _history.add(
      _GameSnapshot(
        tableau: _tableau
            .map((col) => col.map((c) => c.copy()).toList())
            .toList(),
        foundations:
            _foundations.map((f) => f.map((c) => c.copy()).toList()).toList(),
        stock: _stock.map((c) => c.copy()).toList(),
        waste: _waste.map((c) => c.copy()).toList(),
        moves: _moves,
        secondsElapsed: _secondsElapsed,
      ),
    );
  }

  void _undoMove() {
    if (_history.isEmpty) return;
    final snap = _history.removeLast();
    setState(() {
      _tableau = snap.tableau;
      _foundations = snap.foundations;
      _stock = snap.stock;
      _waste = snap.waste;
      _moves = snap.moves;
      _secondsElapsed = snap.secondsElapsed;
      _selectedTableau = null;
      _wasteSelected = false;
    });
  }

  void _drawFromStock() {
    _pushSnapshot();
    setState(() {
      _selectedTableau = null;
      _wasteSelected = false;
      if (_stock.isNotEmpty) {
        final card = _stock.removeLast()..faceUp = true;
        _waste.add(card);
        _moves++;
      } else if (_waste.isNotEmpty) {
        _stock = _waste.reversed.map((c) => c..faceUp = false).toList();
        _waste.clear();
        _moves++;
      } else {
        _history.removeLast();
      }
    });
  }

  bool _canPlaceOnTableau(FreyaCard moving, List<FreyaCard> targetCol) {
    if (targetCol.isEmpty) return moving.rank == 13;
    final top = targetCol.last;
    return top.faceUp &&
        top.isRed != moving.isRed &&
        top.rank == moving.rank + 1;
  }

  bool _canPlaceOnFoundation(FreyaCard moving, List<FreyaCard> pile) {
    if (pile.isEmpty) return moving.rank == 1;
    final top = pile.last;
    return top.suit == moving.suit && moving.rank == top.rank + 1;
  }

  void _onTapWaste() {
    if (_waste.isEmpty) return;
    setState(() {
      _selectedTableau = null;
      _wasteSelected = !_wasteSelected;
    });
  }

  void _onTapFoundation(int fIndex) {
    final pile = _foundations[fIndex];

    if (_wasteSelected && _waste.isNotEmpty) {
      final card = _waste.last;
      if (_canPlaceOnFoundation(card, pile)) {
        _pushSnapshot();
        setState(() {
          pile.add(_waste.removeLast());
          _wasteSelected = false;
          _moves++;
        });
      }
      return;
    }

    if (_selectedTableau != null) {
      final (colIdx, cardIdx) = _selectedTableau!;
      final col = _tableau[colIdx];
      if (cardIdx == col.length - 1 && _canPlaceOnFoundation(col.last, pile)) {
        _pushSnapshot();
        setState(() {
          pile.add(col.removeLast());
          if (col.isNotEmpty) col.last.faceUp = true;
          _selectedTableau = null;
          _moves++;
        });
      }
    }
  }

  void _onTapTableau(int colIdx, int cardIdx) {
    final col = _tableau[colIdx];

    if (_wasteSelected && _waste.isNotEmpty) {
      final card = _waste.last;
      if (_canPlaceOnTableau(card, col)) {
        _pushSnapshot();
        setState(() {
          col.add(_waste.removeLast());
          _wasteSelected = false;
          _moves++;
        });
      }
      return;
    }

    if (_selectedTableau != null) {
      final (fromColIdx, fromCardIdx) = _selectedTableau!;
      if (fromColIdx == colIdx) {
        setState(() => _selectedTableau = null);
        return;
      }
      final movingStack = _tableau[fromColIdx].sublist(fromCardIdx);
      if (movingStack.isNotEmpty && _canPlaceOnTableau(movingStack.first, col)) {
        _pushSnapshot();
        setState(() {
          col.addAll(movingStack);
          _tableau[fromColIdx]
              .removeRange(fromCardIdx, _tableau[fromColIdx].length);
          if (_tableau[fromColIdx].isNotEmpty) {
            _tableau[fromColIdx].last.faceUp = true;
          }
          _selectedTableau = null;
          _moves++;
        });
        return;
      }
    }

    if (col.isEmpty) return;
    final tapped = col[cardIdx];
    if (!tapped.faceUp && cardIdx == col.length - 1) {
      _pushSnapshot();
      setState(() {
        tapped.faceUp = true;
        _selectedTableau = null;
        _moves++;
      });
      return;
    }

    if (tapped.faceUp) {
      setState(() {
        _wasteSelected = false;
        _selectedTableau =
            (_selectedTableau?.$1 == colIdx && _selectedTableau?.$2 == cardIdx)
                ? null
                : (colIdx, cardIdx);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const crimson = Color(0xFF9E1B24);
    const ink = Color(0xFF1A1817);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
            child: Row(
              children: [
                Text(
                  'Solitario Freya',
                  style: GoogleFonts.grandHotel(
                    fontSize: 36,
                    color: ink,
                    height: 1.0,
                  ),
                ),
                const Spacer(),
                _StatBadge(
                  icon: Icons.timer_outlined,
                  text: _formattedTime,
                  accent: crimson,
                ),
                const SizedBox(width: 8),
                _StatBadge(
                  icon: Icons.swap_horiz_rounded,
                  text: '$_moves',
                  accent: ink,
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: _drawFromStock,
                      child: _stock.isNotEmpty
                          ? const FreyaCardBack(width: 48, height: 68)
                          : _EmptySlot(
                              width: 48,
                              height: 68,
                              child: const Icon(
                                Icons.refresh_rounded,
                                color: crimson,
                                size: 22,
                              ),
                            ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _onTapWaste,
                      child: _waste.isNotEmpty
                          ? _FaceCard(
                              card: _waste.last,
                              selected: _wasteSelected,
                              width: 48,
                              height: 68,
                            )
                          : const _EmptySlot(width: 48, height: 68),
                    ),
                  ],
                ),
                Row(
                  children: List.generate(4, (i) {
                    final pile = _foundations[i];
                    return Padding(
                      padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
                      child: GestureDetector(
                        onTap: () => _onTapFoundation(i),
                        child: pile.isNotEmpty
                            ? _FaceCard(
                                card: pile.last,
                                width: 44,
                                height: 64,
                              )
                            : const _EmptySlot(
                                width: 44,
                                height: 64,
                                child: Text(
                                  'A',
                                  style: TextStyle(
                                    color: Color(0xFFB5A9A2),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(7, (colIdx) {
                  final col = _tableau[colIdx];
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.5),
                      child: GestureDetector(
                        onTap: () {
                          if (col.isEmpty) _onTapTableau(colIdx, 0);
                        },
                        child: col.isEmpty
                            ? const _EmptySlot(width: double.infinity, height: 68)
                            : SizedBox(
                                height: 68 + (col.length - 1) * 22.0,
                                child: Stack(
                                  children: List.generate(col.length, (cIdx) {
                                    final card = col[cIdx];
                                    final isSelected =
                                        _selectedTableau?.$1 == colIdx &&
                                            cIdx >= _selectedTableau!.$2;
                                    return Positioned(
                                      top: cIdx * 22.0,
                                      left: 0,
                                      right: 0,
                                      child: GestureDetector(
                                        onTap: () => _onTapTableau(colIdx, cIdx),
                                        child: card.faceUp
                                            ? _FaceCard(
                                                card: card,
                                                selected: isSelected,
                                                width: double.infinity,
                                                height: 68,
                                              )
                                            : const FreyaCardBack(
                                                width: double.infinity,
                                                height: 68,
                                              ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
            color: const Color(0xFFFBF8F5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: _history.isEmpty ? null : _undoMove,
                  icon: const Icon(Icons.undo_rounded, size: 18),
                  label: Text('Devolver (${_history.length})'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: crimson,
                    disabledBackgroundColor: const Color(0xFFE5DBD4),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 11,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: _newGame,
                  icon: const Icon(Icons.replay_rounded, size: 18),
                  label: const Text('Nueva partida'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: crimson,
                    side: const BorderSide(color: crimson),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color accent;

  const _StatBadge({
    required this.icon,
    required this.text,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEDE4DC)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: accent),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _FaceCard extends StatelessWidget {
  final FreyaCard card;
  final bool selected;
  final double width;
  final double height;

  const _FaceCard({
    required this.card,
    this.selected = false,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    const crimson = Color(0xFF9E1B24);
    const blackSuit = Color(0xFF1A1817);
    final color = card.isRed ? crimson : blackSuit;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: selected ? crimson : const Color(0xFFD9CEC5),
          width: selected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: selected
                ? crimson.withValues(alpha: 0.25)
                : const Color(0x14000000),
            blurRadius: selected ? 8 : 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                card.rankLabel,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              Text(
                card.suitSymbol,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  height: 1,
                ),
              ),
            ],
          ),
          Center(
            child: Text(
              card.suitSymbol,
              style: TextStyle(
                color: color,
                fontSize: 17,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  final double width;
  final double height;
  final Widget? child;

  const _EmptySlot({
    required this.width,
    required this.height,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFF3ECE6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2D6CD)),
      ),
      child: Center(child: child),
    );
  }
}