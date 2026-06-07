import 'package:app6/screens/puzzle_screen.dart';
import 'package:flutter/material.dart';
import '../widget/game_card_component.dart';
import 'lesson_details_screen.dart';
import 'quiz_screen.dart';
import 'balloons_screen.dart';

class GameModel {
  final String title;
  final String description;
  final String imagePath;
  final Color cardColor;
  final Color shadowColor;

  const GameModel({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.cardColor,
    required this.shadowColor,
  });
}

class GamesScreen extends StatefulWidget {
  final VoidCallback onBackTap;

  const GamesScreen({super.key, required this.onBackTap});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  // ── 🎨 جميع البطاقات باللون الأزرق الهادئ ──
  static const List<GameModel> _games = [
    GameModel(
      title: 'Puzzle',
      description: 'Put the pieces\ntogether and\nsee the picture!',
      imagePath: 'assets/images/puzzle_banner.jpg',
      cardColor: Color(0xFF5B8DEF), // أزرق هادئ متناسق
      shadowColor: Color(0xFF3A6BD0), // ظل أزرق داكن
    ),
    GameModel(
      title: 'Pop Balloons',
      description: 'Pop the balloons and collect\nthe stars!',
      imagePath: 'assets/images/balloons_banner.jpg',
      cardColor: Color(0xFF5B8DEF), // نفس الأزرق الهادئ
      shadowColor: Color(0xFF3A6BD0), // نفس الظل
    ),
    GameModel(
      title: 'Quiz Time',
      description: 'Answer fun\nquestions and\nearn rewards!',
      imagePath: 'assets/images/quiz_banner.jpg',
      cardColor: Color(0xFF5B8DEF), // نفس الأزرق الهادئ
      shadowColor: Color(0xFF3A6BD0), // نفس الظل
    ),
  ];

  void _onPuzzleTap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PuzzleScreen()),
    );
  }

  void _onBalloonsTap() {
    Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const BalloonsScreen()),
  );
  }

  void _onQuizTap() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => QuizScreen(
          items: LessonDetailsScreen.alphabetItems, // أو أي قائمة أخرى
          themeColor: const Color(0xFF7C4DFF), // themeColor من GamesScreen
          categoryTitle: 'Alphabet Quiz', // اختياري
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          // أنيميشن دخول من الأسفل للأعلى
          return SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0.0, 1.0),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F0FE),
      appBar: _buildAppBar(),
      body: _buildGamesList(),
    );
  }

 PreferredSizeWidget _buildAppBar() {
  return AppBar(
    backgroundColor: const Color(0xFFE8F0FE),
    elevation: 0,
    centerTitle: true,
    leading: Padding(
      padding: const EdgeInsets.only(left: 6.0),
      child: GestureDetector(
        onTap: widget.onBackTap,
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Color(0xFFFFFFFF),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 8.0,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFF5B8DEF),
            size: 22,
          ),
        ),
      ),
    ),
    title: const Text(
      'Games',
      style: TextStyle(
        color: Color(0xFF2C5AA0),
        fontSize: 26,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.3,
      ),
    ),
  );
}

  Widget _buildGamesList() {
    final List<VoidCallback> handlers = [
      _onPuzzleTap,
      _onBalloonsTap,
      _onQuizTap,
    ];

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 12, bottom: 24),
      itemCount: _games.length,
      itemBuilder: (BuildContext context, int index) {
        final GameModel game = _games[index];
        return GameCardComponent(
          title: game.title,
          description: game.description,
          imagePath: game.imagePath,
          cardColor: game.cardColor,
          shadowColor: game.shadowColor,
          onTap: handlers[index],
        );
      },
    );
  }
}
