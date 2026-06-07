import 'package:flutter/material.dart';

class GenderField extends StatefulWidget {
  final String? selectedGender;
  final ValueChanged<String?> onChanged;

  const GenderField({
    super.key,
    required this.selectedGender,
    required this.onChanged,
  });

  @override
  State<GenderField> createState() => _GenderFieldState();
}

class _GenderFieldState extends State<GenderField> {
  bool _isFocused = false;

  static const _primaryColor = Color(0xFF6C5CE7);
  static const _girlColor    = Color(0xFFF06292);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isFocused ? _primaryColor : Colors.transparent,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: _primaryColor.withOpacity(_isFocused ? 0.3 : 0.1),
            blurRadius: _isFocused ? 20 : 10,
            offset: const Offset(0, 4),
            spreadRadius: _isFocused ? 2 : 0,
          ),
        ],
      ),
      child: Focus(
        onFocusChange: (hasFocus) => setState(() => _isFocused = hasFocus),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.people_outline, color: _primaryColor),
              const SizedBox(width: 12),
              const Text(
                'Gender:',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(width: 20),
              _GenderOption(
                label: 'Boy',
                value: 'boy',
                groupValue: widget.selectedGender,
                activeColor: _primaryColor,
                onChanged: widget.onChanged,
              ),
              const SizedBox(width: 20),
              _GenderOption(
                label: 'Girl',
                value: 'girl',
                groupValue: widget.selectedGender,
                activeColor: _girlColor,
                onChanged: widget.onChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── مكوّن داخلي خاص بخيار الجنس ──────────────────────────────
class _GenderOption extends StatelessWidget {
  final String label;
  final String value;
  final String? groupValue;
  final Color activeColor;
  final ValueChanged<String?> onChanged;

  const _GenderOption({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.activeColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<String>(
          value: value,
          groupValue: groupValue,
          onChanged: onChanged,
          activeColor: activeColor,
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 16, color: Color(0xFF1A1A2E)),
        ),
      ],
    );
  }
}