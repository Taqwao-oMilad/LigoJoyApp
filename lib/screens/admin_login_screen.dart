import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';
import '../widget/app_field.dart';
import '../widget/gender_field.dart';


class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading           = false;
  bool _titleHover          = false;
  bool _subtitleHover       = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email    = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      _showError('Please enter email and password.');
      return;
    }
    setState(() => _isLoading = true);
    final error = await FirebaseService.adminLogin(
        email: email, password: password);
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (error != null) {
      _showError(error);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AdminDashboard()),
      );
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFFE53E3E),
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/admin_bg.jpg',
            fit: BoxFit.cover,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF1A1A5E).withOpacity(0.55),
                  const Color(0xFF1A1A5E).withOpacity(0.75),
                  const Color(0xFF0D0B2E).withOpacity(0.92),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF6C5CE7),
                                Color(0xFF8B5CF6),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6C5CE7)
                                    .withOpacity(0.55),
                                blurRadius: 30,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                        ),
                        Image.asset(
                          'assets/images/admin_logo.png',
                          width: 80,
                          height: 80,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.admin_panel_settings,
                            color: Colors.white,
                            size: 50,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    MouseRegion(
                      onEnter: (_) =>
                          setState(() => _titleHover = true),
                      onExit: (_) =>
                          setState(() => _titleHover = false),
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: _titleHover ? 30 : 28,
                          fontWeight: FontWeight.w800,
                          shadows: [
                            Shadow(
                              color: _titleHover
                                  ? const Color(0xFF6C5CE7).withOpacity(0.9)
                                  : const Color(0xFF6C5CE7).withOpacity(0.5),
                              blurRadius: _titleHover ? 20 : 12,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Text(
                          'Admin Dashboard',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    MouseRegion(
                      onEnter: (_) =>
                          setState(() => _subtitleHover = true),
                      onExit: (_) =>
                          setState(() => _subtitleHover = false),
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 180),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: _subtitleHover ? 16 : 15,
                          fontWeight: FontWeight.w500,
                          shadows: [
                            Shadow(
                              color: _titleHover
                                  ? const Color(0xFF6C5CE7).withOpacity(0.7)
                                  : const Color(0xFF6C5CE7).withOpacity(0.4),
                              blurRadius: _subtitleHover ? 14 : 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Text(
                          'Sign in to manage students',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    AppField(
                      controller: _emailController,
                      hintText: 'Admin Email',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      fillColor: Colors.white,
                    ),
                    const SizedBox(height: 16),
                    AppField(
                      controller: _passwordController,
                      hintText: 'Password',
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      fillColor: Colors.white,
                    ),
                    const SizedBox(height: 32),
                    _isLoading
                        ? const CircularProgressIndicator(
                            color: Color(0xFF6C5CE7))
                        : GestureDetector(
                            onTap: _login,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 18),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF6C5CE7),
                                    Color(0xFF8B5CF6),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF6C5CE7)
                                        .withOpacity(0.5),
                                    blurRadius: 20,
                                    offset: const Offset(0, 7),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Text(
                                  'Sign In',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                    const SizedBox(height: 20),
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text(
                          '← Back to Login',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            shadows: [
                              Shadow(
                                color: Color(0xFF6C5CE7),
                                blurRadius: 10,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// 🏠 Admin Dashboard
// ════════════════════════════════════════════════════════════════
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
  final confirm = await _ConfirmDialog.show(
    context,
    title: 'Sign Out',
    message: 'Are you sure you want to sign out?',
    confirmLabel: 'Sign Out',
    confirmColor: const Color(0xFFE53E3E),
  );
  if (confirm != true) return;
  await FirebaseService.logout();
  if (mounted) {
    Navigator.pop(context); // ✅ يرجع لشاشة Admin Login
  }
}
  void _openAddUser() => _UserFormSheet.show(context);
  void _openEditUser(String uid, Map<String, dynamic> data) =>
      _UserFormSheet.show(context, uid: uid, existingData: data);

  Future<void> _deleteUser(String uid, String name) async {
    final confirm = await _ConfirmDialog.show(
      context,
      title: 'Delete Student',
      message: 'Delete "$name"? This cannot be undone.',
      confirmLabel: 'Delete',
      confirmColor: const Color(0xFFE53E3E),
    );
    if (confirm != true) return;
    final ok = await FirebaseService.adminDeleteUser(uid);
    _snack(ok ? 'Student deleted.' : 'Failed.', isError: !ok);
  }

  void _openAddLesson() => _LessonFormSheet.show(context);
  void _openEditLesson(String lid, Map<String, dynamic> data) =>
      _LessonFormSheet.show(context, lessonId: lid, existingData: data);

  Future<void> _deleteLesson(String lid, String title) async {
    final confirm = await _ConfirmDialog.show(
      context,
      title: 'Delete Lesson',
      message: 'Delete "$title"? This cannot be undone.',
      confirmLabel: 'Delete',
      confirmColor: const Color(0xFFE53E3E),
    );
    if (confirm != true) return;
    final ok = await FirebaseService.adminDeleteLesson(lid);
    _snack(ok ? 'Lesson deleted.' : 'Failed.', isError: !ok);
  }

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor:
          isError ? const Color(0xFFE53E3E) : const Color(0xFF6C5CE7),
      behavior: SnackBarBehavior.floating,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FF),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildStatsBar(),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildStudentsTab(),
                  _buildLessonsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 10, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF6C5CE7), Color(0xFF5B21B6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/admin_logo.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.admin_panel_settings,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Admin Dashboard',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800)),
                Text('LingoJoy Management',
                    style: TextStyle(
                        color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            onPressed: _logout,
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.logout,
                  color: Colors.white, size: 20),
            ),
            tooltip: 'Sign Out',
          ),
        ],
      ),
    );
  }

  Widget _buildStatsBar() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseService.getAllUsersStream(),
      builder: (context, snap) {
        final docs  = snap.data?.docs ?? [];
        final total = docs.length;
        final boys  = docs
            .where((d) => (d.data() as Map)['gender'] == 'boy')
            .length;
        final girls = docs
            .where((d) => (d.data() as Map)['gender'] == 'girl')
            .length;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Row(
            children: [
              _StatChip(
                  imagePath: 'assets/images/total_students.png',
                  label: 'Total',
                  value: '$total',
                  color: const Color(0xFF6C5CE7)),
              const SizedBox(width: 20),
              _StatChip(
                  imagePath: 'assets/images/boy_icon.png',
                  label: 'Boys',
                  value: '$boys',
                  color: const Color(0xFF3B82F6)),
              const SizedBox(width: 10),
              _StatChip(
                  imagePath: 'assets/images/girl_icon.png',
                  label: 'Girls',
                  value: '$girls',
                  color: const Color(0xFFEC4899)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF6C5CE7).withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 3))
        ],
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF6C5CE7), Color(0xFF8B5CF6)]),
          borderRadius: BorderRadius.circular(12),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.grey,
        labelStyle:
            const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        dividerColor: Colors.transparent,
        tabs: const [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_alt_outlined, size: 18),
                SizedBox(width: 6),
                Text('Students'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.menu_book_rounded, size: 18),
                SizedBox(width: 6),
                Text('Lessons'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return AnimatedBuilder(
      animation: _tabController,
      builder: (_, __) {
        final isStudents = _tabController.index == 0;
        return FloatingActionButton.extended(
          onPressed: isStudents ? _openAddUser : _openAddLesson,
          backgroundColor: const Color(0xFF6C5CE7),
          elevation: 6,
          icon: Icon(
              isStudents
                  ? Icons.person_add_alt_1
                  : Icons.add_circle_outline,
              color: Colors.white),
          label: Text(
            isStudents ? 'Add Student' : 'Add Lesson',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600),
          ),
        );
      },
    );
  }

  Widget _buildStudentsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: _SearchBox(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseService.getAllUsersStream(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF6C5CE7)));
              }
              if (snap.hasError) {
                return Center(child: Text('Error: ${snap.error}'));
              }
              final docs = snap.data?.docs ?? [];
              final filtered = _searchQuery.isEmpty
                  ? docs
                  : docs.where((d) {
                      final n = ((d.data() as Map)['nameDisplay'] ?? '')
                          .toString()
                          .toLowerCase();
                      return n.contains(_searchQuery.toLowerCase());
                    }).toList();
              if (filtered.isEmpty) {
                return _EmptyState(
                  icon: Icons.people_outline,
                  message: _searchQuery.isEmpty
                      ? 'No students yet.'
                      : 'No results for "$_searchQuery".',
                  hint: _searchQuery.isEmpty
                      ? 'Tap + Add Student to get started.'
                      : null,
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                itemCount: filtered.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final doc  = filtered[i];
                  final data = doc.data() as Map<String, dynamic>;
                  return _StudentCard(
                    uid: doc.id,
                    data: data,
                    onEdit: () => _openEditUser(doc.id, data),
                    onDelete: () => _deleteUser(
                        doc.id,
                        data['nameDisplay'] ??
                            data['name'] ??
                            'Unknown'),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLessonsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseService.getAllLessonsStream(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
              child:
                  CircularProgressIndicator(color: Color(0xFF6C5CE7)));
        }
        if (snap.hasError) {
          return Center(child: Text('Error: ${snap.error}'));
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return _EmptyState(
            icon: Icons.menu_book_outlined,
            message: 'No lessons yet.',
            hint: 'Tap + Add Lesson to get started.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
          itemCount: docs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final doc  = docs[i];
            final data = doc.data() as Map<String, dynamic>;
            return _LessonCard(
              lessonId: doc.id,
              data: data,
              onEdit: () => _openEditLesson(doc.id, data),
              onDelete: () =>
                  _deleteLesson(doc.id, data['title'] ?? 'Lesson'),
            );
          },
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════
// 🃏 Student Card
// ════════════════════════════════════════════════════════════════
class _StudentCard extends StatelessWidget {
  final String uid;
  final Map<String, dynamic> data;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _StudentCard({
    required this.uid,
    required this.data,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final name        = data['nameDisplay'] ?? data['name'] ?? 'Unknown';
    final age         = data['age']?.toString() ?? '?';
    final gender      = data['gender'] ?? 'boy';
    final level       = data['level']?.toString() ?? '1';
    final stars       = data['stars']?.toString() ?? '0';
    final avatarIndex = data['avatarIndex'] as int? ?? 0;

    final isBoy = gender == 'boy';

    final boyAvatars  = [
      'assets/images/boy_avatar.jpg',
      'assets/images/boy_avatar2.jpg',
      'assets/images/boy_avatar3.jpg',
    ];
    final girlAvatars = [
      'assets/images/girl_avatar.jpg',
      'assets/images/girl_avatar2.jpg',
      'assets/images/girl_avatar3.jpg',
    ];
    final list       = isBoy ? boyAvatars : girlAvatars;
    final safeIndex  = avatarIndex.clamp(0, list.length - 1);
    final avatarPath = list[safeIndex];

    final borderColor = const Color(0xFF6C5CE7);
    final bgColor = const Color(0xFFF3F0FF);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF6C5CE7).withOpacity(0.12),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: bgColor,
              border: Border.all(color: borderColor, width: 2.5),
              boxShadow: [
                BoxShadow(
                    color: borderColor.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3))
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                avatarPath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  isBoy ? Icons.boy : Icons.girl,
                  color: borderColor,
                  size: 32,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A5E))),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 5,
                  runSpacing: 4,
                  children: [
                    _InfoBadge(
                        icon: Icons.cake_outlined,
                        label: 'Age $age',
                        color: const Color(0xFF6C5CE7)),
                    _InfoBadge(
                        icon: Icons.military_tech_outlined,
                        label: 'Lvl $level',
                        color: const Color(0xFFF59E0B)),
                    _InfoBadge(
                        icon: Icons.star_outline,
                        label: '$stars ⭐',
                        color: const Color(0xFFFFB800)),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              _ActionBtn(
                  icon: Icons.edit_outlined,
                  color: const Color(0xFF6C5CE7),
                  onTap: onEdit),
              const SizedBox(height: 6),
              _ActionBtn(
                  icon: Icons.delete_outline,
                  color: const Color(0xFFE53E3E),
                  onTap: onDelete),
            ],
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// 📖 Lesson Card
// ════════════════════════════════════════════════════════════════
class _LessonCard extends StatelessWidget {
  final String lessonId;
  final Map<String, dynamic> data;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _LessonCard({
    required this.lessonId,
    required this.data,
    required this.onEdit,
    required this.onDelete,
  });

  static const Map<String, Color> _catColors = {
    'Beginner':     Color(0xFF10B981),
    'Intermediate': Color(0xFFF59E0B),
    'Advanced':     Color(0xFFEF4444),
    'All':          Color(0xFF6C5CE7),
  };

  @override
  Widget build(BuildContext context) {
    final title    = data['title'] ?? 'Untitled';
    final category = data['category'] ?? 'All';
    final count    = data['lessonsCount']?.toString() ?? '0';
    final catColor = _catColors[category] ?? const Color(0xFF6C5CE7);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF6C5CE7).withOpacity(0.12),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: catColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: catColor.withOpacity(0.3), width: 1.5),
            ),
            child: Icon(Icons.menu_book_rounded,
                color: catColor, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A5E))),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: catColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(category,
                          style: TextStyle(
                              fontSize: 11,
                              color: catColor,
                              fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 8),
                    _InfoBadge(
                        icon: Icons.layers_outlined,
                        label: '$count items',
                        color: const Color(0xFF6C5CE7)),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              _ActionBtn(
                  icon: Icons.edit_outlined,
                  color: const Color(0xFF6C5CE7),
                  onTap: onEdit),
              const SizedBox(height: 6),
              _ActionBtn(
                  icon: Icons.delete_outline,
                  color: const Color(0xFFE53E3E),
                  onTap: onDelete),
            ],
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// 📋 User Form Sheet
// ════════════════════════════════════════════════════════════════
class _UserFormSheet extends StatefulWidget {
  final String? uid;
  final Map<String, dynamic>? existingData;

  const _UserFormSheet({this.uid, this.existingData});

  static void show(BuildContext ctx,
      {String? uid, Map<String, dynamic>? existingData}) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _UserFormSheet(uid: uid, existingData: existingData),
    );
  }

  @override
  State<_UserFormSheet> createState() => _UserFormSheetState();
}

class _UserFormSheetState extends State<_UserFormSheet> {
  late TextEditingController _nameCtrl;
  late TextEditingController _ageCtrl;
  late TextEditingController _passCtrl;
  String? _gender;
  bool _loading = false;

  bool get isEdit => widget.uid != null;

  @override
  void initState() {
    super.initState();
    final d = widget.existingData;
    _nameCtrl = TextEditingController(
        text: d?['nameDisplay'] ?? d?['name'] ?? '');
    _ageCtrl  = TextEditingController(text: d?['age']?.toString() ?? '');
    _passCtrl = TextEditingController();
    _gender   = d?['gender'];
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final ageS = _ageCtrl.text.trim();
    if (name.isEmpty || ageS.isEmpty || _gender == null) {
      _snack('Please fill in all fields.', isError: true);
      return;
    }
    final age = int.tryParse(ageS);
    if (age == null) {
      _snack('Invalid age.', isError: true);
      return;
    }
    setState(() => _loading = true);

    if (isEdit) {
      final upd = <String, dynamic>{
        'nameDisplay': name,
        'age': age,
        'gender': _gender!,
      };
      if (_passCtrl.text.isNotEmpty) upd['password'] = _passCtrl.text;
      final ok = await FirebaseService.adminUpdateUser(
          uid: widget.uid!, data: upd);
      if (mounted) {
        setState(() => _loading = false);
        Navigator.pop(context);
        _snack(ok ? 'Updated successfully.' : 'Update failed.',
            isError: !ok);
      }
    } else {
      if (_passCtrl.text.isEmpty) {
        setState(() => _loading = false);
        _snack('Please enter a password.', isError: true);
        return;
      }
      final err = await FirebaseService.adminAddUser(
          name: name,
          age: age,
          gender: _gender!,
          password: _passCtrl.text);
      if (mounted) {
        setState(() => _loading = false);
        Navigator.pop(context);
        _snack(err == null ? 'Student added.' : err,
            isError: err != null);
      }
    }
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor:
          isError ? const Color(0xFFE53E3E) : const Color(0xFF6C5CE7),
      behavior: SnackBarBehavior.floating,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return _BottomSheetWrapper(
      title: isEdit ? 'Edit Student' : 'Add New Student',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppField(
              controller: _nameCtrl,
              hintText: 'Student Name',
              prefixIcon: Icons.person_outline),
          const SizedBox(height: 12),
          AppField(
              controller: _ageCtrl,
              hintText: 'Student Age',
              prefixIcon: Icons.cake_outlined,
              keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          GenderField(
              selectedGender: _gender,
              onChanged: (v) => setState(() => _gender = v)),
          const SizedBox(height: 12),
          AppField(
              controller: _passCtrl,
              hintText: isEdit
                  ? 'New Password (leave blank to keep)'
                  : 'Password',
              prefixIcon: Icons.lock_outline,
              isPassword: true),
          const SizedBox(height: 24),
          _SheetSaveButton(
            isLoading: _loading,
            label: isEdit ? 'Save Changes' : 'Add Student',
            onTap: _save,
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// 📚 Lesson Form Sheet  ← التعديل هنا
// ════════════════════════════════════════════════════════════════
class _LessonFormSheet extends StatefulWidget {
  final String? lessonId;
  final Map<String, dynamic>? existingData;

  const _LessonFormSheet({this.lessonId, this.existingData});

  static void show(BuildContext ctx,
      {String? lessonId, Map<String, dynamic>? existingData}) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LessonFormSheet(
          lessonId: lessonId, existingData: existingData),
    );
  }

  @override
  State<_LessonFormSheet> createState() => _LessonFormSheetState();
}

class _LessonFormSheetState extends State<_LessonFormSheet> {
  late TextEditingController _titleCtrl;
  late TextEditingController _countCtrl;
  late TextEditingController _descCtrl;
  String _category = 'Beginner';
  bool _loading    = false;

  bool get isEdit => widget.lessonId != null;

  static const List<String> _categories = [
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  // ✅ قائمة عناوين الدروس الثابتة
  static const List<String> _lessonTitles = [
    'Letters',
    'Numbers',
    'Colors',
    'Animals',
  ];

  @override
  void initState() {
    super.initState();
    final d = widget.existingData;
    _countCtrl = TextEditingController(
        text: d?['lessonsCount']?.toString() ?? '');
    _descCtrl  = TextEditingController(text: d?['description'] ?? '');
    _category  = d?['category'] ?? 'Beginner';

    // ✅ تعيين العنوان الافتراضي: إذا كان موجوداً في القائمة استخدمه، وإلا استخدم 'Letters'
    final existingTitle = d?['title'] ?? '';
    _titleCtrl = TextEditingController(
      text: _lessonTitles.contains(existingTitle) ? existingTitle : 'Letters',
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _countCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title  = _titleCtrl.text.trim();
    final countS = _countCtrl.text.trim();
    if (title.isEmpty) {
      _snack('Please select a lesson title.', isError: true);
      return;
    }
    final count = int.tryParse(countS) ?? 0;

    setState(() => _loading = true);

    final lessonData = {
      'title':        title,
      'category':     _category,
      'lessonsCount': count,
      'description':  _descCtrl.text.trim(),
    };

    bool ok;
    if (isEdit) {
      ok = await FirebaseService.adminUpdateLesson(
          lessonId: widget.lessonId!, data: lessonData);
    } else {
      ok = await FirebaseService.adminAddLesson(data: lessonData);
    }

    if (mounted) {
      setState(() => _loading = false);
      Navigator.pop(context);
      _snack(
        ok ? (isEdit ? 'Lesson updated.' : 'Lesson added.') : 'Failed.',
        isError: !ok,
      );
    }
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor:
          isError ? const Color(0xFFE53E3E) : const Color(0xFF6C5CE7),
      behavior: SnackBarBehavior.floating,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return _BottomSheetWrapper(
      title: isEdit ? 'Edit Lesson' : 'Add New Lesson',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          // ✅ Dropdown لاختيار عنوان الدرس (بدل AppField)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: const Color(0xFF6C5CE7).withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 3))
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.title, color: Color(0xFF6C5CE7)),
                const SizedBox(width: 12),
                const Text('Lesson:',
                    style: TextStyle(
                        color: Color(0xFF1A1A5E),
                        fontWeight: FontWeight.w600)),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _titleCtrl.text,
                      isExpanded: true,
                      items: _lessonTitles
                          .map((t) => DropdownMenuItem(
                              value: t,
                              child: Text(t,
                                  style: const TextStyle(
                                      color: Color(0xFF1A1A5E)))))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _titleCtrl.text = v);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // عدد العناصر
          AppField(
              controller: _countCtrl,
              hintText: 'Number of items (e.g. 26)',
              prefixIcon: Icons.layers_outlined,
              keyboardType: TextInputType.number),
          const SizedBox(height: 12),

          // الوصف
          AppField(
              controller: _descCtrl,
              hintText: 'Description (optional)',
              prefixIcon: Icons.description_outlined),
          const SizedBox(height: 12),

          // فئة الدرس
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.transparent),
              boxShadow: [
                BoxShadow(
                    color: const Color(0xFF6C5CE7).withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 3))
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.bar_chart_outlined,
                    color: Color(0xFF6C5CE7)),
                const SizedBox(width: 12),
                const Text('Category:',
                    style: TextStyle(
                        color: Color(0xFF1A1A5E),
                        fontWeight: FontWeight.w600)),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _category,
                      isExpanded: true,
                      items: _categories
                          .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c,
                                  style: const TextStyle(
                                      color: Color(0xFF1A1A5E)))))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          _SheetSaveButton(
            isLoading: _loading,
            label: isEdit ? 'Save Changes' : 'Add Lesson',
            onTap: _save,
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════
// 🔧 Shared Helper Widgets
// ════════════════════════════════════════════════════════════════
class _BottomSheetWrapper extends StatelessWidget {
  final String title;
  final Widget child;

  const _BottomSheetWrapper({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 18),
            Text(title,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A5E))),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}

class _SheetSaveButton extends StatelessWidget {
  final bool isLoading;
  final String label;
  final VoidCallback onTap;

  const _SheetSaveButton({
    required this.isLoading,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: Color(0xFF6C5CE7)));
    }
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF6C5CE7), Color(0xFF8B5CF6)]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: const Color(0xFF6C5CE7).withOpacity(0.4),
                blurRadius: 14,
                offset: const Offset(0, 5))
          ],
        ),
        child: Center(
          child: Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String imagePath;
  final String label;
  final String value;
  final Color color;

  const _StatChip(
      {required this.imagePath,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: const Color(0xFF6C5CE7).withOpacity(0.15),
                blurRadius: 10,
                offset: const Offset(0, 3))
          ],
        ),
        child: Column(
          children: [
            Image.asset(
              imagePath,
              width: 48,
              height: 48,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Icon(
                Icons.image_not_supported,
                color: color,
                size: 48,
              ),
            ),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: color)),
            Text(label,
                style: TextStyle(
                    fontSize: 11, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoBadge(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchBox({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF6C5CE7).withOpacity(0.12),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(color: Color(0xFF1A1A5E)),
        decoration: InputDecoration(
          hintText: 'Search student by name...',
          hintStyle: TextStyle(color: Colors.grey[400]),
          prefixIcon:
              const Icon(Icons.search, color: Color(0xFF6C5CE7)),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  })
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? hint;

  const _EmptyState(
      {required this.icon, required this.message, this.hint});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 72, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(message,
              style:
                  TextStyle(fontSize: 16, color: Colors.grey.shade500)),
          if (hint != null) ...[
            const SizedBox(height: 8),
            Text(hint!,
                style:
                    const TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ],
      ),
    );
  }
}

class _ConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final Color confirmColor;

  const _ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.confirmColor,
  });

  static Future<bool?> show(
    BuildContext ctx, {
    required String title,
    required String message,
    required String confirmLabel,
    required Color confirmColor,
  }) {
    return showDialog<bool>(
      context: ctx,
      builder: (_) => _ConfirmDialog(
          title: title,
          message: message,
          confirmLabel: confirmLabel,
          confirmColor: confirmColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      title: Text(title,
          style: const TextStyle(
              color: Color(0xFF1A1A5E), fontWeight: FontWeight.bold)),
      content: Text(message,
          style: const TextStyle(color: Color(0xFF4A4A7A))),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.grey))),
        TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmLabel,
                style: TextStyle(
                    color: confirmColor,
                    fontWeight: FontWeight.bold))),
      ],
    );
  }
}
