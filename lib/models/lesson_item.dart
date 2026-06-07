import 'package:flutter/material.dart';

// ============================================================
// LessonItem — Immutable Data Model
// ============================================================
// يمثل عنصراً واحداً داخل درس (مثال: حرف A، كلمة Apple...).
// مصمم ليكون immutable بالكامل مع دعم كامل لـ:
//   - copyWith  : نسخ مع تعديل قيم معينة
//   - ==        : مقارنة الكائنات بالقيمة
//   - hashCode  : ضروري لاستخدام LessonItem في Sets و Maps
// ============================================================
class LessonItem {
  // ── الحقول الأساسية ─────────────────────────────────────
  /// معرف فريد للعنصر (مثال: 'letter_a', 'animal_dog')
  final String id;

  /// الاسم القابل للنطق بـ TTS (مثال: 'Apple', 'Dog')
  final String name;

  /// القيمة المعروضة بصرياً: حرف كبير، إيموجي، أو نص قصير
  /// (مثال: 'A', '🍎', '1')
  final String displayValue;

  /// مسار الصورة في الـ assets
  /// (مثال: 'assets/images/letters/apple.png')
  final String imagePath;

  /// اللون الخاص بهذا العنصر — يُستخدم لتلوين الكارد والخلفية
  final Color itemColor;

  // ── Constructor ─────────────────────────────────────────
  const LessonItem({
    required this.id,
    required this.name,
    required this.displayValue,
    required this.imagePath,
    required this.itemColor,
  });

  // ── copyWith ────────────────────────────────────────────
  // ينشئ نسخة جديدة من الكائن مع إمكانية تغيير حقل أو أكثر.
  LessonItem copyWith({
    String? id,
    String? name,
    String? displayValue,
    String? imagePath,
    Color? itemColor,
  }) {
    return LessonItem(
      id: id ?? this.id,
      name: name ?? this.name,
      displayValue: displayValue ?? this.displayValue,
      imagePath: imagePath ?? this.imagePath,
      itemColor: itemColor ?? this.itemColor,
    );
  }

  // ── Equality ────────────────────────────────────────────
  // المقارنة تعتمد على الـ id فقط كمعرف فريد.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LessonItem && other.id == id;
  }

  // ── hashCode ────────────────────────────────────────────
  @override
  int get hashCode => id.hashCode;

  // ── toString ────────────────────────────────────────────
  // مفيد أثناء الـ debugging.
  @override
  String toString() {
    return 'LessonItem(id: $id, name: $name, displayValue: $displayValue)';
  }
}
