
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ─── Data ───────────────────────────────────────────────
const _kWords = ['Red','Blue','Yellow','Green','Pink','Orange','Purple','black'];
const _kHearts = 3;
const _kWinTarget = 8;

// ─── Screen ─────────────────────────────────────────────
class BalloonsScreen extends StatefulWidget {
  const BalloonsScreen({super.key});

  @override
  State<BalloonsScreen> createState() => _BalloonsScreenState();
}

class _BalloonsScreenState extends State<BalloonsScreen>
    with TickerProviderStateMixin {
  final _rng = Random();

  late List<String> _slotWords;
  late String _targetWord;

  int _hearts = _kHearts;
  int _progress = 0;

  int? _poppedSlot;
  int? _wrongSlot;

  late final AnimationController _floatCtrl;
  late final AnimationController _shakeCtrl;
  late final Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();

    _setupRound();

    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _shakeAnim = TweenSequence([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -8.0),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -8.0, end: 8.0),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 8.0, end: -4.0),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -4.0, end: 0.0),
        weight: 25,
      ),
    ]).animate(_shakeCtrl);
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }
  // ─── Round Logic ─────────────────────────────────────
  void _setupRound() {
    final shuffled = List<String>.from(_kWords)..shuffle(_rng);

    _slotWords = shuffled.take(3).toList();

    _targetWord = _slotWords[_rng.nextInt(3)];

    _poppedSlot = null;
    _wrongSlot = null;
  }

  Future<void> _onTap(int slot) async {
    if (_poppedSlot != null) return;

    final tapped = _slotWords[slot];

    if (tapped == _targetWord) {
      HapticFeedback.lightImpact();

      setState(() => _poppedSlot = slot);

      await Future.delayed(const Duration(milliseconds: 350));

      if (!mounted) return;

      final newProgress = _progress + 1;

      if (newProgress >= _kWinTarget) {
        setState(() => _progress = newProgress);

        _showResultDialog(won: true);
      } else {
        setState(() {
          _progress = newProgress;
          _setupRound();
        });
      }
    } else {
      HapticFeedback.heavyImpact();

      final newHearts = _hearts - 1;

      setState(() {
        _hearts = newHearts;
        _wrongSlot = slot;
      });

      _shakeCtrl.forward(from: 0).then((_) {
        if (mounted) {
          setState(() => _wrongSlot = null);
        }
      });

      if (newHearts <= 0) {
        await Future.delayed(const Duration(milliseconds: 500));

        if (mounted) {
          _showResultDialog(won: false);
        }
      }
    }
  }
  void _showResultDialog({required bool won}) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ResultDialog(
        won: won,
        onRetry: () {
          Navigator.pop(context);

          setState(() {
            _hearts = _kHearts;
            _progress = 0;
            _setupRound();
          });
        },
        onExit: () {
          Navigator.pop(context);
          Navigator.pop(context);
        },
      ),
    );
  }
  // ─── Build ───────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Positioned.fill(
  child: Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(
        'assets/images/balloons_bg.jpg',
        fit: BoxFit.cover,
      ),

      Container(
        color: Colors.white.withOpacity(0.3),
      ),
    ],
  ),
),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),

                _buildTopBar(),

                const SizedBox(height: 10),

                _buildInstruction(),

                const SizedBox(height: 20),

                Expanded(
                  child: _buildBalloons(),
                ),

                _buildBottomSection(),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
  // ─── Top Bar ─────────────────────────────────────────
  Widget _buildTopBar() {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_rounded,
            color: Color(0xFF4A148C),
          ),
        ),
        Expanded(
          child: Text(
            'Progress: $_progress/$_kWinTarget',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF4A148C),
            ),
          ),
        ),

        const SizedBox(width: 48),
      ],
    );
  }
  // ─── Instruction ─────────────────────────────────────
  Widget _buildInstruction() {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text.rich(
        textAlign: TextAlign.center,
        TextSpan(
          style: const TextStyle(
            fontSize: 24,
            color: Color(0xFF4A148C),
            fontWeight: FontWeight.w800,
          ),
          children: [
            const TextSpan(
              text: 'Pop the color ',
            ),
            TextSpan(
              text: '"$_targetWord"',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
      ),
    );
  }
  // ─── Balloons ────────────────────────────────────────
  Widget _buildBalloons() {
    const alignments = [
      Alignment(0.0, -0.5),
      Alignment(-0.7, 0.1),
      Alignment(0.7, 0.1),
    ];

    return Stack(
      alignment: Alignment.center,
      children: List.generate(3, (slot) {
        return Align(
          alignment: alignments[slot],
          child: BalloonWidget(
            word: _slotWords[slot],
            popped: _poppedSlot == slot,
            wrong: _wrongSlot == slot,
            floatCtrl: _floatCtrl,
            phase: slot / 3.0,
            onTap: () => _onTap(slot),
          ),
        );
      }),
    );
  }
  // ─── Bottom Section ──────────────────────────────────
  Widget _buildBottomSection() {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom:0),
          child: SizedBox(
            height: 400,
            child: Image.asset(
              'assets/images/boy.png',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  const Text(
                    '🧒',
                    style: TextStyle(fontSize: 100),
                  ),
            ),
          ),
        ),

        Positioned(
          bottom: 7,
          child: _HeartsBar(
            hearts: _hearts,
            maxHearts: _kHearts,
            shakeAnim: _shakeAnim,
          ),
        ),
      ],
    );
  }
}
// ─── Balloon Widget ────────────────────────────────────
class BalloonWidget extends StatelessWidget {
  final String word;
  final bool popped;
  final bool wrong;
  final AnimationController floatCtrl;
  final double phase;
  final VoidCallback onTap;

  const BalloonWidget({
    super.key,
    required this.word,
    required this.popped,
    required this.wrong,
    required this.floatCtrl,
    required this.phase,
    required this.onTap,
  });

  static const _colorMap = {
    'Red': Colors.red,
    'Blue': Colors.blue,
    'Yellow': Colors.yellow,
    'Green': Colors.green,
    'Pink': Colors.pink,
    'Orange': Colors.orange,
    'Purple': Colors.purple,
    'black': Colors.black,
  };

  @override
  Widget build(BuildContext context) {
    final color = _colorMap[word] ?? Colors.grey;

    final floatAnim = Tween(
      begin: -5.0,
      end: 5.0,
    ).animate(
      CurvedAnimation(
        parent: floatCtrl,
        curve: Interval(
          phase,
          (phase + 0.6).clamp(0.0, 1.0),
          curve: Curves.easeInOut,
        ),
      ),
    );
    return AnimatedBuilder(
      animation: floatCtrl,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, floatAnim.value),
        child: child,
      ),
      child: AnimatedScale(
        scale: popped ? 0.0 : 1.0,
        duration: const Duration(milliseconds: 300),
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: wrong
                  ? Border.all(
                      color: Colors.red,
                      width: 5,
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              word,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: color.computeLuminance() > 0.5
                    ? Colors.black
                    : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
// ─── Hearts Bar ────────────────────────────────────────
class _HeartsBar extends StatelessWidget {
  final int hearts;
  final int maxHearts;
  final Animation<double> shakeAnim;

  const _HeartsBar({
    required this.hearts,
    required this.maxHearts,
    required this.shakeAnim,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: shakeAnim,
      builder: (_, child) => Transform.translate(
        offset: Offset(shakeAnim.value, 0),
        child: child,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 22,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.85),
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(maxHearts, (i) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: AnimatedScale(
                scale: i < hearts ? 1.0 : 0.75,
                duration: const Duration(milliseconds: 300),
                curve: Curves.elasticOut,
                child: Icon(
                  i < hearts
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: i < hearts
                      ? const Color(0xFFE53935)
                      : const Color(0xFFBDBDBD),
                  size: 30,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
// ─── Result Dialog ─────────────────────────────────────
class _ResultDialog extends StatelessWidget {
  final bool won;
  final VoidCallback onRetry;
  final VoidCallback onExit;
  const _ResultDialog({
    required this.won,
    required this.onRetry,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 28,
          vertical: 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              won ? '🎉' : '💔',
              style: const TextStyle(fontSize: 54),
            ),
            const SizedBox(height: 10),
            Text(
              won ? '🎉 Congratulations!' : 'Play Again !',
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Color(0xFF4A148C),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              won
                  ? 'You answered 8 questions correctly!\nYou\'re a champion! 🌟'
                  : 'You ran out of hearts.\nTry again!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF757575),
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: _DialogButton(
                    'Exit',
                    const Color(0xFFEDE7FF),
                    const Color(0xFF4A148C),
                    onExit,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _DialogButton(
                    'Try Again',
                    const Color(0xFF7C4DFF),
                    Colors.white,
                    onRetry,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Dialog Button ─────────────────────────────────────

class _DialogButton extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  const _DialogButton(
    this.label,
    this.bg,
    this.fg,
    this.onTap,
  );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: bg.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: fg,
          ),
        ),
      ),
    );
  }
}

