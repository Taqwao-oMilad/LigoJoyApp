import 'package:flutter/material.dart';
import 'package:app6/models/student.dart';
import 'package:app6/screens/Lessons_screen.dart';
import 'package:app6/screens/Games_screen.dart';
import 'package:app6/screens/stories_screen.dart';
import 'package:app6/screens/profile_screen.dart';
import 'package:app6/screens/balloons_screen.dart';
import 'package:app6/screens/puzzle_screen.dart';
import 'package:app6/screens/quiz_screen.dart';
import 'package:app6/widget/category_card_component.dart';
import 'package:app6/widget/playful_bottom_bar.dart';
import '../widget/core/global_audio_helper.dart';

class HomeScreen extends StatefulWidget {
  final Student? student;
  const HomeScreen({super.key, this.student});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool _isMusicPlaying = false;
  final _audio = GlobalAudioHelper();

  // ── Data ──────────────────────────────────────────────────────
  static const _exploreItems = <Map<String, dynamic>>[
    {
      'title': 'Letters',
      'subtitle': 'Listen & learn\nquickly',
      'color': Color(0xFFFFF1D6),
      'textColor': Color(0xFF5B3418),
      'iconColor': Color(0xFFF5B301),
      'image': 'assets/images/letters.png',
    },
    {
      'title': 'Numbers',
      'subtitle': 'Discover the world\nof numbers',
      'color': Color(0xFFE7F2FF),
      'textColor': Color(0xFF1F3F73),
      'iconColor': Color(0xFF2A8AF7),
      'image': 'assets/images/numbers.png',
    },
    {
      'title': 'Colors',
      'subtitle': "Let's see beautiful\ncolors",
      'color': Color(0xFFE7F7E8),
      'textColor': Color(0xFF215C2B),
      'iconColor': Color(0xFF70E000),
      'image': 'assets/images/colors.png',
    },
  ];

  static const _funItems = <Map<String, dynamic>>[
    {
      'title': 'Games',
      'subtitle': 'Play & learn\ntogether',
      'color': Color(0xFFF0E5FF),
      'textColor': Color(0xFF4A296F),
      'iconColor': Color(0xFF8B5CF6),
      'image': 'assets/images/game.png',
    },
    {
      'title': 'Activities',
      'subtitle': 'Creative\nchallenges',
      'color': Color(0xFFFFE3EF),
      'textColor': Color(0xFF7A1F4E),
      'iconColor': Color(0xFFEC4899),
      'image': 'assets/images/Activities.png',
    },
    {
      'title': 'Challenges',
      'subtitle': 'Prove your\nskills',
      'color': Color(0xFFFFF0D8),
      'textColor': Color(0xFF7A4318),
      'iconColor': Color(0xFFF59E0B),
      'image': 'assets/images/challenge.png',
    },
  ];

  static const _storyItems = <Map<String, dynamic>>[
    {
      'title': 'The Lion and the Mouse',
      'color': Color(0xFFEAF7E5),
      'textColor': Color(0xFF204A20),
      'iconColor': Color(0xFF59C34A),
      'image': 'assets/images/lion and the mouse.png',
    },
    {
      'title': 'Goldilocks and the Three Bears',
      'color': Color(0xFFFFF2D9),
      'textColor': Color(0xFF6A3E11),
      'iconColor': Color(0xFFF59E0B),
      'image': 'assets/images/Goldilocks.png',
    },
    {
      'title': 'The Tortoise and the Hare',
      'color': Color(0xFFE6F0FF),
      'textColor': Color(0xFF1E3A8A),
      'iconColor': Color(0xFF3B82F6),
      'image': 'assets/images/the Tortoise & the Hare.png',
    },
  ];

  // ✅ أضفنا 'screen' لكل لعبة
  static const _playItems = <Map<String, dynamic>>[
    {
      'title': 'Match the Pairs',
      'color': Color(0xFFFCE7E7),
      'buttonColor': Color(0xFF7C3AED),
      'image': 'assets/images/Match_the_pairs.png',
      'screen': 'puzzle',
    },
    {
      'title': 'Pop Balloon',
      'color': Color(0xFFFFF1D6),
      'buttonColor': Color(0xFF7C3AED),
      'image': 'assets/images/pop_the_balloon.png',
      'screen': 'balloon',
    },
    {
      'title': 'Quiz Time',
      'color': Color(0xFFF0E5FF),
      'buttonColor': Color(0xFF7C3AED),
      'image': 'assets/images/Quiz.png',
      'screen': 'quiz',
    },
  ];

  // ── Navigation Control ──────────────────────────────────────
  void _onTabChanged(int index) {
    setState(() => _selectedIndex = index);
  }

  // ── Build ───────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FC),
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _buildHomeDashboard(),
            LessonsScreen(
              onBackTap: () => _onTabChanged(0),
            ),
            GamesScreen(
              onBackTap: () {
                setState(() => _selectedIndex = 0);
              },
            ),
            const StoriesScreen(),
            ProfileScreen(
              onBackTap: () => _onTabChanged(0),
            ),
          ],
        ),
      ),
      bottomNavigationBar: PlayfulBottomBar(
        selectedIndex: _selectedIndex,
        onTabSelected: _onTabChanged,
      ),
    );
  }

  // ───────────────────────────────────────────────────────────
  // 🏡 Dashboard
  // ───────────────────────────────────────────────────────────
  Widget _buildHomeDashboard() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            _buildTopBar(),
            const SizedBox(height: 14),
            _buildHeaderCard(),
            const SizedBox(height: 18),

            _sectionHeader("Let's Explore", onViewAll: () => _onTabChanged(1)),
            const SizedBox(height: 14),
            _categoryListSection(
              _exploreItems,
              onItemTap: () => _onTabChanged(1),
            ),
            const SizedBox(height: 20),

            _sectionHeader("Let's Have Fun", onViewAll: () => _onTabChanged(2)),
            const SizedBox(height: 14),
            _categoryListSection(_funItems, onItemTap: () => _onTabChanged(2)),
            const SizedBox(height: 20),

            _sectionHeader(
              'Discover Our Stories',
              onViewAll: () => _onTabChanged(3),
            ),
            const SizedBox(height: 14),
            _categoryListSection(
              _storyItems,
              onItemTap: () => _onTabChanged(3),
            ),
            const SizedBox(height: 20),

            _sectionHeader("Let's Explore More"),
            const SizedBox(height: 14),
            _buildPlaySection(),
            const SizedBox(height: 18),

            _buildDiscoverBanner(),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }

  // ───────────────────────────────────────────────────────────
  // 🔝 Top Bar
  // ───────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          height: 65,
          width: 220,
          child: ClipRect(
            child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
          ),
        ),
        GestureDetector(
          onTap: () async {
            await _audio.toggleBackgroundMusic();
            setState(() => _isMusicPlaying = _audio.isMusicPlaying);
          },
          child: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x0F000000),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.volume_up_rounded,
              size: 22,
              color: _isMusicPlaying
                  ? const Color(0xFFFFD93D)
                  : const Color(0xFF7C3AED),
            ),
          ),
        ),
      ],
    );
  }

  // 🟣 Header Card
  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      height: 126,
      decoration: const BoxDecoration(
        color: Color(0xFF6E4DE6),
        borderRadius: BorderRadius.all(Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: Color(0x2E6E4DE6),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: 18,
              top: 18,
              bottom: 18,
              right: 140,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.student != null
                      ? 'Hi, ${widget.student!.name}!'
                      : 'Hi, Little Learner!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Let's learn something new today!",
                  style: TextStyle(
                    color: Color(0xEBFFFFFF),
                    fontSize: 16,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: -15,
            bottom: -29,
            child: SafeImage(path: 'assets/images/boy_header.png', height: 188),
          ),
        ],
      ),
    );
  }

  // 📌 Section Header
  Widget _sectionHeader(String title, {VoidCallback? onViewAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1F2140),
          ),
        ),
        if (onViewAll != null)
          GestureDetector(
            onTap: onViewAll,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Text(
                'View All >',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6E4DE6),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // 🔄 Reusable Category List
  Widget _categoryListSection(
    List<Map<String, dynamic>> items, {
    VoidCallback? onItemTap,
  }) {
    return SizedBox(
      height: 203,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) => CategoryCardComponent(
          title: items[i]['title'] as String,
          subtitle: items[i]['subtitle'] as String?,
          color: items[i]['color'] as Color,
          textColor: items[i]['textColor'] as Color,
          iconColor: items[i]['iconColor'] as Color,
          image: items[i]['image'] as String,
          width: 150,
          onTap: onItemTap,
        ),
      ),
    );
  }

  // 🎯 Play Section
  Widget _buildPlaySection() {
    return SizedBox(
      height: 170,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: _playItems.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) => _playCard(_playItems[i]),
      ),
    );
  }

  // ✅ التعديل هنا — زر Play يفتح الشاشة الصحيحة
  Widget _playCard(Map<String, dynamic> item) {
    return Container(
      width: 110,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: item['color'] as Color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x0A000000)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          SafeImage(path: item['image'] as String, height: 55),
          const SizedBox(height: 10),
          Text(
            item['title'] as String,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1F2140),
            ),
          ),
          const Spacer(),
          // ✅ زر Play يفتح الشاشة المناسبة
          GestureDetector(
            onTap: () {
              final screen = item['screen'] as String;
              if (screen == 'puzzle') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PuzzleScreen()),
                );
              } else if (screen == 'balloon') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BalloonsScreen()),
                );
              } else if (screen == 'quiz') {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => QuizScreen(
        items: const [],
        themeColor: const Color(0xFF8B5CF6),
      ),
    ),
  );
}
            },
            child: Container(
              width: 58,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: item['buttonColor'] as Color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Play',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

 // 🔍 Discover Banner
Widget _buildDiscoverBanner() {
  return GestureDetector(
    onTap: () {
      _onTabChanged(3);
    },
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: const BoxDecoration(
        color: Color(0xFFF1E8FF),
        borderRadius: BorderRadius.all(Radius.circular(22)),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: const BoxDecoration(
              color: Color(0xFFF1E8FF),
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(1),
              child: Image.asset(
                'assets/images/search.png',
                fit: BoxFit.contain,
              ),
            ),
          ),

          const SizedBox(width: 14),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Discover more stories',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4B35B7),
                  ),
                ),

                SizedBox(height: 4),

                Text(
                  'New adventures await you!',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF3D3D5C),
                  ),
                ),
              ],
            ),
          ),

          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFF7C3AED),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 18,
              color: Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}
}
