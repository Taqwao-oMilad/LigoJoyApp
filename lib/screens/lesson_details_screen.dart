import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/lesson_item.dart';
import '../widget/lesson_item_grid_card.dart';

// ============================================================
// LessonDetailsScreen — شاشة تفاصيل الدرس (نسخة محدّثة)
// ============================================================
// التغييرات الجديدة:
//   1. ألوان موحدة حسب الفئة (categoryTheme) بدلاً من itemColor
//   2. لا TTS عند النقر على الكارد — يفتح ModalBottomSheet بدلاً منه
//   3. LessonItemGridCard يستقبل categoryTitle لإخفاء/إظهار displayValue
// ============================================================
class LessonDetailsScreen extends StatefulWidget {
  final String categoryTitle;
  final Color themeColor;
  final List<LessonItem> items;
  final VoidCallback onBackTap;

  const LessonDetailsScreen({
    super.key,
    required this.categoryTitle,
    required this.themeColor,
    required this.items,
    required this.onBackTap,
  });

  // ==========================================================
  // getCategoryTheme — يُعيد لون الخلفية الموحّد حسب الفئة
  // ==========================================================
  /// "Letters" / "Alphabet" → أصفر باستيل ناعم
  /// "Numbers"              → أزرق شاحب جداً
  /// "Colors"               → أخضر باستيل ناعم
  /// "Animals"              → وردي شاحب جداً
  static Color getCategoryBackground(String categoryTitle) {
    switch (categoryTitle.toLowerCase()) {
      case 'letters':
      case 'alphabet':
        return const Color(0xFFFFFAEB); // أصفر باستيل
      case 'numbers':
        return const Color(0xFFEFF6FF); // أزرق شاحب
      case 'colors':
        return const Color(0xFFF0FDF4); // أخضر شاحب
      case 'animals':
        return const Color(0xFFFDF2F8); // وردي شاحب
      default:
        return const Color(0xFFF8F9FA);
    }
  }

  // ==========================================================
  // Static Data — بيانات الدروس
  // ==========================================================

  // ── الحروف الأبجدية (26 حرفاً) ────────────────────────
  static const List<LessonItem> alphabetItems = [
    LessonItem(id: 'letter_a', name: 'Apple',   displayValue: 'A', imagePath: 'assets/images/apple.png',   itemColor: Color(0xFFE53935)),
    LessonItem(id: 'letter_b', name: 'Ball',    displayValue: 'B', imagePath: 'assets/images/ball.png',    itemColor: Color(0xFF1E88E5)),
    LessonItem(id: 'letter_c', name: 'Cat',     displayValue: 'C', imagePath: 'assets/images/cat.png',     itemColor: Color(0xFF43A047)),
    LessonItem(id: 'letter_d', name: 'Dog',     displayValue: 'D', imagePath: 'assets/images/dog.png',     itemColor: Color(0xFFFF8F00)),
    LessonItem(id: 'letter_e', name: 'Elephant',displayValue: 'E', imagePath: 'assets/images/elephant.png',itemColor: Color(0xFF8E24AA)),
    LessonItem(id: 'letter_f', name: 'Fish',    displayValue: 'F', imagePath: 'assets/images/fish.png',    itemColor: Color(0xFF00ACC1)),
    LessonItem(id: 'letter_g', name: 'Giraffe', displayValue: 'G', imagePath: 'assets/images/giraffe.png', itemColor: Color(0xFFFFB300)),
    LessonItem(id: 'letter_h', name: 'Horse',   displayValue: 'H', imagePath: 'assets/images/horse.png',   itemColor: Color(0xFF6D4C41)),
    LessonItem(id: 'letter_i', name: 'Ice Cream',displayValue: 'I',imagePath: 'assets/images/ice_cream.png',itemColor: Color(0xFFEC407A)),
    LessonItem(id: 'letter_j', name: 'Jellyfish',displayValue: 'J',imagePath: 'assets/images/jellyfish.png',itemColor: Color(0xFF7E57C2)),
    LessonItem(id: 'letter_k', name: 'Kite',    displayValue: 'K', imagePath: 'assets/images/kite.png',    itemColor: Color(0xFF26A69A)),
    LessonItem(id: 'letter_l', name: 'Lion',    displayValue: 'L', imagePath: 'assets/images/lion.png',    itemColor: Color(0xFFF4511E)),
    LessonItem(id: 'letter_m', name: 'Monkey',  displayValue: 'M', imagePath: 'assets/images/monkey.png',  itemColor: Color(0xFF8D6E63)),
    LessonItem(id: 'letter_n', name: 'Nest',    displayValue: 'N', imagePath: 'assets/images/nest.png',    itemColor: Color(0xFF558B2F)),
    LessonItem(id: 'letter_o', name: 'Orange',  displayValue: 'O', imagePath: 'assets/images/orange.png',  itemColor: Color(0xFFEF6C00)),
    LessonItem(id: 'letter_p', name: 'Penguin', displayValue: 'P', imagePath: 'assets/images/penguin.png', itemColor: Color(0xFF1565C0)),
    LessonItem(id: 'letter_q', name: 'Queen',   displayValue: 'Q', imagePath: 'assets/images/queen.png',   itemColor: Color(0xFFAD1457)),
    LessonItem(id: 'letter_r', name: 'Rabbit',  displayValue: 'R', imagePath: 'assets/images/rabbit.png',  itemColor: Color(0xFFFF7043)),
    LessonItem(id: 'letter_s', name: 'Sun',     displayValue: 'S', imagePath: 'assets/images/sun.png',     itemColor: Color(0xFFFDD835)),
    LessonItem(id: 'letter_t', name: 'Tiger',   displayValue: 'T', imagePath: 'assets/images/tiger.png',   itemColor: Color(0xFFFF6F00)),
    LessonItem(id: 'letter_u', name: 'Umbrella',displayValue: 'U', imagePath: 'assets/images/umbrella.png',itemColor: Color(0xFF1976D2)),
    LessonItem(id: 'letter_v', name: 'Violin',  displayValue: 'V', imagePath: 'assets/images/violin.png',  itemColor: Color(0xFF6A1B9A)),
    LessonItem(id: 'letter_w', name: 'Whale',   displayValue: 'W', imagePath: 'assets/images/whale.png',   itemColor: Color(0xFF0277BD)),
    LessonItem(id: 'letter_x', name: 'Xylophone',displayValue: 'X',imagePath: 'assets/images/xylophone.png',itemColor: Color(0xFFD81B60)),
    LessonItem(id: 'letter_y', name: 'Yacht',   displayValue: 'Y', imagePath: 'assets/images/yacht.png',   itemColor: Color(0xFF00897B)),
    LessonItem(id: 'letter_z', name: 'Zebra',   displayValue: 'Z', imagePath: 'assets/images/zebra.png',   itemColor: Color(0xFF424242)),
  ];

  // ── الأرقام ────────────────────────────────────────────
  static const List<LessonItem> numberItems = [
    LessonItem(id: 'num_1', name: 'One',   displayValue: '1', imagePath: 'assets/images/One.png',   itemColor: Color(0xFFE53935)),
    LessonItem(id: 'num_2', name: 'Two',   displayValue: '2', imagePath: 'assets/images/two.png',   itemColor: Color(0xFF1E88E5)),
    LessonItem(id: 'num_3', name: 'Three', displayValue: '3', imagePath: 'assets/images/three.png', itemColor: Color(0xFF43A047)),
    LessonItem(id: 'num_4', name: 'Four',  displayValue: '4', imagePath: 'assets/images/four.png',  itemColor: Color(0xFFFF8F00)),
    LessonItem(id: 'num_5', name: 'Five',  displayValue: '5', imagePath: 'assets/images/five.png',  itemColor: Color(0xFF8E24AA)),
    LessonItem(id: 'num_6', name: 'Six',   displayValue: '6', imagePath: 'assets/images/six.png',   itemColor: Color(0xFF00ACC1)),
    LessonItem(id: 'num_7', name: 'Seven', displayValue: '7', imagePath: 'assets/images/seven.png', itemColor: Color(0xFFFFB300)),
    LessonItem(id: 'num_8', name: 'Eight', displayValue: '8', imagePath: 'assets/images/eight.png', itemColor: Color(0xFFF4511E)),
    LessonItem(id: 'num_9', name: 'Nine',  displayValue: '9', imagePath: 'assets/images/nine.png',  itemColor: Color(0xFF26A69A)),
    LessonItem(id: 'num_0', name: 'Zero',  displayValue: '0', imagePath: 'assets/images/zero.png',  itemColor: Color(0xFF1565C0)),
  ];

  // ── الألوان ────────────────────────────────────────────
  static const List<LessonItem> colorItems = [
    LessonItem(id: 'color_red',    name: 'Red',    displayValue: '🔴', imagePath: 'assets/images/red.png',    itemColor: Color(0xFFE53935)),
    LessonItem(id: 'color_blue',   name: 'Blue',   displayValue: '🔵', imagePath: 'assets/images/blue.png',   itemColor: Color(0xFF1E88E5)),
    LessonItem(id: 'color_green',  name: 'Green',  displayValue: '🟢', imagePath: 'assets/images/green.png',  itemColor: Color(0xFF43A047)),
    LessonItem(id: 'color_yellow', name: 'Yellow', displayValue: '🟡', imagePath: 'assets/images/yellow.png', itemColor: Color(0xFFFDD835)),
    LessonItem(id: 'color_orange', name: 'Orange', displayValue: '🟠', imagePath: 'assets/images/orange_col.png', itemColor: Color(0xFFFF8F00)),
    LessonItem(id: 'color_purple', name: 'Purple', displayValue: '🟣', imagePath: 'assets/images/purple.png', itemColor: Color(0xFF8E24AA)),
    LessonItem(id: 'color_pink',   name: 'Pink',   displayValue: '🩷', imagePath: 'assets/images/pink.png',   itemColor: Color(0xFFEC407A)),
    LessonItem(id: 'color_black',  name: 'Black',  displayValue: '⚫', imagePath: 'assets/images/black.png',  itemColor: Color(0xFF424242)),
  ];

  // ── الحيوانات ──────────────────────────────────────────
  static const List<LessonItem> animalItems = [
    LessonItem(id: 'animal_cat',      name: 'Cat',      displayValue: '🐱', imagePath: 'assets/images/cat.png',      itemColor: Color(0xFFFF8F00)),
    LessonItem(id: 'animal_dog',      name: 'Dog',      displayValue: '🐶', imagePath: 'assets/images/dog.png',      itemColor: Color(0xFF8D6E63)),
    LessonItem(id: 'animal_elephant', name: 'Elephant', displayValue: '🐘', imagePath: 'assets/images/elephant.png', itemColor: Color(0xFF8E24AA)),
    LessonItem(id: 'animal_lion',     name: 'Lion',     displayValue: '🦁', imagePath: 'assets/images/lion_lesson.png',     itemColor: Color(0xFFF4511E)),
    LessonItem(id: 'animal_monkey',   name: 'Monkey',   displayValue: '🐒', imagePath: 'assets/images/monkey.png',   itemColor: Color(0xFF6D4C41)),
    LessonItem(id: 'animal_zebra',    name: 'Panda',    displayValue: '🦓', imagePath: 'assets/images/panda.png',    itemColor: Color(0xFF424242)),
  ];

  // ── دالة جلب العناصر حسب اسم الفئة ────────────────────
  static List<LessonItem> getItemsForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'letters':
      case 'alphabet':
        return alphabetItems;
      case 'numbers':
        return numberItems;
      case 'colors':
        return colorItems;
      case 'animals':
        return animalItems;
      default:
        return alphabetItems;
    }
  }
  @override
  State<LessonDetailsScreen> createState() => _LessonDetailsScreenState();
}
class _LessonDetailsScreenState extends State<LessonDetailsScreen> {
  // ── محرك TTS ───────────────────────────────────────────
  final FlutterTts _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _initTts();
  }
  // ── إعداد TTS ──────────────────────────────────────────
  Future<void> _initTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45); // سرعة مناسبة للأطفال
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.1);       // نبرة أعلى قليلاً للأطفال
  }
  // ── نطق اسم العنصر ─────────────────────────────────────
  Future<void> _speakItem(String name) async {
    await _tts.stop();
    await _tts.speak(name);
  }
  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }
  // ── فتح ModalBottomSheet عند النقر على كارد ────────────
  void _openItemSheet(int initialIndex) {
    showModalBottomSheet<void>(
      context: context,
      // تصميم حديث بزوايا مدورة
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext ctx) {
        return _LessonItemBottomSheet(
          items: widget.items,
          initialIndex: initialIndex,
          categoryTitle: widget.categoryTitle,
          themeColor: widget.themeColor,
          tts: _tts,
          speakItem: _speakItem,
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    // ── لون خلفية الشاشة الموحّد حسب الفئة ──────────────
    final Color bgColor =
        LessonDetailsScreen.getCategoryBackground(widget.categoryTitle);
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: GestureDetector(
          onTap: widget.onBackTap,
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: widget.themeColor.withOpacity(0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.arrow_back_ios_rounded,
              color: widget.themeColor,
              size: 20,
            ),
          ),
        ),
        title: Text(
          widget.categoryTitle,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: widget.themeColor,
            letterSpacing: 0.5,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: _buildGrid(widget.items),
        ),
      ),
    );
  }
  // ── GridView مع SliverPadding ───────────────────────────
  Widget _buildGrid(List<LessonItem> items) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverGrid(
          delegate: SliverChildBuilderDelegate(
            (BuildContext context, int index) {
              return LessonItemGridCard(
                item: items[index],
                categoryTitle: widget.categoryTitle,  // ✅ مُرر للكارد
                themeColor: widget.themeColor,
                // ✅ النقر يفتح Sheet بدلاً من TTS مباشرة
                onTap: () => _openItemSheet(index),
              );
            },
            childCount: items.length,
          ),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14.0,
            mainAxisSpacing: 14.0,
            childAspectRatio: 0.85,
          ),
        ),
      ],
    );
  }
}
// ============================================================
// _LessonItemBottomSheet — الـ Modal Sheet التفاعلي
// ============================================================
// StatefulWidget مستقل يتحكم في:
//   - الـ index الحالي للعنصر المعروض
//   - حالة تشغيل TTS (للتبديل بين Listen/Stop)
//   - التنقل للعنصر التالي بزر Next
// ============================================================
class _LessonItemBottomSheet extends StatefulWidget {
  final List<LessonItem> items;
  final int initialIndex;
  final String categoryTitle;
  final Color themeColor;
  final FlutterTts tts;
  final Future<void> Function(String) speakItem;

  const _LessonItemBottomSheet({
    required this.items,
    required this.initialIndex,
    required this.categoryTitle,
    required this.themeColor,
    required this.tts,
    required this.speakItem,
  });

  @override
  State<_LessonItemBottomSheet> createState() =>
      _LessonItemBottomSheetState();
}

class _LessonItemBottomSheetState extends State<_LessonItemBottomSheet>
    with SingleTickerProviderStateMixin {
  // ── الحالة الداخلية ─────────────────────────────────────
  late int _currentIndex;         // الـ index الحالي
  bool _isSpeaking = false;       // هل TTS يعمل الآن؟

  // ── أنيميشن الدخول عند تغيير العنصر ─────────────────────
  late final AnimationController _slideController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;

    // إعداد animation controller للتأثير عند التنقل
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnim = CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0.3, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    // تشغيل الأنيميشن فور الفتح
    _slideController.forward();

    // مراقبة حالة TTS للتحديث التلقائي للزر
    widget.tts.setCompletionHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
    widget.tts.setCancelHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  // ── الانتقال للعنصر التالي ──────────────────────────────
  Future<void> _goToNext() async {
    // إيقاف TTS إذا كان يعمل
    await widget.tts.stop();
    setState(() {
      _isSpeaking = false;
      _currentIndex = (_currentIndex + 1) % widget.items.length;
    });
    // إعادة تشغيل أنيميشن الدخول
    _slideController.reset();
    _slideController.forward();
  }

  // ── تبديل حالة TTS ─────────────────────────────────────
  Future<void> _toggleListen() async {
    if (_isSpeaking) {
      await widget.tts.stop();
      setState(() => _isSpeaking = false);
    } else {
      setState(() => _isSpeaking = true);
      await widget.speakItem(widget.items[_currentIndex].name);
      // حالة الإنهاء يتولاها الـ handler أعلاه
      // جلب العنصر الحالي
      final item = widget.items[_currentIndex];
      
      // التعديل هنا: إذا كانت الفئة حروف، ينطق الجملة كاملة، وإلا ينطق الاسم فقط
      if (widget.categoryTitle.toLowerCase() == 'letters' || widget.categoryTitle.toLowerCase() == 'alphabet') {
        await widget.speakItem('${item.displayValue} is for ${item.name}'); // سينطق: F is for Fish
      } else {
        await widget.speakItem(item.name); // لباقي الفئات (الأرقام، الألوان...) ينطق الاسم مباشرة
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final LessonItem item = widget.items[_currentIndex];
    // ── هل نعرض displayValue؟ فقط للحروف ─────────────────
    final bool showDisplayValue = _isLettersCategory(widget.categoryTitle);
    // ── لون الفئة لاستخدامه في عناصر الـ Sheet ────────────
    final Color accent = widget.themeColor;
    // ── خلفية الـ Sheet بلون فاتح مشتق من لون الفئة ───────
    final Color sheetBg =
        Color.alphaBlend(accent.withOpacity(0.04), Colors.white);

    return Container(
      // ── تصميم الحاوية الخارجية ──────────────────────────
      margin: const EdgeInsets.symmetric(horizontal: 12.0),
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.18),
            blurRadius: 30,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── مقبض الـ Sheet ─────────────────────────
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),

              // ── محتوى العنصر بأنيميشن ───────────────────
              FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Column(
                    children: [
                      // ── نص الحرف الكبير (للحروف فقط) ───
                      if (showDisplayValue) ...[
                        _buildLetterDisplay(item, accent),
                        const SizedBox(height: 4),
                      ],

                      // ── نص "X is for Name" ──────────────
                      _buildSubtitle(item, accent, showDisplayValue),
                      const SizedBox(height: 20),

                      // ── الصورة الكبيرة المركزية ──────────
                      _buildSheetImage(item, accent),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── صف الأزرار ──────────────────────────────
              _buildActionButtons(accent),
            ],
          ),
        ),
      ),
    );
  }

  // ── عرض الحرف الكبير (Aa) ──────────────────────────────
  Widget _buildLetterDisplay(LessonItem item, Color accent) {
    return Text(
      '${item.displayValue}${item.displayValue.toLowerCase()}',
      style: TextStyle(
        fontSize: 64,
        fontWeight: FontWeight.w900,
        color: accent,
        height: 1.0,
        shadows: [
          Shadow(
            color: accent.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(2, 4),
          ),
        ],
      ),
    );
  }

  // ── النص التوضيحي ─────────────────────────────────────
  Widget _buildSubtitle(LessonItem item, Color accent, bool showLetter) {
    // للحروف: "A is for Apple" — لغيرها: اسم العنصر فقط
    final String subtitleText = showLetter
        ? '${item.displayValue} is for ${item.name}'
        : item.name;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          subtitleText,
          style: TextStyle(
            fontSize: showLetter ? 22 : 28,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF2D3748),
          ),
        ),
        const SizedBox(width: 8),
        // أيقونة صوت صغيرة بجانب الاسم
        Icon(
          Icons.volume_up_rounded,
          size: 20,
          color: accent.withOpacity(0.6),
        ),
      ],
    );
  }

  // ── الصورة الكبيرة داخل الـ Sheet ─────────────────────
  Widget _buildSheetImage(LessonItem item, Color accent) {
    return Container(
      width: 200,
      height: 180,
      decoration: BoxDecoration(
        color: LessonDetailsScreen.getCategoryBackground(widget.categoryTitle),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Image.asset(
            item.imagePath,
            fit: BoxFit.contain,
            errorBuilder:
                (BuildContext ctx, Object err, StackTrace? st) => Icon(
              Icons.image_not_supported_rounded,
              size: 64,
              color: accent.withOpacity(0.3),
            ),
          ),
        ),
      ),
    );
  }

  // ── صف أزرار Listen + Next ──────────────────────────────
  Widget _buildActionButtons(Color accent) {
    return Row(
      children: [
        // ── زر Listen/Stop ─────────────────────────────
        Expanded(
          child: _SheetButton(
            icon: _isSpeaking
                ? Icons.stop_rounded
                : Icons.volume_up_rounded,
            label: _isSpeaking ? 'Stop' : 'Listen',
            backgroundColor: accent,
            textColor: Colors.white,
            onTap: _toggleListen,
          ),
        ),

        const SizedBox(width: 16),
        // ── زر Next ────────────────────────────────────
        Expanded(
          child: _SheetButton(
            icon: Icons.arrow_forward_rounded,
            label: 'Next',
            backgroundColor: Colors.white,
            textColor: accent,
            borderColor: accent.withOpacity(0.35),
            onTap: _goToNext,
          ),
        ),
      ],
    );
  }

  // ── هل الفئة من فئات الحروف؟ ───────────────────────────
  bool _isLettersCategory(String category) {
    final String lower = category.toLowerCase();
    return lower == 'letters' || lower == 'alphabet';
  }
}
// ============================================================
// _SheetButton — زر مُعاد استخدامه داخل الـ Bottom Sheet
// ============================================================
class _SheetButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color? borderColor;
  final VoidCallback onTap;

  const _SheetButton({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: borderColor != null
              ? Border.all(color: borderColor!, width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: backgroundColor == Colors.white
                  ? Colors.black.withOpacity(0.06)
                  : backgroundColor.withOpacity(0.40),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
