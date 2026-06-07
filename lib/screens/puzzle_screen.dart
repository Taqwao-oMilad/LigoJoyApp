import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Puzzle Fun',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Nunito'),
      home: const PuzzleScreen(),
    );
  }
}

class PuzzleScreen extends StatefulWidget {
  const PuzzleScreen({super.key});

  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  // The image to split into a 3×3 grid.
  // Replace with any local asset or network image you like.
  static const String _imageAsset =
      'assets/images/lion_puzzle.jpg';

  static const int _gridSize = 3;
  static const int _totalPieces = _gridSize * _gridSize; // 9

  // Current order of tile indices in the grid (0‥8).
  // Index = grid slot, value = which image piece goes there.
  late List<int> _gridSlots;

  // The one spare piece that lives below the grid.
  // Initially it holds piece index 8 (bottom-right).
  late int _sparePiece;

  int _moves = 0;

  @override
  void initState() {
    super.initState();
    _initPuzzle();
  }

  void _initPuzzle() {
  final pieces = List.generate(_totalPieces, (i) => i);
  pieces.shuffle();
  _gridSlots = List.from(pieces);
  _sparePiece = _gridSlots.removeLast();
  // نخلي آخر خانة فارغة
  _gridSlots.add(-1);
}

  // ── Solved check ──────────────────────────────
 bool get _isSolved {
  for (int i = 0; i < _totalPieces - 1; i++) {
    if (_gridSlots[i] != i) return false;
  }
  return _gridSlots[_totalPieces - 1] == -1;
}
void _showWinDialog() {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: const Text('Congratulations! 🎉'),
      content: Text(
        'You solved the puzzle in $_moves moves!',
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            _resetPuzzle();
          },
          child: const Text('Play Again'),
        ),
      ],
    ),
  );
}
  int get _correctCount {
    int count = 0;
    for (int i = 0; i < _totalPieces; i++) {
      if (_gridSlots[i] == i) count++;
    }
    return count;
  }
  int get _filledStars {
    final c = _correctCount;
    if (c <= 2) return 0;
    if (c <= 4) return 1;
    if (c <= 6) return 2;
    if (c <= 7) return 3;
    return 4;
  }

  // ── Swap a grid slot with the spare ──────────
 void _swapWithSpare(int slotIndex) {
  setState(() {
    _moves++;
    final int pieceInSlot = _gridSlots[slotIndex];
    _gridSlots[slotIndex] = _sparePiece;
    _sparePiece = pieceInSlot;
  });

  if (_isSolved) {
    _showWinDialog();
  }
}

  // ── Place the spare into an empty slot ───────
  void _placeSpareIntoSlot(int slotIndex) {
  if (_gridSlots[slotIndex] != -1) return;

  setState(() {
    _moves++;
    _gridSlots[slotIndex] = _sparePiece;
    _sparePiece = -1;
  });

  if (_isSolved) {
    _showWinDialog();
  }
}

  // ── Pick a piece from a grid slot to become spare ─
  void _pickFromSlot(int slotIndex) {
    if (_gridSlots[slotIndex] == -1) return;
    if (_sparePiece != -1) return; // already have a spare
    setState(() {
      _moves++;
      _sparePiece = _gridSlots[slotIndex];
      _gridSlots[slotIndex] = -1;
    });
  }

  void _resetPuzzle() {
    setState(() {
      _moves = 0;
      _initPuzzle();
    });
  }

  // ── Build a single image tile ─────────────────
 Widget _buildTile(int pieceIndex, double tileSize) {
  final int row = pieceIndex ~/ _gridSize;
  final int col = pieceIndex % _gridSize;

  return ClipRect(
    child: OverflowBox(
      maxWidth: tileSize * _gridSize,
      maxHeight: tileSize * _gridSize,
      alignment: Alignment(
        -1.0 + col * (2 / (_gridSize - 1)),
        -1.0 + row * (2 / (_gridSize - 1)),
      ),
      child: SizedBox(
        width: tileSize * _gridSize,
        height: tileSize * _gridSize,
        child: Image.asset(
          _imageAsset,
          fit: BoxFit.cover,
        ),
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB3D9F7), Color(0xFFE8F4FD)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(),
              const SizedBox(height: 8),
              _buildInstruction(),
              const SizedBox(height: 16),
              _buildPuzzleCard(),
              const SizedBox(height: 20),
              _buildStars(),
              const SizedBox(height: 20),
              _buildResetButton(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ── Top bar ───────────────────────────────────
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ],
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  size: 18, color: Color(0xFF4A90D9)),
            ),
          ),
          const Expanded(
            child: Text(
              'Puzzle Fun',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2D6EA8),
                letterSpacing: 0.5,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.12),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            child: Column(
              children: [
                const Text('Moves',
                    style: TextStyle(fontSize: 10, color: Colors.grey)),
                Text(
                  '$_moves',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF7B5EA7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildInstruction() {// ── Instruction text ──────────────────────────
    return const Text(
      'Drag the pieces\nto complete the picture',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: Color(0xFF3A7BBF),
        height: 1.4,
      ),
    );
  }

  // ── Puzzle card + spare piece ─────────────────
  Widget _buildPuzzleCard() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Square grid
              final double gridSize = constraints.maxWidth < constraints.maxHeight
                  ? constraints.maxWidth
                  : constraints.maxHeight - 90; // leave room for spare
              final double tileSize = gridSize / _gridSize;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ── 3×3 Grid ──
                  SizedBox(
                    width: gridSize,
                    height: gridSize,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: _gridSize,
                        mainAxisSpacing: 3,
                        crossAxisSpacing: 3,
                      ),
                      itemCount: _totalPieces,
                      itemBuilder: (context, slotIndex) {
                        final int piece = _gridSlots[slotIndex];
                        return _buildSlot(slotIndex, piece, tileSize);
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Spare piece area ──
                  _buildSpareArea(tileSize),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSlot(int slotIndex, int piece, double tileSize) {
    final bool isEmpty = piece == -1;

    if (isEmpty) {
      // Empty slot — accept the spare piece on drop
      return DragTarget<int>(
        onWillAcceptWithDetails: (details) => _sparePiece != -1,
        onAcceptWithDetails: (details) => _placeSpareIntoSlot(slotIndex),
        builder: (context, candidateData, rejectedData) {
          return Container(
            decoration: BoxDecoration(
              color: candidateData.isNotEmpty
                  ? Colors.lightBlue.shade100
                  : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: candidateData.isNotEmpty
                    ? Colors.blue.shade300
                    : Colors.grey.shade300,
                width: 1.5,
              ),
            ),
          );
        },
      );
    }

    // Filled slot — draggable piece
    final bool isCorrect = piece == slotIndex;

    return Draggable<int>(
      data: piece,
      feedback: _tileFeedback(piece, tileSize),
      childWhenDragging: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      onDragStarted: () => _pickFromSlot(slotIndex),
      child: DragTarget<int>(
        onWillAcceptWithDetails: (_) => _sparePiece != -1,
        onAcceptWithDetails: (_) => _swapWithSpare(slotIndex),
        builder: (context, candidateData, _) {
          return GestureDetector(
            onTap: () {
              // Simple tap to pick / place
              if (_sparePiece == -1) {
                _pickFromSlot(slotIndex);
              } else {
                _swapWithSpare(slotIndex);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isCorrect
                      ? Colors.green.shade400
                      : candidateData.isNotEmpty
                          ? Colors.blue.shade300
                          : Colors.transparent,
                  width: isCorrect ? 2 : 1.5,
                ),
                boxShadow: isCorrect
                    ? [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.3),
                          blurRadius: 6,
                        )
                      ]
                    : null,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: _buildTile(piece, tileSize),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _tileFeedback(int piece, double tileSize) {
    return SizedBox(
      width: tileSize,
      height: tileSize,
      child: Opacity(
        opacity: 0.85,
        child: Material(
          elevation: 12,
          borderRadius: BorderRadius.circular(10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: _buildTile(piece, tileSize),
          ),
        ),
      ),
    );
  }

  Widget _buildSpareArea(double tileSize) {
    final double spareTileSize = tileSize * 0.95;

    if (_sparePiece == -1) {
      // No spare — show placeholder
      return SizedBox(
        width: spareTileSize,
        height: spareTileSize,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: Colors.grey.shade300, width: 1.5),
          ),
          child: Icon(Icons.add_photo_alternate_outlined,
              color: Colors.grey.shade400, size: 28),
        ),
      );
    }

    return Draggable<int>(
      data: _sparePiece,
      feedback: _tileFeedback(_sparePiece, spareTileSize),
      childWhenDragging: SizedBox(
        width: spareTileSize,
        height: spareTileSize,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      child: SizedBox(
        width: spareTileSize,
        height: spareTileSize,
        child: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _buildTile(_sparePiece, spareTileSize),
          ),
        ),
      ),
    );
  }

  // ── Stars row ─────────────────────────────────
  Widget _buildStars() {
    final int filled = _filledStars;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (i) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Icon(
            i < filled ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 36,
            color: i < filled ? const Color(0xFFFFD700) : Colors.grey.shade300,
          ),
        );
      }),
    );
  }

  // ── Reset button ──────────────────────────────
  Widget _buildResetButton() {
    return GestureDetector(
      onTap: _resetPuzzle,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF56B4E9), Color(0xFF4A90D9)],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: const Text(
          '🔄  Reset Puzzle',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
