import 'package:flutter/material.dart';
import '../models/lesson_item.dart';

// ============================================================
// LessonItemGridCard — بطاقة عنصر الدرس (نسخة محدّثة)
// ============================================================
// التغييرات الجديدة:
//   1. يستقبل [categoryTitle] و [themeColor] لتطبيق ألوان موحّدة
//   2. يعرض [displayValue] فقط إذا كانت الفئة "Letters"/"Alphabet"
//   3. عند إخفاء displayValue، تتمدد الصورة لتملأ مساحة أكبر
//   4. لون الكارد مشتق من themeColor الموحّد (لا itemColor)
// ============================================================
class LessonItemGridCard extends StatefulWidget {
  final LessonItem item;
  final String categoryTitle;   // ✅ جديد: لتحديد ما يُعرض
  final Color themeColor;       // ✅ جديد: اللون الموحّد للفئة
  final VoidCallback onTap;

  const LessonItemGridCard({
    super.key,
    required this.item,
    required this.categoryTitle,
    required this.themeColor,
    required this.onTap,
  });

  @override
  State<LessonItemGridCard> createState() => _LessonItemGridCardState();
}

class _LessonItemGridCardState extends State<LessonItemGridCard>
    with SingleTickerProviderStateMixin {
  // ── AnimationController للنقر ───────────────────────────
  late final AnimationController _tapController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      reverseDuration: const Duration(milliseconds: 400),
    );

    // TweenSequence: ضغط ← ارتداد مرن ← عودة طبيعية
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 0.91)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 40.0,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 0.91, end: 1.05)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 40.0,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.05, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 20.0,
      ),
    ]).animate(_tapController);
  }

  @override
  void dispose() {
    _tapController.dispose();
    super.dispose();
  }

  // ── معالج النقر: أنيميشن ثم فتح الـ Sheet ──────────────
  Future<void> _handleTap() async {
    await _tapController.forward();
    _tapController.reverse();
    widget.onTap(); // يفتح ModalBottomSheet من الشاشة الأم
  }

  // ── هل نعرض displayValue؟ فقط للحروف ─────────────────
  bool get _showDisplayValue {
    final String lower = widget.categoryTitle.toLowerCase();
    return lower == 'letters' || lower == 'alphabet';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (BuildContext context, Widget? child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: _buildCard(),
      ),
    );
  }

  // ── بناء الكارد ────────────────────────────────────────
  Widget _buildCard() {
    // ── خلفية الكارد: لون الفئة الموحّد بشفافية ────────
    final Color cardBackground = Color.alphaBlend(
      widget.themeColor.withOpacity(0.10),
      Colors.white,
    );

    return Container(
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(28.0),
        // ── ظلال Claymorphism ───────────────────────────
        boxShadow: [
          // الظل الرئيسي بلون الفئة
          BoxShadow(
            color: widget.themeColor.withOpacity(0.22),
            blurRadius: 16.0,
            spreadRadius: 0.0,
            offset: const Offset(4.0, 8.0),
          ),
          // ظل داكن خفيف
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 10.0,
            offset: const Offset(0.0, 4.0),
          ),
          // انعكاس ضوء من الأعلى
          BoxShadow(
            color: Colors.white.withOpacity(0.90),
            blurRadius: 6.0,
            offset: const Offset(-3.0, -3.0),
          ),
        ],
        border: Border.all(
          color: widget.themeColor.withOpacity(0.18),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ── displayValue: يظهر فقط للحروف ────────────
            if (_showDisplayValue) ...[
              _buildDisplayValue(),
              const SizedBox(height: 6.0),
            ],

            // ── الصورة: تتمدد أكثر عند إخفاء displayValue ─
            Expanded(
              // نمنحها وزناً أعلى عند إخفاء displayValue
              flex: _showDisplayValue ? 1 : 1,
              child: Padding(
                // padding أصغر عند وجود displayValue، أكبر عند إخفائه
                padding: _showDisplayValue
                    ? EdgeInsets.zero
                    : const EdgeInsets.symmetric(
                        horizontal: 8.0, vertical: 4.0),
                child: _buildItemImage(),
              ),
            ),

            const SizedBox(height: 8.0),

            // ── اسم العنصر في الأسفل ─────────────────────
            _buildItemName(),
          ],
        ),
      ),
    );
  }

  // ── الحرف الكبير (للحروف فقط) ──────────────────────────
  Widget _buildDisplayValue() {
    return Text(
      widget.item.displayValue,
      style: TextStyle(
        fontSize: 30.0,
        fontWeight: FontWeight.w900,
        color: widget.themeColor,
        shadows: [
          Shadow(
            color: widget.themeColor.withOpacity(0.25),
            blurRadius: 6.0,
            offset: const Offset(1.0, 2.0),
          ),
        ],
      ),
    );
  }

  // ── صورة العنصر مع errorBuilder ────────────────────────
  Widget _buildItemImage() {
    return Image.asset(
      widget.item.imagePath,
      fit: BoxFit.contain,
      errorBuilder:
          (BuildContext context, Object error, StackTrace? stackTrace) {
        return Center(
          child: Icon(
            Icons.image_not_supported_rounded,
            size: _showDisplayValue ? 48.0 : 64.0, // أكبر عند إخفاء displayValue
            color: widget.themeColor.withOpacity(0.30),
          ),
        );
      },
    );
  }

  // ── اسم العنصر في أسفل الكارد ──────────────────────────
  Widget _buildItemName() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: widget.themeColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20.0),
      ),
      child: Text(
        widget.item.name,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.w700,
          color: widget.themeColor,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}