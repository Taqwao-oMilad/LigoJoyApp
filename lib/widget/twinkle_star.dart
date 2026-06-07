import 'package:flutter/material.dart';

/// نجمة متوهجة متحركة قابلة للاستخدام في أي شاشة.
///
/// Parameters:
/// - [delay]  : تأخير بدء الأنيميشن بالثانية (افتراضي 0.0)
/// - [size]   : حجم النجمة بالبكسل (افتراضي 4)
/// - [color]  : لون النجمة (افتراضي Color(0xFFFFD93D))
class TwinkleStar extends StatefulWidget {
  final double delay;
  final double size;
  final Color color;

  const TwinkleStar({
    super.key,
    this.delay = 0.0,
    this.size = 4,
    this.color = const Color(0xFFFFD93D),
  });

  @override
  State<TwinkleStar> createState() => _TwinkleStarState();
}

class _TwinkleStarState extends State<TwinkleStar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    Future.delayed(
      Duration(milliseconds: (widget.delay * 1000).toInt()),
      () {
        if (mounted) _controller.repeat(reverse: true);
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: widget.color.withOpacity(_animation.value),
            borderRadius: BorderRadius.circular(50),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.6 * _animation.value),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
        );
      },
    );
  }
}
