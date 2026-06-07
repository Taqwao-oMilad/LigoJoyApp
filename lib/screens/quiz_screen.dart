import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/lesson_item.dart';

// ============================================================
// QuizScreen — شاشة الكويز الرئيسية
// ============================================================
// تستقبل قائمة LessonItem وتبني كويزاً عشوائياً من 10 أسئلة.
// كل سؤال يحتوي على:
//   - إجابة صحيحة واحدة (الصورة + الاسم الصحيح)
//   - خيارَين خاطئَين عشوائيَّين من بقية القائمة
//
// Parameters:
//   - [items]      : قائمة عناصر الدرس (يجب ≥ 3 عناصر) ✅ مطلوب
//   - [themeColor] : لون الثيم الممرر من GamesScreen ✅ مطلوب
//   - [categoryTitle] : عنوان الفئة (اختياري، للعرض)
// ============================================================

// ════════════════════════════════════════════════════════════
// QuizQuestion — نموذج سؤال واحد (Internal)
// ════════════════════════════════════════════════════════════
// يحتوي على العنصر الصحيح + قائمة الخيارات المخلوطة
class _QuizQuestion {
  final LessonItem correctItem;      // العنصر الصحيح (الصورة منه)
  final List<LessonItem> options;    // 3 خيارات مخلوطة عشوائياً

  const _QuizQuestion({
    required this.correctItem,
    required this.options,
  });
}

// ════════════════════════════════════════════════════════════
// QuizScreen — StatefulWidget
// ════════════════════════════════════════════════════════════
class QuizScreen extends StatefulWidget {
  final List<LessonItem> items;
  final Color themeColor;
  final String categoryTitle;

  const QuizScreen({
    super.key,
    required this.items,
    required this.themeColor,
    this.categoryTitle = 'Quiz Time!',
  }) : assert(items.length >= 3, 'يجب أن تحتوي القائمة على 3 عناصر على الأقل');

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

// ════════════════════════════════════════════════════════════
// _QuizScreenState
// ════════════════════════════════════════════════════════════
class _QuizScreenState extends State<QuizScreen>
    with TickerProviderStateMixin {

  // ── إعدادات الكويز ──────────────────────────────────────
  static const int _totalQuestions = 10;   // عدد الأسئلة الكلي
  static const int _optionsCount   = 3;    // عدد الخيارات لكل سؤال

  // ── حالة الكويز ──────────────────────────────────────────
  late final List<_QuizQuestion> _questions;  // قائمة الأسئلة المولَّدة
  int _currentIndex = 0;                      // السؤال الحالي (0-based)
  int _score = 0;                             // النقاط المجموعة

  // ── حالة الإجابة في السؤال الحالي ─────────────────────
  // null = لم يُجِب بعد، غير null = index الخيار المضغوط
  int? _selectedOptionIndex;
  bool get _hasAnswered => _selectedOptionIndex != null;

  // ── Animations ─────────────────────────────────────────
  late final AnimationController _imageController;  // ظهور الصورة
  late final AnimationController _optionsController; // ظهور الخيارات
  late final AnimationController _shakeController;   // اهتزاز عند الخطأ
  late final AnimationController _correctController; // نبض عند الصواب

  late Animation<double> _imageFadeAnim;
  late Animation<Offset> _imageSlideAnim;
  late Animation<double> _optionsFadeAnim;
  late Animation<double> _shakeAnim;
  late Animation<double> _correctScaleAnim;

  // ── ألوان الإجابات ──────────────────────────────────────
  static const Color _correctColor = Color(0xFF4CAF50);   // أخضر
  static const Color _wrongColor   = Color(0xFFF44336);   // أحمر

  // ── ألوان الخلفية ──────────────────────────────────────
  static const Color _bgColor      = Color(0xFFF5F5FF);   // أبيض مزرق
  static const Color _cardColor    = Color(0xFFFFFFFF);   // أبيض نقي

  // ── confetti-like decorations ───────────────────────────
  final List<_ConfettiDot> _confettiDots = _generateConfetti();

  // ════════════════════════════════════════════════════════
  // initState
  // ════════════════════════════════════════════════════════
  @override
  void initState() {
    super.initState();
    _questions = _buildQuestions();
    _setupAnimations();
    _playEntrance();
  }

  // ════════════════════════════════════════════════════════
  // بناء الأسئلة العشوائية
  // ════════════════════════════════════════════════════════
  List<_QuizQuestion> _buildQuestions() {
    final Random rng = Random();
    final List<LessonItem> shuffled = List<LessonItem>.from(widget.items)
      ..shuffle(rng);

    // نأخذ min(totalQuestions, items.length) سؤالاً
    final int count = min(_totalQuestions, shuffled.length);
    final List<_QuizQuestion> questions = [];

    for (int i = 0; i < count; i++) {
      final LessonItem correct = shuffled[i];

      // اختيار خيارين خاطئَين (مختلفَين عن الصحيح)
      final List<LessonItem> wrongPool = shuffled
          .where((LessonItem e) => e.id != correct.id)
          .toList()
        ..shuffle(rng);
      final List<LessonItem> wrongs =
          wrongPool.take(_optionsCount - 1).toList();

      // دمج الخيارات وخلطها
      final List<LessonItem> options = [correct, ...wrongs]..shuffle(rng);

      questions.add(_QuizQuestion(correctItem: correct, options: options));
    }
    return questions;
  }

  // ════════════════════════════════════════════════════════
  // إعداد الأنيميشنات
  // ════════════════════════════════════════════════════════
  void _setupAnimations() {
    // ── ظهور الصورة (fade + slide من الأعلى) ────────────
    _imageController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _imageFadeAnim = CurvedAnimation(
      parent: _imageController,
      curve: Curves.easeOut,
    );
    _imageSlideAnim = Tween<Offset>(
      begin: const Offset(0.0, -0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _imageController,
      curve: Curves.easeOutBack,
    ));

    // ── ظهور الخيارات (fade مع تأخير) ───────────────────
    _optionsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _optionsFadeAnim = CurvedAnimation(
      parent: _optionsController,
      curve: Curves.easeOut,
    );

    // ── اهتزاز عند الخطأ ─────────────────────────────────
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    // ── نبض عند الإجابة الصحيحة ─────────────────────────
    _correctController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _correctScaleAnim = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 1.12), weight: 50),
      TweenSequenceItem(
          tween: Tween(begin: 1.12, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(
      parent: _correctController,
      curve: Curves.easeInOut,
    ));
  }

  // ── تشغيل أنيميشن الدخول ────────────────────────────────
  Future<void> _playEntrance() async {
    _imageController.reset();
    _optionsController.reset();
    await _imageController.forward();
    await Future.delayed(const Duration(milliseconds: 80));
    _optionsController.forward();
  }
 
  // dispose
  @override
  void dispose() {
    _imageController.dispose();
    _optionsController.dispose();
    _shakeController.dispose();
    _correctController.dispose();
    super.dispose();
  }
  // منطق الإجابة
  Future<void> _onOptionTap(int optionIndex) async {
    // تجاهل النقر إذا أجاب بالفعل
    if (_hasAnswered) return;

    final _QuizQuestion q = _questions[_currentIndex];
    final bool isCorrect =
        q.options[optionIndex].id == q.correctItem.id;

    // اهتزاز الجهاز مع تغذية راجعة حسية
    if (isCorrect) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.heavyImpact();
    }

    setState(() {
      _selectedOptionIndex = optionIndex;
      if (isCorrect) _score++;
    });

    if (isCorrect) {
      _correctController.forward(from: 0.0);
    } else {
      _shakeController.forward(from: 0.0);
    }
  }
  // الانتقال للسؤال التالي
  Future<void> _onNext() async {
    if (!_hasAnswered) return; // لا يمكن التقدم قبل الإجابة

    // آخر سؤال → شاشة النتيجة
    if (_currentIndex >= _questions.length - 1) {
      _showResultScreen();
      return;
    }

    setState(() {
      _currentIndex++;
      _selectedOptionIndex = null;
    });
    _shakeController.reset();
    _correctController.reset();
    _playEntrance();
  }
  // شاشة النتيجة النهائية (Dialog)
  void _showResultScreen() {
    final bool isPerfect = _score == _questions.length;
    final bool isPassed  = _score >= (_questions.length * 0.6).ceil();

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) => _ResultDialog(
        score: _score,
        total: _questions.length,
        themeColor: widget.themeColor,
        isPerfect: isPerfect,
        isPassed: isPassed,
        onRetry: () {
          Navigator.of(ctx).pop();
          setState(() {
            _questions.shuffle(Random());
            _currentIndex = 0;
            _score = 0;
            _selectedOptionIndex = null;
          });
          _playEntrance();
        },
        onExit: () {
          Navigator.of(ctx).pop();
          Navigator.of(context).pop();
        },
      ),
    );
  }
  // build
  @override
  Widget build(BuildContext context) {
    final _QuizQuestion question = _questions[_currentIndex];
    final double progress =
        (_currentIndex + (_hasAnswered ? 1 : 0)) / _questions.length;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Confetti decorative dots (background layer) ──
            ..._confettiDots.map((dot) => _ConfettiDotWidget(dot: dot)),

            // ── Main content ─────────────────────────────────
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── AppBar Row ────────────────────────────
                  _QuizAppBar(
                    themeColor: widget.themeColor,
                    onBack: () => Navigator.of(context).pop(),
                  ),

                  const SizedBox(height: 10.0),

                  // ── Progress Bar + Counter ────────────────
                  _ProgressSection(
                    current: _currentIndex + 1,
                    total: _questions.length,
                    progress: progress,
                    themeColor: widget.themeColor,
                  ),

                  const SizedBox(height: 18.0),

                  // ── سؤال "What is this?" ──────────────────
                  const Text(
                    'What is this?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22.0,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1A2E),
                      letterSpacing: 0.2,
                    ),
                  ),

                  const SizedBox(height: 14.0),

                  // ── صورة السؤال (animated) ────────────────
                  Expanded(
                    flex: 5,
                    child: ScaleTransition(
                      scale: _correctScaleAnim,
                      child: SlideTransition(
                        position: _imageSlideAnim,
                        child: FadeTransition(
                          opacity: _imageFadeAnim,
                          child: _QuestionImageCard(
                            item: question.correctItem,
                            themeColor: widget.themeColor,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18.0),

                  // ── الخيارات الثلاثة (animated) ──────────
                  Expanded(
                    flex: 4,
                    child: FadeTransition(
                      opacity: _optionsFadeAnim,
                      child: _OptionsColumn(
                        question: question,
                        selectedIndex: _selectedOptionIndex,
                        shakeAnimation: _shakeAnim,
                        themeColor: widget.themeColor,
                        onTap: _onOptionTap,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14.0),

                  // ── زر Next ──────────────────────────────
                  _NextButton(
                    enabled: _hasAnswered,
                    themeColor: widget.themeColor,
                    isLast: _currentIndex >= _questions.length - 1,
                    onTap: _onNext,
                  ),

                  const SizedBox(height: 12.0),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── توليد النقاط الزخرفية المتناثرة ────────────────────
  static List<_ConfettiDot> _generateConfetti() {
    final Random rng = Random(42); // seed ثابت للتوزيع المتسق
    final List<Color> colors = [
      const Color(0xFFFFD54F),
      const Color(0xFF4FC3F7),
      const Color(0xFFAED581),
      const Color(0xFFF48FB1),
      const Color(0xFFCE93D8),
      const Color(0xFFFF8A65),
    ];
    return List.generate(14, (int i) {
      return _ConfettiDot(
        x: rng.nextDouble(),
        y: rng.nextDouble() * 0.85,
        color: colors[rng.nextInt(colors.length)],
        size: 6.0 + rng.nextDouble() * 7.0,
        shape: rng.nextBool() ? BoxShape.circle : BoxShape.rectangle,
      );
    });
  }
}

// ============================================================
// _QuizAppBar — شريط العنوان المخصص
// ============================================================
class _QuizAppBar extends StatelessWidget {
  final Color themeColor;
  final VoidCallback onBack;

  const _QuizAppBar({required this.themeColor, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // ── زر الرجوع ──────────────────────────────────
        GestureDetector(
          onTap: onBack,
          child: Container(
            width: 40.0,
            height: 40.0,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 8.0,
                  offset: const Offset(0.0, 2.0),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFF1A1A2E),
              size: 20.0,
            ),
          ),
        ),

        // ── عنوان الشاشة ────────────────────────────────
        const Expanded(
          child: Text(
            'Quiz Time!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20.0,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1A1A2E),
              letterSpacing: 0.3,
            ),
          ),
        ),

        // ── نجمة زخرفية ─────────────────────────────────
        Icon(
          Icons.auto_awesome_rounded,
          color: themeColor.withOpacity(0.70),
          size: 22.0,
        ),
      ],
    );
  }
}

class _ProgressSection extends StatelessWidget {
  final int current;
  final int total;
  final double progress;
  final Color themeColor;

  const _ProgressSection({
    required this.current,
    required this.total,
    required this.progress,
    required this.themeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── عداد (3 / 10) بمحاذاة يمين ─────────────────
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '$current / $total',
            style: TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.w700,
              color: themeColor,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 6.0),

        // ── شريط التقدم المتحرك ──────────────────────────
        Container(
          height: 10.0,
          decoration: BoxDecoration(
            color: themeColor.withOpacity(0.18),
            borderRadius: BorderRadius.circular(99.0),
          ),
          child: LayoutBuilder(
            builder: (BuildContext ctx, BoxConstraints constraints) {
              return Stack(
                children: [
                  // Track
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: themeColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(99.0),
                    ),
                  ),
                  // Fill
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    width: constraints.maxWidth * progress,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          themeColor.withOpacity(0.80),
                          themeColor,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(99.0),
                      boxShadow: [
                        BoxShadow(
                          color: themeColor.withOpacity(0.40),
                          blurRadius: 6.0,
                          offset: const Offset(0.0, 2.0),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _QuestionImageCard extends StatelessWidget {
  final LessonItem item;
  final Color themeColor;

  const _QuestionImageCard({
    required this.item,
    required this.themeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      decoration: BoxDecoration(
        color: _QuizScreenState._cardColor,
        borderRadius: BorderRadius.circular(28.0),
        boxShadow: [
          BoxShadow(
            color: themeColor.withOpacity(0.15),
            blurRadius: 20.0,
            spreadRadius: 2.0,
            offset: const Offset(0.0, 8.0),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10.0,
            offset: const Offset(0.0, 3.0),
          ),
        ],
        border: Border.all(
          color: themeColor.withOpacity(0.12),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26.0),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Image.asset(
            item.imagePath,
            fit: BoxFit.contain,
            errorBuilder:
                (BuildContext context, Object err, StackTrace? st) {
              // Fallback نظيف عند غياب الـ asset
              return Center(
                child: Text(
                  item.displayValue.isNotEmpty ? item.displayValue : '?',
                  style: TextStyle(
                    fontSize: 72.0,
                    fontWeight: FontWeight.w900,
                    color: themeColor,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ============================================================
// _OptionsColumn — عمود الخيارات الثلاثة
// ============================================================
class _OptionsColumn extends StatelessWidget {
  final _QuizQuestion question;
  final int? selectedIndex;
  final Animation<double> shakeAnimation;
  final Color themeColor;
  final void Function(int index) onTap;

  // حروف الخيارات
  static const List<String> _labels = ['A', 'B', 'C'];

  const _OptionsColumn({
    required this.question,
    required this.selectedIndex,
    required this.shakeAnimation,
    required this.themeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        question.options.length,
        (int i) {
          final LessonItem option   = question.options[i];
          final bool isSelected     = selectedIndex == i;
          final bool isCorrectOpt   = option.id == question.correctItem.id;
          final bool hasAnswered    = selectedIndex != null;

          // ── تحديد لون الزر ──────────────────────────────
          // - لم يُجِب بعد          → لون ثيم محايد
          // - مختار + صحيح          → أخضر
          // - مختار + خاطئ          → أحمر
          // - غير مختار + كشف صحيح → أخضر فاتح (كشف الإجابة)
          Color btnColor;
          Color textColor;
          Color labelBg;

          if (!hasAnswered) {
            // الحالة الافتراضية
            btnColor  = Colors.white;
            textColor = const Color(0xFF1A1A2E);
            labelBg   = themeColor.withOpacity(0.18);
          } else if (isCorrectOpt) {
            // الإجابة الصحيحة دائماً تتحول للأخضر
            btnColor  = _QuizScreenState._correctColor;
            textColor = Colors.white;
            labelBg   = Colors.white.withOpacity(0.30);
          } else if (isSelected) {
            // الإجابة الخاطئة المختارة
            btnColor  = _QuizScreenState._wrongColor;
            textColor = Colors.white;
            labelBg   = Colors.white.withOpacity(0.30);
          } else {
            // خيارات أخرى غير مختارة بعد الإجابة
            btnColor  = Colors.white.withOpacity(0.60);
            textColor = const Color(0xFF9E9E9E);
            labelBg   = const Color(0xFFE0E0E0);
          }

          // ── اهتزاز الزر الخاطئ ──────────────────────────
          Widget optionWidget = _OptionButton(
            label:      _labels[i],
            name:       option.name,
            isSelected: isSelected,
            btnColor:   btnColor,
            textColor:  textColor,
            labelBg:    labelBg,
            hasAnswered: hasAnswered,
            onTap:      () => onTap(i),
          );

          // نطبق الاهتزاز فقط على الخيار الخاطئ المختار
          if (isSelected && !isCorrectOpt) {
            optionWidget = AnimatedBuilder(
              animation: shakeAnimation,
              builder: (BuildContext ctx, Widget? child) {
                // اهتزاز أفقي
                final double dx =
                    sin(shakeAnimation.value * pi * 6) * 6.0 *
                    (1 - shakeAnimation.value);
                return Transform.translate(
                  offset: Offset(dx, 0.0),
                  child: child,
                );
              },
              child: optionWidget,
            );
          }

          return optionWidget;
        },
      ),
    );
  }
}

// ============================================================
// _OptionButton — زر خيار واحد
// ============================================================
class _OptionButton extends StatelessWidget {
  final String label;
  final String name;
  final bool isSelected;
  final Color btnColor;
  final Color textColor;
  final Color labelBg;
  final bool hasAnswered;
  final VoidCallback onTap;

  const _OptionButton({
    required this.label,
    required this.name,
    required this.isSelected,
    required this.btnColor,
    required this.textColor,
    required this.labelBg,
    required this.hasAnswered,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: hasAnswered ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        height: 54.0,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        decoration: BoxDecoration(
          color: btnColor,
          borderRadius: BorderRadius.circular(18.0),
          boxShadow: [
            BoxShadow(
              color: btnColor == Colors.white
                  ? Colors.black.withOpacity(0.07)
                  : btnColor.withOpacity(0.40),
              blurRadius: 10.0,
              offset: const Offset(0.0, 4.0),
            ),
          ],
        ),
        child: Row(
          children: [
            // ── دائرة الحرف (A/B/C) ──────────────────────
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              width: 34.0,
              height: 34.0,
              decoration: BoxDecoration(
                color: labelBg,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
            ),

            const SizedBox(width: 14.0),

            // ── اسم الخيار ────────────────────────────────
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 17.0,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                  letterSpacing: 0.2,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // ── أيقونة ✓ / ✗ عند الإجابة ─────────────────
            if (isSelected) ...[
              const SizedBox(width: 8.0),
              Icon(
                btnColor == _QuizScreenState._correctColor
                    ? Icons.check_circle_rounded
                    : Icons.cancel_rounded,
                color: Colors.white,
                size: 22.0,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================
// _NextButton — زر التالي
// ============================================================
class _NextButton extends StatelessWidget {
  final bool enabled;
  final Color themeColor;
  final bool isLast;
  final VoidCallback onTap;

  const _NextButton({
    required this.enabled,
    required this.themeColor,
    required this.isLast,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 58.0,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: enabled
                ? [themeColor.withOpacity(0.85), themeColor]
                : [const Color(0xFFBDBDBD), const Color(0xFFBDBDBD)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20.0),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: themeColor.withOpacity(0.45),
                    blurRadius: 14.0,
                    offset: const Offset(0.0, 6.0),
                  ),
                ]
              : [],
        ),
        alignment: Alignment.center,
        child: Text(
          isLast ? 'See Results 🎉' : 'Next',
          style: const TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// _ResultDialog — نافذة النتيجة النهائية
// ============================================================
class _ResultDialog extends StatelessWidget {
  final int score;
  final int total;
  final Color themeColor;
  final bool isPerfect;
  final bool isPassed;
  final VoidCallback onRetry;
  final VoidCallback onExit;

  const _ResultDialog({
    required this.score,
    required this.total,
    required this.themeColor,
    required this.isPerfect,
    required this.isPassed,
    required this.onRetry,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final String emoji   = isPerfect ? '🏆' : isPassed ? '🌟' : '💪';
    final String title   = isPerfect ? 'Perfect!' : isPassed ? 'Well Done!' : 'Keep Going!';
    final String message = isPerfect
        ? 'You got everything right!'
        : isPassed
            ? 'Great job, keep learning!'
            : 'Practice makes perfect!';

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28.0),
      ),
      backgroundColor: Colors.white,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Emoji كبير ────────────────────────────────
            Text(
              emoji,
              style: const TextStyle(fontSize: 64.0),
            ),
            const SizedBox(height: 12.0),

            // ── عنوان ────────────────────────────────────
            Text(
              title,
              style: TextStyle(
                fontSize: 28.0,
                fontWeight: FontWeight.w900,
                color: themeColor,
              ),
            ),
            const SizedBox(height: 6.0),

            // ── النتيجة رقمية ─────────────────────────────
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '$score',
                    style: TextStyle(
                      fontSize: 42.0,
                      fontWeight: FontWeight.w900,
                      color: themeColor,
                    ),
                  ),
                  TextSpan(
                    text: ' / $total',
                    style: const TextStyle(
                      fontSize: 28.0,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF9E9E9E),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8.0),

            // ── رسالة تشجيعية ─────────────────────────────
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.w500,
                color: Color(0xFF757575),
              ),
            ),
            const SizedBox(height: 28.0),

            // ── أزرار إعادة / خروج ────────────────────────
            Row(
              children: [
                // زر خروج
                Expanded(
                  child: GestureDetector(
                    onTap: onExit,
                    child: Container(
                      height: 52.0,
                      decoration: BoxDecoration(
                        color: themeColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Exit',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w700,
                          color: themeColor,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12.0),
                // زر إعادة
                Expanded(
                  child: GestureDetector(
                    onTap: onRetry,
                    child: Container(
                      height: 52.0,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [themeColor.withOpacity(0.80), themeColor],
                        ),
                        borderRadius: BorderRadius.circular(16.0),
                        boxShadow: [
                          BoxShadow(
                            color: themeColor.withOpacity(0.40),
                            blurRadius: 10.0,
                            offset: const Offset(0.0, 4.0),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Try Again',
                        style: TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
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

// ============================================================
// _ConfettiDot / _ConfettiDotWidget — نقاط الزينة الخلفية
// ============================================================
class _ConfettiDot {
  final double x;      // 0.0 → 1.0 (نسبة من عرض الشاشة)
  final double y;      // 0.0 → 1.0 (نسبة من ارتفاع الشاشة)
  final Color color;
  final double size;
  final BoxShape shape;

  const _ConfettiDot({
    required this.x,
    required this.y,
    required this.color,
    required this.size,
    required this.shape,
  });
}

class _ConfettiDotWidget extends StatelessWidget {
  final _ConfettiDot dot;
  const _ConfettiDotWidget({required this.dot});

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Positioned(
      left:  dot.x * screenSize.width,
      top:   dot.y * screenSize.height,
      child: Transform.rotate(
        angle: dot.x * pi / 4,
        child: Container(
          width:  dot.size,
          height: dot.size,
          decoration: BoxDecoration(
            color:       dot.color.withOpacity(0.75),
            shape:       dot.shape,
            borderRadius: dot.shape == BoxShape.rectangle
                ? BorderRadius.circular(3.0)
                : null,
          ),
        ),
      ),
    );
  }
}
