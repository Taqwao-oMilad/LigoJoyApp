import 'package:flutter/material.dart';

/// ========================================================
/// GameCardComponent
/// ========================================================
/// بطاقة اللعبة القابلة لإعادة الاستخدام في شاشة الألعاب.
/// تعرض صورة خلفية بأسلوب Claymorphism مع عنوان، وصف، وزر سهم.
///
/// Parameters:
/// - [title]         : عنوان اللعبة ✅ مطلوب
/// - [description]   : وصف اللعبة ✅ مطلوب
/// - [imagePath]     : مسار الصورة في assets ✅ مطلوب
/// - [onTap]         : دالة تُستدعى عند الضغط على السهم ✅ مطلوب
/// - [cardColor]     : اللون الرئيسي للبطاقة (افتراضي أخضر)
/// - [shadowColor]   : لون الظل أسفل البطاقة
/// ========================================================
class GameCardComponent extends StatelessWidget {
  final String title;
  final String description;
  final String imagePath;
  final VoidCallback onTap;
  final Color cardColor;
  final Color shadowColor;

  const GameCardComponent({
    super.key,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.onTap,
    this.cardColor = const Color(0xFF5B8DEF),
    this.shadowColor = const Color(0xFF5B8DEF),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(28),
          // ظل ثلاثي الأبعاد بأسلوب Claymorphism
          boxShadow: [
            BoxShadow(
              color: shadowColor.withOpacity(0.55),
              blurRadius: 12.0,
              offset: const Offset(0, 6),
              spreadRadius: 0,
            ),
            // ظل علوي ناعم للعمق
            BoxShadow(
              color: Colors.white.withOpacity(0.18),
              blurRadius: 8.0,
              offset: const Offset(0, -3),
              spreadRadius: 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            children: [
              // ── الصورة على اليمين تمتد حتى حافة البطاقة ──
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 330,
                child: _buildCardImage(),
              ),

              // ── تدرج شفاف لمنع تعارض الصورة مع النص ──
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 175,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        cardColor,
                        cardColor.withOpacity(0.92),
                        cardColor.withOpacity(0.0),
                      ],
                      stops: const [0.0, 0.60, 1.0],
                    ),
                  ),
                ),
              ),
              // ── النص والزر على اليسار ──
              Positioned(
                left: 20,
                top: 0,
                bottom: 0,
                width: 170,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // عنوان اللعبة
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFFFFFFFF),
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                        shadows: [
                          Shadow(
                            color: Color(0x55000000),
                            blurRadius: 8.0,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // وصف اللعبة
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.92),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                        shadows: const [
                          Shadow(
                            color: Color(0x44000000),
                            blurRadius: 4.0,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _ArrowButton(onTap: onTap),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// بناء الصورة مع fallback آمن عند غياب الـ asset
  Widget _buildCardImage() {
    return Image.asset(
      imagePath,
      fit: BoxFit.cover,
      // ── errorBuilder: يمنع تجمد التطبيق عند غياب الصورة ──
      errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
        return Container(
          color: Colors.transparent,
          child: Center(
            child: Icon(
              Icons.sports_esports_rounded,
              size: 72,
              color: Colors.white.withOpacity(0.35),
            ),
          ),
        );
      },
    );
  }
}

/// ========================================================
/// _ArrowButton (Private Widget)
/// ========================================================
/// زر السهم الدائري الأبيض الظاهر أسفل يسار البطاقة.
/// ========================================================
class _ArrowButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ArrowButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0xFFFFFFFF),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              blurRadius: 10.0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.arrow_forward_rounded,
            color: Color(0xFF5B8DEF),
            size: 24,
          ),
        ),
      ),
    );
  }
}
