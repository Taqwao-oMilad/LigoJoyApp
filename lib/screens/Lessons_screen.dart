import 'package:flutter/material.dart';
import '../widget/lesson_card_component.dart';
import 'lesson_details_screen.dart';
import '../models/lesson_item.dart';

class LessonsScreen extends StatefulWidget {
  final VoidCallback? onBackTap;

  const LessonsScreen({
    super.key,
    this.onBackTap,
  });

  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  
  // ── بيانات الكروت ──────────────────────────────────────
  // تم توحيد المفتاح: themeColor = اللون الأساسي المستخدم في AppBar شاشة التفاصيل
  // backgroundColor = لون خلفية الكارت في هذه الشاشة (باستيل خافت)
  final List<Map<String, dynamic>> _lessons = [
    {
      'title': 'Letters',
      'lessonsCount': 26,
      'backgroundColor': const Color(0xFFFFF1D6), // أصفر خافت
      'themeColor': Color.fromARGB(255, 253, 225, 66),       // بنفسجي للـ AppBar
      'imagePath': 'assets/images/letters.png',
    },
    {
      'title': 'Numbers',
      'lessonsCount': 10,
      'backgroundColor': const Color(0xFFE7F2FF), // أزرق خافت
      'themeColor': const Color(0xFF1E88E5),      // أزرق للـ AppBar
      'imagePath': 'assets/images/numbers.png',
    },
    {
      'title': 'Colors',
      'lessonsCount': 8,
      'backgroundColor': const Color(0xFFE7F7E8), // أخضر خافت
      'themeColor': const Color(0xFF43A047),      // أخضر للـ AppBar
      'imagePath': 'assets/images/colors.png',
    },
    {
      'title': 'Animals',
      'lessonsCount': 6,
      'backgroundColor': const Color(0xFFFCD9ED), // وردي خافت
      'themeColor': const Color(0xFFEC407A),      // وردي للـ AppBar
      'imagePath': 'assets/images/animal_lesson.png',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F7),
      // ── AppBar ──────────────────────────────────────────
      appBar: AppBar(
        title: const Text(
          'Lessons',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E1B4B),
            letterSpacing: 1.1,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1E1B4B)),
          onPressed: widget.onBackTap,
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            

            // ── قائمة كروت الدروس ───────────────────────
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _lessons.length,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (BuildContext context, int index) {
                  final Map<String, dynamic> lesson = _lessons[index];

                  return LessonCardComponent(
                    title: lesson['title'] as String,
                    lessonsCount: lesson['lessonsCount'] as int,
                    backgroundColor: lesson['backgroundColor'] as Color,
                    imagePath: lesson['imagePath'] as String,
                    onTap: () {
                      
                      final List<LessonItem> items =
                          LessonDetailsScreen.getItemsForCategory(
                        lesson['title'] as String,
                      );

                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (BuildContext ctx) => LessonDetailsScreen(
                            categoryTitle: lesson['title'] as String,
                            themeColor: lesson['themeColor'] as Color,
                            items: items,
                            onBackTap: () => Navigator.pop(ctx),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
