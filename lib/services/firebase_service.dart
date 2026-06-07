import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ===================================================
/// FirebaseService — كل عمليات Firebase في مكان واحد
/// ===================================================
class FirebaseService {
  static final FirebaseFirestore _db   = FirebaseFirestore.instance;
  static final FirebaseAuth      _auth = FirebaseAuth.instance;

  // ─────────────────────────────────────────────────────────
  // 🔑 Authentication — تسجيل مجهول
  // ─────────────────────────────────────────────────────────
  static Future<String?> signInAnonymously() async {
    try {
      final credential = await _auth.signInAnonymously();
      final uid = credential.user?.uid;
      if (uid != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('firebaseUid', uid);
      }
      return uid;
    } catch (e) {
      return null;
    }
  }

  // ─────────────────────────────────────────────────────────
  // 📝 Sign Up
  // ─────────────────────────────────────────────────────────
  static Future<String?> signUp({
    required String name,
    required int age,
    required String gender,
    required String password,
  }) async {
    try {
      final existing = await _db
          .collection('users')
          .where('name', isEqualTo: name.trim().toLowerCase())
          .where('age', isEqualTo: age)
          .get();

      if (existing.docs.isNotEmpty) {
        return 'An account with this name and age already exists.';
      }

      final credential = await _auth.signInAnonymously();
      final uid = credential.user?.uid;
      if (uid == null) return 'Failed to create account. Try again.';

      await _db.collection('users').doc(uid).set({
        'name':        name.trim().toLowerCase(),
        'nameDisplay': name.trim(),
        'age':         age,
        'gender':      gender,
        'password':    password,
        'avatarIndex': 0,
        'xp':          0,
        'level':       1,
        'stars':       0,
        'badges':      0,
        'lessons':     0,
        'isAdmin':     false,
        'createdAt':   FieldValue.serverTimestamp(),
      });

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('firebaseUid', uid);
      await prefs.setString('userName', name.trim());
      await prefs.setInt('userAge', age);
      await prefs.setString('userGender', gender);
      await prefs.setInt('selectedAvatarIndex', 0);

      return null;
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  // ─────────────────────────────────────────────────────────
  // 🔓 Login By Name
  // ─────────────────────────────────────────────────────────
  static Future<String?> loginByName({
    required String name,
    required String password,
  }) async {
    try {
      if (_auth.currentUser == null) {
        try { await _auth.signInAnonymously(); } catch (_) {}
      }

      final query = await _db
          .collection('users')
          .where('name', isEqualTo: name.trim().toLowerCase())
          .get();

      if (query.docs.isEmpty) {
        return "Sorry, you don't have an account. Please sign up first.";
      }

      final doc  = query.docs.first;
      final data = doc.data();

      if (data['password'] != password) {
        return 'Incorrect password. Please try again.';
      }

      final uid = doc.id;

      try { await _auth.signOut(); } catch (_) {}
      try { await _auth.signInAnonymously(); } catch (_) {}

      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await prefs.setString('firebaseUid', uid);
      await prefs.setString('userName', data['nameDisplay'] ?? name.trim());
      await prefs.setInt('userAge', data['age'] ?? 8);
      await prefs.setString('userGender', data['gender'] ?? 'boy');
      await prefs.setInt('selectedAvatarIndex', data['avatarIndex'] ?? 0);
      await prefs.setInt('userXP', data['xp'] ?? 0);
      await prefs.setInt('userLevel', data['level'] ?? 1);
      await prefs.setInt('userStars', data['stars'] ?? 0);
      await prefs.setInt('userBadges', data['badges'] ?? 0);
      await prefs.setInt('userLessons', data['lessons'] ?? 0);
      await prefs.setBool('isAdmin', data['isAdmin'] ?? false);

      return null;
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  // ─────────────────────────────────────────────────────────
  // 🛡️ Admin Login — بالجيميل وكلمة المرور
  // ─────────────────────────────────────────────────────────
  static Future<String?> adminLogin({
    required String email,
    required String password,
  }) async {
    try {
      try { await _auth.signOut(); } catch (_) {}

      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await prefs.setBool('isAdmin', true);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        return 'Invalid admin credentials.';
      }
      return 'Login failed: ${e.message}';
    } catch (e) {
      return 'Something went wrong.';
    }
  }

  // ─────────────────────────────────────────────────────────
  // 👤 User Profile
  // ─────────────────────────────────────────────────────────
  static Future<String?> getCurrentUid() async {
    final user = _auth.currentUser;
    if (user != null) return user.uid;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('firebaseUid');
  }

  static Future<bool> saveUserProfile({
    required String name,
    required int age,
    required String gender,
    required int avatarIndex,
    String? password,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString('firebaseUid');
      if (uid == null) return false;

      final Map<String, dynamic> updateData = {
        'name':        name.trim().toLowerCase(),
        'nameDisplay': name.trim(),
        'age':         age,
        'gender':      gender,
        'avatarIndex': avatarIndex,
        'updatedAt':   FieldValue.serverTimestamp(),
      };
      if (password != null && password.isNotEmpty) {
        updateData['password'] = password;
      }

      await _db.collection('users').doc(uid).set(
        updateData,
        SetOptions(merge: true),
      );

      await prefs.setString('userName', name.trim());
      await prefs.setInt('userAge', age);
      await prefs.setString('userGender', gender);
      await prefs.setInt('selectedAvatarIndex', avatarIndex);

      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>?> loadUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString('firebaseUid');
      if (uid == null) return null;

      final doc = await _db.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      return doc.data();
    } catch (e) {
      return await _loadFromLocalCache();
    }
  }

  // ─────────────────────────────────────────────────────────
  // 🏆 Progress
  // ─────────────────────────────────────────────────────────
  static Future<bool> saveUserProgress({
    required int xp,
    required int level,
    required int stars,
    required int badges,
    required int lessons,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = prefs.getString('firebaseUid');
      if (uid == null) return false;

      await _db.collection('users').doc(uid).set(
        {
          'xp':               xp,
          'level':            level,
          'stars':            stars,
          'badges':           badges,
          'lessons':          lessons,
          'progressUpdatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      await prefs.setInt('userXP', xp);
      await prefs.setInt('userLevel', level);
      await prefs.setInt('userStars', stars);
      await prefs.setInt('userBadges', badges);
      await prefs.setInt('userLessons', lessons);

      return true;
    } catch (e) {
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────
  // 🔄 Sync
  // ─────────────────────────────────────────────────────────
  static Future<void> syncFromFirebase() async {
    final data = await loadUserProfile();
    if (data == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (data['nameDisplay'] != null) await prefs.setString('userName', data['nameDisplay']);
    if (data['age']         != null) await prefs.setInt('userAge', data['age']);
    if (data['gender']      != null) await prefs.setString('userGender', data['gender']);
    if (data['avatarIndex'] != null) await prefs.setInt('selectedAvatarIndex', data['avatarIndex']);
    if (data['xp']          != null) await prefs.setInt('userXP', data['xp']);
    if (data['level']       != null) await prefs.setInt('userLevel', data['level']);
    if (data['stars']       != null) await prefs.setInt('userStars', data['stars']);
    if (data['badges']      != null) await prefs.setInt('userBadges', data['badges']);
    if (data['lessons']     != null) await prefs.setInt('userLessons', data['lessons']);
  }

  // ─────────────────────────────────────────────────────────
  // 🗑️ Logout
  // ─────────────────────────────────────────────────────────
  static Future<void> logout() async {
    try { await _auth.signOut(); } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    try { await _auth.signInAnonymously(); } catch (_) {}
  }

  // ─────────────────────────────────────────────────────────
  // 👑 Admin — CRUD للمستخدمين
  // ─────────────────────────────────────────────────────────
  static Stream<QuerySnapshot> getAllUsersStream() {
    return _db
        .collection('users')
        .where('isAdmin', isEqualTo: false)
        .snapshots();
  }

  static Future<String?> adminAddUser({
    required String name,
    required int age,
    required String gender,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInAnonymously();
      final uid = credential.user?.uid;
      if (uid == null) return 'Failed to create account. Try again.';

      await _db.collection('users').doc(uid).set({
        'name':        name.trim().toLowerCase(),
        'nameDisplay': name.trim(),
        'age':         age,
        'gender':      gender,
        'password':    password,
        'avatarIndex': 0,
        'xp':          0,
        'level':       1,
        'stars':       0,
        'badges':      0,
        'lessons':     0,
        'isAdmin':     false,
        'createdAt':   FieldValue.serverTimestamp(),
      });

      return null;
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  static Future<bool> adminUpdateUser({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    try {
      if (data.containsKey('nameDisplay') && data['nameDisplay'] != null) {
        data['name'] = (data['nameDisplay'] as String).toLowerCase();
      }
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _db.collection('users').doc(uid).update(data);
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> adminDeleteUser(String uid) async {
    try {
      await _db.collection('users').doc(uid).delete();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────
  // 📚 Lessons CRUD
  // ─────────────────────────────────────────────────────────
  static Stream<QuerySnapshot> getAllLessonsStream() {
    return _db
        .collection('lessons')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  static Future<bool> adminAddLesson({required Map<String, dynamic> data}) async {
    try {
      await _db.collection('lessons').add({...data, 'createdAt': FieldValue.serverTimestamp()});
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> adminUpdateLesson({
    required String lessonId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _db.collection('lessons').doc(lessonId).update(
          {...data, 'updatedAt': FieldValue.serverTimestamp()});
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> adminDeleteLesson(String lessonId) async {
    try {
      await _db.collection('lessons').doc(lessonId).delete();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────
  // 🔒 Private helpers
  // ─────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> _loadFromLocalCache() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'nameDisplay': prefs.getString('userName') ?? 'User',
      'age':         prefs.getInt('userAge') ?? 8,
      'gender':      prefs.getString('userGender') ?? 'boy',
      'avatarIndex': prefs.getInt('selectedAvatarIndex') ?? 0,
      'xp':          prefs.getInt('userXP') ?? 0,
      'level':       prefs.getInt('userLevel') ?? 1,
      'stars':       prefs.getInt('userStars') ?? 0,
      'badges':      prefs.getInt('userBadges') ?? 0,
      'lessons':     prefs.getInt('userLessons') ?? 0,
    };
  }
}