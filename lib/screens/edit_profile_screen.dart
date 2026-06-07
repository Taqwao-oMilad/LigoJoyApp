import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'custom_back_button.dart';
import '../widget/app_field.dart';
import 'package:app6/services/firebase_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  String userGender         = 'boy';
  int    selectedAvatarIndex = 0;
  bool   _isSaveHovering    = false;
  bool   _isLoading         = false;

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

  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;

  @override
  void initState() {
    super.initState();
    _nameController            = TextEditingController();
    _ageController             = TextEditingController();
    _passwordController        = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userGender          = prefs.getString('userGender') ?? 'boy';
      selectedAvatarIndex = prefs.getInt('selectedAvatarIndex') ?? 0;
      _nameController.text = prefs.getString('userName') ?? 'User';
      _ageController.text  =
          (prefs.getInt('userAge') ?? 8).toString();
    });
  }

  Future<void> _saveChanges() async {
    if (_nameController.text.trim().isEmpty) {
      _showSnack('Please enter a name', isError: true);
      return;
    }
    final newPassword     = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    if (newPassword.isNotEmpty || confirmPassword.isNotEmpty) {
      if (newPassword.length < 4) {
        _showSnack('Password must be at least 4 characters',
            isError: true);
        return;
      }
      if (newPassword != confirmPassword) {
        _showSnack('Passwords do not match', isError: true);
        return;
      }
    }

    setState(() => _isLoading = true);
    final int age = int.tryParse(_ageController.text.trim()) ?? 8;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', _nameController.text.trim());
    await prefs.setInt('userAge', age);
    await prefs.setInt('selectedAvatarIndex', selectedAvatarIndex);

    await FirebaseService.saveUserProfile(
      name:        _nameController.text.trim(),
      age:         age,
      gender:      userGender,
      avatarIndex: selectedAvatarIndex,
      password:    newPassword.isNotEmpty ? newPassword : null,
    );

    setState(() => _isLoading = false);
    if (mounted) {
      _showSnack('Profile saved successfully!');
      Navigator.pop(context, true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            isError ? const Color(0xFFE53E3E) : const Color(0xFF6C5CE7),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  List<String> get avatars =>
      userGender == 'boy' ? boyAvatars : girlAvatars;
  String get currentAvatar => avatars[selectedAvatarIndex];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FF),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 8),
                const AppTopBar(title: 'Edit Profile'),
                const SizedBox(height: 24),

                // ═══════════════════════════════════════
                // SECTION 1 — Avatar
                // ═══════════════════════════════════════
                _buildSection(
                  child: Column(
                    children: [
                      // صورة كبيرة في المنتصف
                      _buildCurrentAvatar(),
                      const SizedBox(height: 12),
                      const Text(
                        'Tap a style below to change',
                        style: TextStyle(
                          color: Color(0xFF6C5CE7),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildAvatarRow(),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ═══════════════════════════════════════
                // SECTION 2 — Personal Info
                // ═══════════════════════════════════════
                _buildSection(
                  label: 'Personal Info',
                  child: Column(
                    children: [
                      AppField(
                        controller: _nameController,
                        hintText: 'Your name',
                        prefixIcon: Icons.person_outline,
                      ),
                      const SizedBox(height: 12),
                      AppField(
                        controller: _ageController,
                        hintText: 'Your age',
                        prefixIcon: Icons.cake_outlined,
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ═══════════════════════════════════════
                // SECTION 3 — Change Password
                // ═══════════════════════════════════════
                _buildSection(
                  label: 'Change Password',
                  sublabel: 'Leave blank to keep current password',
                  child: Column(
                    children: [
                      AppField(
                        controller: _passwordController,
                        hintText: 'New password',
                        prefixIcon: Icons.lock_outline,
                        isPassword: true,
                      ),
                      const SizedBox(height: 12),
                      AppField(
                        controller: _confirmPasswordController,
                        hintText: 'Confirm new password',
                        prefixIcon: Icons.lock_outline,
                        isPassword: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // ── زر Save ──
                _buildSaveButton(),
                const SizedBox(height: 12),

                // ── زر Cancel ──
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Section Card ──────────────────────────────────────────
  Widget _buildSection({
    String? label,
    String? sublabel,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C5CE7).withOpacity(0.07),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            Row(
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A5E),
                  ),
                ),
                if (sublabel != null) ...[
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '— $sublabel',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }

  Widget _buildCurrentAvatar() {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF6C5CE7), width: 3),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C5CE7).withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          currentAvatar,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFFEDE9FE),
            child: Icon(
              userGender == 'boy' ? Icons.boy : Icons.girl,
              size: 56,
              color: const Color(0xFF6C5CE7),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        final isSelected = index == selectedAvatarIndex;
        return GestureDetector(
          onTap: () => setState(() => selectedAvatarIndex = index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 8),
            width:  isSelected ? 66 : 58,
            height: isSelected ? 66 : 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF6C5CE7)
                    : Colors.grey.shade200,
                width: 3,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: const Color(0xFF6C5CE7).withOpacity(0.35),
                        blurRadius: 12,
                        spreadRadius: 2,
                      )
                    ]
                  : null,
            ),
            child: ClipOval(
              child: Image.asset(
                avatars[index],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFFEDE9FE),
                  child: Icon(
                    userGender == 'boy' ? Icons.boy : Icons.girl,
                    size: 28,
                    color: const Color(0xFF6C5CE7),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSaveButton() {
    return MouseRegion(
      onEnter: (_) => setState(() => _isSaveHovering = true),
      onExit:  (_) => setState(() => _isSaveHovering = false),
      child: GestureDetector(
        onTap: _isLoading ? null : _saveChanges,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isSaveHovering
                  ? [const Color(0xFF8B5CF6), const Color(0xFF7C3AED)]
                  : [const Color(0xFF6C5CE7), const Color(0xFF5B21B6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6C5CE7)
                    .withOpacity(_isSaveHovering ? 0.5 : 0.35),
                blurRadius: _isSaveHovering ? 18 : 12,
                spreadRadius: _isSaveHovering ? 2 : 1,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          transform: Matrix4.identity()
            ..translate(0.0, _isSaveHovering ? -2.0 : 0.0, 0.0),
          child: Center(
            child: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2.5))
                : const Text(
                    'Save Changes',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}