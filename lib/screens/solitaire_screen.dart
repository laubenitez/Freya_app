// lib/screens/solitaire_screen.dart
import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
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

  String get id => '${suit.name}-$rank';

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

  FreyaCard copy() => FreyaCard(suit: suit, rank: rank, faceUp: faceUp);
}

class _GameSnapshot {
  final List<List<FreyaCard>> tableau;
  final List<List<FreyaCard>> foundations;
  final List<FreyaCard> stock;
  final List<FreyaCard> waste;
  final int moves;
  final int score;
  final int secondsElapsed;

  _GameSnapshot({
    required this.tableau,
    required this.foundations,
    required this.stock,
    required this.waste,
    required this.moves,
    required this.score,
    required this.secondsElapsed,
  });
}

/// Información de la carta (o pila de cartas) que se está moviendo.
/// - fromCol != null        → viene de una columna
/// - fromFoundation != null → viene de una base (arriba a la derecha)
/// - ambos null             → viene del descarte
class _DragData {
  final int? fromCol;
  final int? fromFoundation;
  final int cardIdx;
  final FreyaCard card;

  const _DragData({
    this.fromCol,
    this.fromFoundation,
    required this.cardIdx,
    required this.card,
  });

  bool get fromWaste => fromCol == null && fromFoundation == null;
}

class SolitaireScreen extends StatefulWidget {
  const SolitaireScreen({super.key});

  @override
  State<SolitaireScreen> createState() => _SolitaireScreenState();
}

class _SolitaireScreenState extends State<SolitaireScreen> {
  // ---------------------------------------------------------------------------
  // Puntaje (ajusta estos valores a tu gusto)
  // ---------------------------------------------------------------------------
  static const _ptsWasteToTableau = 5;
  static const _ptsToFoundation = 10;
  static const _ptsRevealCard = 5;
  static const _ptsFoundationToTableau = -15;
  static const _ptsRecycleStock = -20;

  List<List<FreyaCard>> _tableau = List.generate(7, (_) => []);
  List<List<FreyaCard>> _foundations = List.generate(4, (_) => []);
  List<FreyaCard> _stock = [];
  List<FreyaCard> _waste = [];
  final List<_GameSnapshot> _history = [];

  Timer? _timer;
  Timer? _autoTimer;
  int _secondsElapsed = 0;
  int _moves = 0;
  int _score = 0;
  (int col, int cardIdx)? _selectedTableau;
  bool _wasteSelected = false;
  int? _selectedFoundation;
  _DragData? _dragging;
  bool _autoCompleting = false;
  bool _won = false;
  bool _noMovesShown = false;

  bool get _locked => _autoCompleting || _won;

  @override
  void initState() {
    super.initState();
    _newGame();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _won) return;
      setState(() => _secondsElapsed++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _autoTimer?.cancel();
    super.dispose();
  }

  String get _formattedTime {
    final mins = (_secondsElapsed ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsElapsed % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _addScore(int delta) => _score = max(0, _score + delta);

  void _clearSelection() {
    _selectedTableau = null;
    _wasteSelected = false;
    _selectedFoundation = null;
  }

  void _newGame() {
    _autoTimer?.cancel();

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
      _score = 0;
      _secondsElapsed = 0;
      _clearSelection();
      _dragging = null;
      _autoCompleting = false;
      _won = false;
      _noMovesShown = false;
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
        score: _score,
        secondsElapsed: _secondsElapsed,
      ),
    );
  }

  void _undoMove() {
    if (_history.isEmpty || _locked) return;
    final snap = _history.removeLast();
    setState(() {
      _tableau = snap.tableau;
      _foundations = snap.foundations;
      _stock = snap.stock;
      _waste = snap.waste;
      _moves = snap.moves;
      _score = snap.score;
      _secondsElapsed = snap.secondsElapsed;
      _clearSelection();
      _dragging = null;
      _noMovesShown = false; // si vuelve a quedarse sin jugadas, avisa otra vez
    });
  }

  void _drawFromStock() {
    if (_locked || (_stock.isEmpty && _waste.isEmpty)) return;
    _pushSnapshot();
    setState(() {
      _clearSelection();
      if (_stock.isNotEmpty) {
        final card = _stock.removeLast()..faceUp = true;
        _waste.add(card);
      } else {
        _stock = _waste.reversed.map((c) => c..faceUp = false).toList();
        _waste.clear();
        _addScore(_ptsRecycleStock);
      }
      _moves++;
    });
    _checkProgress();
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

  bool _fitsAnyFoundation(FreyaCard card) =>
      _foundations.any((f) => _canPlaceOnFoundation(card, f));

  // ---------------------------------------------------------------------------
  // Movimientos (los usan tanto el toque como el arrastre)
  // ---------------------------------------------------------------------------

  List<FreyaCard> _sourceOf(_DragData data) {
    if (data.fromFoundation != null) return _foundations[data.fromFoundation!];
    if (data.fromCol != null) return _tableau[data.fromCol!];
    return _waste;
  }

  bool _canMove(_DragData data, {int? toCol, int? toFoundation}) {
    if (_locked) return false;
    final source = _sourceOf(data);
    // Protege contra cambios ocurridos mientras se arrastraba.
    if (data.cardIdx < 0 ||
        data.cardIdx >= source.length ||
        !identical(source[data.cardIdx], data.card) ||
        !data.card.faceUp) {
      return false;
    }
    final isTop = data.cardIdx == source.length - 1;

    if (toFoundation != null) {
      // De una base a otra base no tiene sentido.
      return data.fromFoundation == null &&
          isTop &&
          _canPlaceOnFoundation(data.card, _foundations[toFoundation]);
    }

    // Desde una base solo se baja la carta de encima.
    if (data.fromFoundation != null && !isTop) return false;

    return data.fromCol != toCol &&
        _canPlaceOnTableau(data.card, _tableau[toCol!]);
  }

  bool _tryMove(_DragData data, {int? toCol, int? toFoundation}) {
    if (!_canMove(data, toCol: toCol, toFoundation: toFoundation)) {
      return false;
    }
    _pushSnapshot();
    setState(() {
      final source = _sourceOf(data);
      final target = toFoundation != null
          ? _foundations[toFoundation]
          : _tableau[toCol!];
      target.addAll(source.sublist(data.cardIdx));
      source.removeRange(data.cardIdx, source.length);

      // Puntos según el tipo de jugada
      if (toFoundation != null) {
        _addScore(_ptsToFoundation);
      } else if (data.fromWaste) {
        _addScore(_ptsWasteToTableau);
      } else if (data.fromFoundation != null) {
        _addScore(_ptsFoundationToTableau);
      }

      // Voltear la carta que queda descubierta en la columna
      if (data.fromCol != null && source.isNotEmpty && !source.last.faceUp) {
        source.last.faceUp = true;
        _addScore(_ptsRevealCard);
      }

      _clearSelection();
      _dragging = null;
      _moves++;
    });
    _checkProgress();
    return true;
  }

  _DragData? get _currentSelection {
    if (_wasteSelected && _waste.isNotEmpty) {
      return _DragData(cardIdx: _waste.length - 1, card: _waste.last);
    }
    if (_selectedFoundation != null) {
      final f = _selectedFoundation!;
      final pile = _foundations[f];
      if (pile.isNotEmpty) {
        return _DragData(
          fromFoundation: f,
          cardIdx: pile.length - 1,
          card: pile.last,
        );
      }
    }
    if (_selectedTableau != null) {
      final (colIdx, cardIdx) = _selectedTableau!;
      if (cardIdx < _tableau[colIdx].length) {
        return _DragData(
          fromCol: colIdx,
          cardIdx: cardIdx,
          card: _tableau[colIdx][cardIdx],
        );
      }
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // ¿Quedan jugadas útiles?
  // ---------------------------------------------------------------------------

  /// Revisa si queda al menos una jugada que haga avanzar la partida.
  /// No cuenta bajar cartas de las bases ni mover pilas de un lado a otro
  /// sin destapar nada, porque eso no cambia la situación.
  bool _hasUsefulMove() {
    // 1) Mazo + descarte: robando una a una, todas las cartas acaban saliendo.
    for (final card in [..._stock, ..._waste]) {
      if (_fitsAnyFoundation(card)) return true;
      if (_tableau.any((col) => _canPlaceOnTableau(card, col))) return true;
    }

    // 2) Columnas
    for (int c = 0; c < 7; c++) {
      final col = _tableau[c];
      if (col.isEmpty) continue;

      if (!col.last.faceUp) return true; // hay una carta por voltear
      if (_fitsAnyFoundation(col.last)) return true;

      for (int i = 0; i < col.length; i++) {
        final card = col[i];
        if (!card.faceUp) continue;

        // Solo vale la pena moverla si destapa o libera algo.
        final usefulToMove = i == 0
            ? card.rank != 13 // libera la columna (un rey ahí ya está bien)
            : !col[i - 1].faceUp || _fitsAnyFoundation(col[i - 1]);
        if (!usefulToMove) continue;

        for (int t = 0; t < 7; t++) {
          if (t != c && _canPlaceOnTableau(card, _tableau[t])) return true;
        }
      }
    }
    return false;
  }

  void _checkNoMoves() {
    if (_won || _autoCompleting || _noMovesShown) return;
    if (_hasUsefulMove()) return;
    _noMovesShown = true;
    _showNoMovesDialog();
  }

  void _showNoMovesDialog() {
    const crimson = Color(0xFF9E1B24);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFFBF8F5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: Color(0xFFEDE4DC)),
        ),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 4),
        title: const Column(
          children: [
            Icon(Icons.style_rounded, color: crimson, size: 40),
            SizedBox(height: 6),
            Text(
              'Sin movimientos',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Grand Hotel',
                fontSize: 38,
                color: crimson,
                height: 1.1,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Ya no quedan jugadas disponibles. Puedes deshacer tu última '
              'jugada o empezar una partida nueva.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF5D534E), height: 1.4),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFEDE4DC)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star_rounded,
                      size: 18, color: Color(0xFFC9A45C)),
                  const SizedBox(width: 6),
                  Text(
                    '$_score puntos',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1817),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        actions: [
          if (_history.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _undoMove();
              },
              icon: const Icon(Icons.undo_rounded, size: 18),
              label: const Text('Deshacer'),
              style: OutlinedButton.styleFrom(
                foregroundColor: crimson,
                side: const BorderSide(color: crimson),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
            ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _newGame();
            },
            icon: const Icon(Icons.replay_rounded, size: 18),
            label: const Text('Nueva partida'),
            style: ElevatedButton.styleFrom(
              backgroundColor: crimson,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Autocompletado y victoria
  // ---------------------------------------------------------------------------

  void _checkProgress() {
    if (_won) return;
    if (_foundations.every((f) => f.length == 13)) {
      _declareWin();
      return;
    }
    // Sin cartas boca abajo en las columnas, la partida ya está resuelta.
    final allRevealed = _tableau.every((col) => col.every((c) => c.faceUp));
    if (allRevealed && !_autoCompleting) {
      _startAutoComplete();
      return;
    }
    _checkNoMoves();
  }

  void _declareWin() {
    _autoTimer?.cancel();
    setState(() {
      _autoCompleting = false;
      _won = true;
      _clearSelection();
      _dragging = null;
    });
    _showWinDialog();
  }

  /// Se abre sobre el navegador raíz para tapar toda la pantalla,
  /// incluidas la barra de estado y la barra de navegación inferior.
  void _showWinDialog() {
    showGeneralDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      pageBuilder: (dialogContext, _, __) => PopScope(
        canPop: false, // el botón "atrás" no la cierra
        child: _WinOverlay(
          time: _formattedTime,
          moves: _moves,
          score: _score,
          onNewGame: () {
            Navigator.of(dialogContext).pop();
            _newGame();
          },
        ),
      ),
    );
  }

  void _startAutoComplete() {
    setState(() {
      _autoCompleting = true;
      _clearSelection();
      _dragging = null;
    });
    _autoTimer = Timer.periodic(const Duration(milliseconds: 110), (timer) {
      if (!mounted) return;
      final moved = _autoStep();
      if (_foundations.every((f) => f.length == 13)) {
        _declareWin();
      } else if (!moved) {
        timer.cancel();
        setState(() => _autoCompleting = false);
        _checkNoMoves();
      }
    });
  }

  /// Sube una carta a las bases. Revisa columnas, descarte y mazo.
  bool _autoStep() {
    for (final pile in _foundations) {
      for (final source in [..._tableau, _waste, _stock]) {
        final isDeck = identical(source, _waste) || identical(source, _stock);
        for (int i = source.length - 1; i >= 0; i--) {
          if (_canPlaceOnFoundation(source[i], pile)) {
            setState(() {
              pile.add(source.removeAt(i)..faceUp = true);
              _moves++;
              _addScore(_ptsToFoundation);
            });
            return true;
          }
          // En las columnas solo se puede tomar la última carta.
          if (!isDeck) break;
        }
      }
    }
    return false;
  }

  // ---------------------------------------------------------------------------
  // Toques
  // ---------------------------------------------------------------------------

  void _onTapWaste() {
    if (_locked || _waste.isEmpty) return;
    setState(() {
      final wasSelected = _wasteSelected;
      _clearSelection();
      _wasteSelected = !wasSelected;
    });
  }

  void _onTapFoundation(int fIndex) {
    if (_locked) return;
    final selection = _currentSelection;

    if (selection != null) {
      // Tocar otra vez la misma base la deselecciona.
      if (selection.fromFoundation == fIndex) {
        setState(_clearSelection);
        return;
      }
      if (_tryMove(selection, toFoundation: fIndex)) return;
    }

    // Seleccionar la carta de encima de la base para bajarla a una columna.
    if (_foundations[fIndex].isEmpty) return;
    setState(() {
      _clearSelection();
      _selectedFoundation = fIndex;
    });
  }

  void _onTapTableau(int colIdx, int cardIdx) {
    if (_locked) return;
    final col = _tableau[colIdx];
    final selection = _currentSelection;

    // Carta seleccionada en el descarte o en una base → intentar ponerla aquí.
    if ((_wasteSelected || _selectedFoundation != null) && selection != null) {
      _tryMove(selection, toCol: colIdx);
      return;
    }

    if (selection != null) {
      if (selection.fromCol == colIdx) {
        setState(() => _selectedTableau = null);
        return;
      }
      if (_tryMove(selection, toCol: colIdx)) return;
    }

    if (col.isEmpty) return;
    final tapped = col[cardIdx];
    if (!tapped.faceUp && cardIdx == col.length - 1) {
      _pushSnapshot();
      setState(() {
        tapped.faceUp = true;
        _selectedTableau = null;
        _moves++;
        _addScore(_ptsRevealCard);
      });
      _checkProgress();
      return;
    }

    if (tapped.faceUp) {
      setState(() {
        final same =
            _selectedTableau?.$1 == colIdx && _selectedTableau?.$2 == cardIdx;
        _clearSelection();
        _selectedTableau = same ? null : (colIdx, cardIdx);
      });
    }
  }

  // ---------------------------------------------------------------------------
  // Interfaz
  // ---------------------------------------------------------------------------

  void _endDrag() {
    if (mounted) setState(() => _dragging = null);
  }

  Widget _buildWaste() {
    if (_waste.isEmpty) return const _EmptySlot(width: 48, height: 68);

    final card = _waste.last;
    final face = _FaceCard(
      card: card,
      selected: _wasteSelected,
      width: 48,
      height: 68,
    );

    return Draggable<_DragData>(
      key: ValueKey('waste-${card.id}'),
      data: _DragData(cardIdx: _waste.length - 1, card: card),
      maxSimultaneousDrags: _locked ? 0 : 1,
      onDragStarted: () => setState(_clearSelection),
      feedback: Material(
        color: Colors.transparent,
        child: _FaceCard(card: card, selected: true, width: 48, height: 68),
      ),
      childWhenDragging: _waste.length > 1
          ? _FaceCard(card: _waste[_waste.length - 2], width: 48, height: 68)
          : const _EmptySlot(width: 48, height: 68),
      child: GestureDetector(onTap: _onTapWaste, child: face),
    );
  }

  Widget _buildFoundation(int i) {
    final pile = _foundations[i];
    return DragTarget<_DragData>(
      onWillAcceptWithDetails: (d) => _canMove(d.data, toFoundation: i),
      onAcceptWithDetails: (d) => _tryMove(d.data, toFoundation: i),
      builder: (context, candidates, rejected) {
        final hover = candidates.isNotEmpty;
        final emptySlot = _EmptySlot(
          width: 44,
          height: 64,
          highlighted: hover,
          child: const Text(
            'A',
            style: TextStyle(
              color: Color(0xFFB5A9A2),
              fontWeight: FontWeight.w700,
            ),
          ),
        );

        if (pile.isEmpty) {
          return GestureDetector(
            onTap: () => _onTapFoundation(i),
            child: emptySlot,
          );
        }

        // La carta de encima de la base se puede arrastrar a una columna.
        final card = pile.last;
        return Draggable<_DragData>(
          key: ValueKey('foundation-$i-${card.id}'),
          data: _DragData(
            fromFoundation: i,
            cardIdx: pile.length - 1,
            card: card,
          ),
          maxSimultaneousDrags: _locked ? 0 : 1,
          onDragStarted: () => setState(_clearSelection),
          feedback: Material(
            color: Colors.transparent,
            child: _FaceCard(card: card, selected: true, width: 44, height: 64),
          ),
          childWhenDragging: pile.length > 1
              ? _FaceCard(card: pile[pile.length - 2], width: 44, height: 64)
              : emptySlot,
          child: GestureDetector(
            onTap: () => _onTapFoundation(i),
            child: _FaceCard(
              card: card,
              selected: hover || _selectedFoundation == i,
              width: 44,
              height: 64,
            ),
          ),
        );
      },
    );
  }

  Widget _buildTableauCard(int colIdx, int cIdx, double width) {
    final col = _tableau[colIdx];
    final card = col[cIdx];

    if (!card.faceUp) {
      return GestureDetector(
        onTap: () => _onTapTableau(colIdx, cIdx),
        child: FreyaCardBack(width: width, height: 68),
      );
    }

    final isSelected =
        _selectedTableau?.$1 == colIdx && cIdx >= _selectedTableau!.$2;
    final isHidden =
        _dragging?.fromCol == colIdx && cIdx >= _dragging!.cardIdx;
    final data = _DragData(fromCol: colIdx, cardIdx: cIdx, card: card);
    final stack = col.sublist(cIdx);

    return Draggable<_DragData>(
      data: data,
      maxSimultaneousDrags: _locked ? 0 : 1,
      onDragStarted: () => setState(() {
        _clearSelection();
        _dragging = data;
      }),
      onDragCompleted: _endDrag,
      onDraggableCanceled: (_, __) => _endDrag(),
      // La carta arrastrada lleva consigo todas las que tiene encima.
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: width,
          height: 68 + (stack.length - 1) * 22.0,
          child: Stack(
            children: [
              for (int i = 0; i < stack.length; i++)
                Positioned(
                  top: i * 22.0,
                  child: _FaceCard(
                    card: stack[i],
                    selected: true,
                    width: width,
                    height: 68,
                  ),
                ),
            ],
          ),
        ),
      ),
      child: Opacity(
        opacity: isHidden ? 0 : 1,
        child: GestureDetector(
          onTap: () => _onTapTableau(colIdx, cIdx),
          child: _FaceCard(
            card: card,
            selected: isSelected,
            width: width,
            height: 68,
          ),
        ),
      ),
    );
  }

  Widget _buildColumn(int colIdx) {
    final col = _tableau[colIdx];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return DragTarget<_DragData>(
          onWillAcceptWithDetails: (d) => _canMove(d.data, toCol: colIdx),
          onAcceptWithDetails: (d) => _tryMove(d.data, toCol: colIdx),
          builder: (context, candidates, rejected) {
            final hover = candidates.isNotEmpty;
            return Align(
              alignment: Alignment.topCenter,
              child: col.isEmpty
                  ? GestureDetector(
                      onTap: () => _onTapTableau(colIdx, 0),
                      child: _EmptySlot(
                        width: width,
                        height: 68,
                        highlighted: hover,
                      ),
                    )
                  : SizedBox(
                      width: width,
                      height: 68 + (col.length - 1) * 22.0,
                      child: Stack(
                        children: [
                          for (int i = 0; i < col.length; i++)
                            Positioned(
                              key: ValueKey(col[i].id),
                              top: i * 22.0,
                              left: 0,
                              right: 0,
                              child: _buildTableauCard(colIdx, i, width),
                            ),
                        ],
                      ),
                    ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const crimson = Color(0xFF9E1B24);
    const ink = Color(0xFF1A1817);

    return SafeArea(
      child: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Center(
                      child: Text(
                        'Freya',
                        style: TextStyle(
                          fontFamily: 'Grand Hotel',
                          fontSize: 36,
                          color: Color(0xFF9E1B24),
                          height: 1.0,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _StatBadge(
                        icon: Icons.timer_outlined,
                        text: _formattedTime,
                        accent: crimson,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: _StatBadge(
                        icon: Icons.star_rounded,
                        text: '$_score',
                        accent: ink,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: _drawFromStock,
                          child: _stock.isNotEmpty
                              ? const FreyaCardBack(width: 48, height: 68)
                              : const _EmptySlot(
                                  width: 48,
                                  height: 68,
                                  child: Icon(
                                    Icons.refresh_rounded,
                                    color: crimson,
                                    size: 22,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 8),
                        _buildWaste(),
                      ],
                    ),
                    Row(
                      children: List.generate(4, (i) {
                        return Padding(
                          padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
                          child: _buildFoundation(i),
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: List.generate(7, (colIdx) {
                      return Expanded(
                        child: Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 2.5),
                          child: _buildColumn(colIdx),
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
                      onPressed:
                          _history.isEmpty || _locked ? null : _undoMove,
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
              _SuitIcon(suit: card.suit, color: color, size: 11),
            ],
          ),
          Center(
            child: _SuitIcon(suit: card.suit, color: color, size: 20),
          ),
          const SizedBox(height: 2),
        ],
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  final double width;
  final double height;
  final bool highlighted;
  final Widget? child;

  const _EmptySlot({
    required this.width,
    required this.height,
    this.highlighted = false,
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
        border: Border.all(
          color: highlighted
              ? const Color(0xFF9E1B24)
              : const Color(0xFFE2D6CD),
          width: highlighted ? 2 : 1,
        ),
      ),
      child: Center(child: child),
    );
  }
}

// -----------------------------------------------------------------------------
// Iconos de los palos (dibujados, no dependen de la fuente de emojis)
// -----------------------------------------------------------------------------

class _SuitIcon extends StatelessWidget {
  final Suit suit;
  final Color color;
  final double size;

  const _SuitIcon({
    required this.suit,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SuitPainter(suit, color),
    );
  }
}

void _paintSuit(Canvas canvas, Suit suit, Color color, double size) {
  final paint = Paint()
    ..color = color
    ..isAntiAlias = true;

  canvas.save();
  canvas.scale(size);

  final stem = Path()
    ..moveTo(0.5, 0.58)
    ..quadraticBezierTo(0.52, 0.86, 0.68, 0.98)
    ..lineTo(0.32, 0.98)
    ..quadraticBezierTo(0.48, 0.86, 0.5, 0.58)
    ..close();

  switch (suit) {
    case Suit.hearts:
      canvas.drawPath(
        Path()
          ..moveTo(0.5, 0.95)
          ..cubicTo(0.12, 0.68, 0.01, 0.50, 0.01, 0.30)
          ..cubicTo(0.01, 0.02, 0.38, -0.04, 0.5, 0.24)
          ..cubicTo(0.62, -0.04, 0.99, 0.02, 0.99, 0.30)
          ..cubicTo(0.99, 0.50, 0.88, 0.68, 0.5, 0.95)
          ..close(),
        paint,
      );
    case Suit.diamonds:
      canvas.drawPath(
        Path()
          ..moveTo(0.5, 0.01)
          ..quadraticBezierTo(0.66, 0.28, 0.89, 0.5)
          ..quadraticBezierTo(0.66, 0.72, 0.5, 0.99)
          ..quadraticBezierTo(0.34, 0.72, 0.11, 0.5)
          ..quadraticBezierTo(0.34, 0.28, 0.5, 0.01)
          ..close(),
        paint,
      );
    case Suit.clubs:
      canvas.drawCircle(const Offset(0.5, 0.24), 0.22, paint);
      canvas.drawCircle(const Offset(0.24, 0.58), 0.22, paint);
      canvas.drawCircle(const Offset(0.76, 0.58), 0.22, paint);
      canvas.drawCircle(const Offset(0.5, 0.52), 0.13, paint);
      canvas.drawPath(stem, paint);
    case Suit.spades:
      canvas.drawPath(
        Path()
          ..moveTo(0.5, 0.01)
          ..cubicTo(0.62, 0.20, 0.98, 0.36, 0.98, 0.60)
          ..cubicTo(0.98, 0.86, 0.64, 0.88, 0.5, 0.64)
          ..cubicTo(0.36, 0.88, 0.02, 0.86, 0.02, 0.60)
          ..cubicTo(0.02, 0.36, 0.38, 0.20, 0.5, 0.01)
          ..close(),
        paint,
      );
      canvas.drawPath(stem, paint);
  }

  canvas.restore();
}

class _SuitPainter extends CustomPainter {
  final Suit suit;
  final Color color;

  _SuitPainter(this.suit, this.color);

  @override
  void paint(Canvas canvas, Size size) =>
      _paintSuit(canvas, suit, color, size.width);

  @override
  bool shouldRepaint(_SuitPainter old) =>
      old.suit != suit || old.color != color;
}

// -----------------------------------------------------------------------------
// Animación de victoria
// -----------------------------------------------------------------------------

class _WinOverlay extends StatefulWidget {
  final String time;
  final int moves;
  final int score;
  final VoidCallback onNewGame;

  const _WinOverlay({
    required this.time,
    required this.moves,
    required this.score,
    required this.onNewGame,
  });

  @override
  State<_WinOverlay> createState() => _WinOverlayState();
}

class _WinOverlayState extends State<_WinOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _entry;
  late final AnimationController _rain;
  final AudioPlayer _player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _entry = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
    _rain = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _playVictory();
  }

  Future<void> _playVictory() async {
    try {
      await _player.play(AssetSource('sounds/victory.wav'));
    } catch (e) {
      // Si el audio falla, la victoria se muestra igual.
      debugPrint('No se pudo reproducir el sonido: $e');
    }
  }

  @override
  void dispose() {
    _entry.dispose();
    _rain.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _entry,
        curve: const Interval(0, 0.35),
      ),
      child: Material(
        color: const Color(0xE61A1817),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _SuitRainPainter(_rain)),
            ),
            SafeArea(
              child: Center(
                child: ScaleTransition(
                  scale: CurvedAnimation(
                    parent: _entry,
                    curve: Curves.elasticOut,
                  ),
                  child: _WinCard(
                    time: widget.time,
                    moves: widget.moves,
                    score: widget.score,
                    onNewGame: widget.onNewGame,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WinCard extends StatelessWidget {
  final String time;
  final int moves;
  final int score;
  final VoidCallback onNewGame;

  const _WinCard({
    required this.time,
    required this.moves,
    required this.score,
    required this.onNewGame,
  });

  static const _crimson = Color(0xFF9E1B24);
  static const _gold = Color(0xFFC9A45C);
  static const _ink = Color(0xFF1A1817);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        // Marco exterior dorado
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFFFBF8F5),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: _gold.withValues(alpha: 0.45),
                blurRadius: 36,
                spreadRadius: 2,
              ),
            ],
          ),
          // Filete interior
          child: Container(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: _gold, width: 1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Medallón con trofeo
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFC4313C), Color(0xFF7A121A)],
                    ),
                    border: Border.all(color: _gold, width: 3),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: Color(0xFFFFE7AE),
                    size: 46,
                  ),
                ),
                const SizedBox(height: 14),
                const FittedBox(
                  child: Text(
                    'You Win!',
                    style: TextStyle(
                      fontFamily: 'Grand Hotel',
                      color: _crimson,
                      fontSize: 58,
                      height: 1.1,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _SuitIcon(suit: Suit.spades, color: _ink, size: 14),
                    SizedBox(width: 12),
                    _SuitIcon(suit: Suit.hearts, color: _crimson, size: 14),
                    SizedBox(width: 12),
                    _SuitIcon(suit: Suit.clubs, color: _ink, size: 14),
                    SizedBox(width: 12),
                    _SuitIcon(suit: Suit.diamonds, color: _crimson, size: 14),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _stat(Icons.star_rounded, '$score', 'Puntos'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _stat(Icons.timer_outlined, time, 'Tiempo'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _stat(
                        Icons.swap_horiz_rounded,
                        '$moves',
                        'Jugadas',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onNewGame,
                    icon: const Icon(Icons.replay_rounded, size: 18),
                    label: const Text('Nueva partida'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _crimson,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDE4DC)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: _gold),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(
              value,
              style: const TextStyle(
                color: _ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF8A7F78), fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _SuitRainPainter extends CustomPainter {
  final Animation<double> progress;

  _SuitRainPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(7); // semilla fija: trayectorias estables
    for (int i = 0; i < 40; i++) {
      final x = random.nextDouble() * size.width;
      final offset = random.nextDouble();
      final speed = 1 + random.nextInt(2); // entero para un bucle sin saltos
      final side = 12 + random.nextDouble() * 16;
      final t = (progress.value * speed + offset) % 1.0;
      final y = t * (size.height + side * 2) - side;
      final suit = Suit.values[i % 4];
      final color = i % 4 < 2 ? const Color(0xFFD64550) : Colors.white;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(sin((t + offset) * 2 * pi) * 0.6);
      canvas.translate(-side / 2, -side / 2);
      _paintSuit(canvas, suit, color, side);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SuitRainPainter old) => false;
}