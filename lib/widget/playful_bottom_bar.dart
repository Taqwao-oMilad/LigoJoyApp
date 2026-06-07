import 'package:flutter/material.dart';

class PlayfulBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const PlayfulBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  static const Color primaryColor = Color(0xFF7C3AED);

  static const List<_TabData> _tabs = [
    _TabData(Icons.home_rounded, 'Home'),
    _TabData(Icons.menu_book_rounded, 'Lessons'),
    _TabData(Icons.sports_esports_rounded, 'Games'),
    _TabData(Icons.auto_stories_rounded, 'Stories'),
    _TabData(Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      margin: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        10 + bottomPadding,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(
          _tabs.length,
          (index) {
            final bool selected = selectedIndex == index;
            final tab = _tabs[index];

            return InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: () => onTabSelected(index),
              child: AnimatedScale(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                scale: selected ? 1.08 : 1.0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  padding: EdgeInsets.symmetric(
                    horizontal: selected ? 16 : 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color:
                        selected ? primaryColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        tab.icon,
                        size: 22,
                        color: selected
                            ? Colors.white
                            : const Color(0xFF94A3B8),
                      ),

                      AnimatedSwitcher(
                        duration:
                            const Duration(milliseconds: 220),
                        transitionBuilder:
                            (child, animation) =>
                                FadeTransition(
                          opacity: animation,
                          child: child,
                        ),
                        child: selected
                            ? Padding(
                                key: ValueKey(tab.label),
                                padding:
                                    const EdgeInsets.only(left: 6),
                                child: Text(
                                  tab.label,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight:
                                        FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TabData {
  final IconData icon;
  final String label;

  const _TabData(
    this.icon,
    this.label,
  );
}