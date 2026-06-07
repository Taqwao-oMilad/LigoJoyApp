import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'welcome_screen.dart';
import 'edit_profile_screen.dart';
import 'custom_back_button.dart';
import 'package:app6/services/firebase_service.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onBackTap;
  const ProfileScreen({super.key, this.onBackTap});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String userName = '';
  String userGender = 'boy';
  int userAge = 8;
  int userLevel = 1;
  int userXP = 0;
  int userStars = 0;
  int userBadges = 0;
  int userLessons = 0;
  int selectedAvatarIndex = 0;
  bool _isCompleteHovering = false;

  final List<String> boyAvatars = [
    'assets/images/boy_avatar.jpg',
    'assets/images/boy_avatar2.jpg',
    'assets/images/boy_avatar3.jpg',
  ];
  final List<String> girlAvatars = [
    'assets/images/girl_avatar.jpg',
    'assets/images/girl_avatar2.jpg',
    'assets/images/girl_avatar3.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userName = prefs.getString('userName') ?? 'User';
      userGender = prefs.getString('userGender') ?? 'boy';
      userAge = prefs.getInt('userAge') ?? 8;
      userLevel = prefs.getInt('userLevel') ?? 1;
      userXP = prefs.getInt('userXP') ?? 0;
      userStars = prefs.getInt('userStars') ?? 0;
      userBadges = prefs.getInt('userBadges') ?? 0;
      userLessons = prefs.getInt('userLessons') ?? 0;
      selectedAvatarIndex = prefs.getInt('selectedAvatarIndex') ?? 0;
    });
  }

  Future<void> _addXP(int amount) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userXP += amount;
      int xpNeeded = userLevel * 200;
      if (userXP >= xpNeeded) {
        userLevel += 1;
        userXP -= xpNeeded;
        userBadges += 1;
      }
      userLessons += 1;
      userStars += (amount ~/ 10);
    });
    await prefs.setInt('userXP', userXP);
    await prefs.setInt('userLevel', userLevel);
    await prefs.setInt('userBadges', userBadges);
    await prefs.setInt('userLessons', userLessons);
    await prefs.setInt('userStars', userStars);

    await FirebaseService.saveUserProgress(
      xp: userXP,
      level: userLevel,
      stars: userStars,
      badges: userBadges,
      lessons: userLessons,
    );
  }

  Future<void> _logout() async {
    // نافذة تأكيد
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        title: const Text(
          'Sign Out',
          style: TextStyle(
              color: Color(0xFF1A1A5E), fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: Color(0xFF4A4A7A)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign Out',
                style: TextStyle(
                    color: Color(0xFF6C5CE7),
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await FirebaseService.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        (route) => false,
      );
    }
  }

  Future<void> _goToEditProfile() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
    if (result == true) await _loadUserData();
  }

  int get xpNeeded => userLevel * 200;
  double get xpProgress => userXP / xpNeeded;

  String get avatarUrl {
    final list = userGender == 'boy' ? boyAvatars : girlAvatars;
    final safeIndex = selectedAvatarIndex.clamp(0, list.length - 1);
    return list[safeIndex];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),

              // ── Top Bar بدون logout icon ──
              Row(
                children: [
                  CustomBackButton(onTap: widget.onBackTap),
                  const Spacer(),
                  const Text(
                    'Profile',
                    style: TextStyle(
                      color: Color(0xFF1A1A5E),
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 44),
                ],
              ),

              const SizedBox(height: 12),

              // ── الصورة الشخصية ──
              _buildAvatar(),
              const SizedBox(height: 10),

              // ── الاسم ──
              Text(
                userName,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A5E),
                ),
              ),

              Text(
                'Level $userLevel  •  Age $userAge',
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),

              // ── شريط XP ──
              _buildXPBar(),
              const SizedBox(height: 14),

              // ── الإحصائيات ──
              Row(
                children: [
                  _buildStatCard(userStars.toString(), 'Stars',
                      Icons.star, const Color(0xFF6C5CE7)),
                  const SizedBox(width: 8),
                  _buildStatCard(userBadges.toString(), 'Badges',
                      Icons.emoji_events, const Color(0xFF6C5CE7)),
                  const SizedBox(width: 8),
                  _buildStatCard(userLessons.toString(), 'Lessons',
                      Icons.menu_book, const Color(0xFF6C5CE7)),
                ],
              ),
              const SizedBox(height: 14),

              // ── Edit Profile ──
              _buildMenuItem(
                  Icons.person_outline, 'Edit Profile', _goToEditProfile),
              const SizedBox(height: 10),

              // ── Sign Out (بدل Parents Area و Settings) ──
              _buildSignOutCard(),

              const SizedBox(height: 14),

              // ── زر Complete Lesson ──
              _buildCompleteLessonButton(),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  // ── Sign Out Card ───────────────────────────────────────────
  Widget _buildSignOutCard() {
    return GestureDetector(
      onTap: _logout,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEEE),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.logout,
                  color: Color(0xFFE53E3E), size: 22),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                'Sign Out',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A5E)),
              ),
            ),
            const Icon(Icons.chevron_right,
                color: Color(0xFFE53E3E), size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: userGender == 'boy'
              ? [
                  const Color(0xFF8B5CF6).withOpacity(0.2),
                  const Color(0xFF6C5CE7).withOpacity(0.3),
                ]
              : [
                  const Color(0xFFA78BFA).withOpacity(0.2),
                  const Color(0xFF8B5CF6).withOpacity(0.3),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: userGender == 'boy'
              ? const Color(0xFF6C5CE7)
              : const Color(0xFF8B5CF6),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C5CE7).withOpacity(0.25),
            blurRadius: 20,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          avatarUrl,
          fit: BoxFit.cover,
          width: 110,
          height: 110,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFFEDE9FE),
            child: Icon(
              userGender == 'boy' ? Icons.boy : Icons.girl,
              size: 55,
              color: const Color(0xFF6C5CE7),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildXPBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: xpProgress,
              minHeight: 10,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF6C5CE7)),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$userXP / $xpNeeded XP',
            style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildCompleteLessonButton() {
    return MouseRegion(
      onEnter: (_) => setState(() => _isCompleteHovering = true),
      onExit: (_) => setState(() => _isCompleteHovering = false),
      child: GestureDetector(
        onTap: () => _addXP(50),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isCompleteHovering
                  ? [const Color(0xFFFFE55C), const Color(0xFFFFC833)]
                  : [const Color(0xFFFFD93D), const Color(0xFFFFB800)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFB800)
                    .withOpacity(_isCompleteHovering ? 0.6 : 0.4),
                blurRadius: _isCompleteHovering ? 15 : 10,
                spreadRadius: _isCompleteHovering ? 2 : 1,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          transform: Matrix4.identity()
            ..translate(0.0, _isCompleteHovering ? -2.0 : 0.0, 0.0),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, color: Color(0xFF4A3B14), size: 22),
              SizedBox(width: 8),
              Text(
                'Complete Lesson (+50 XP)',
                style: TextStyle(
                  color: Color(0xFF4A3B14),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
      String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color)),
            const SizedBox(height: 2),
            Text(label,
                style:
                    TextStyle(fontSize: 13, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
      IconData icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF6C5CE7), size: 26),
            const SizedBox(width: 14),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A5E))),
            ),
            const Icon(Icons.chevron_right,
                color: Color(0xFF6C5CE7), size: 24),
          ],
        ),
      ),
    );
  }
}