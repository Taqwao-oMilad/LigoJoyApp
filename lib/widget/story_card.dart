import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../models/story.dart';

class StoryCard extends StatefulWidget {
  final Story story;

  const StoryCard({
    super.key,
    required this.story,
  });

  @override
  State<StoryCard> createState() => _StoryCardState();
}

class _StoryCardState extends State<StoryCard> {
  final AudioPlayer _player = AudioPlayer();

  bool _playing = false;

  // ─────────────────────────────────────────────
  // تشغيل / إيقاف الصوت
  // ─────────────────────────────────────────────

  Future<void> _toggleAudio() async {
    if (_playing) {
      await _player.stop();

      if (mounted) {
        setState(() {
          _playing = false;
        });
      }
    } else {
      await _player.play(
        AssetSource(widget.story.audioPath),
      );

      if (mounted) {
        setState(() {
          _playing = true;
        });
      }

      _player.onPlayerComplete.listen((event) {
        if (mounted) {
          setState(() {
            _playing = false;
          });
        }
      });
    }
  }

  // ─────────────────────────────────────────────

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),

      clipBehavior: Clip.antiAlias,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ───────────────────────────────────
          // صورة القصة
          // ───────────────────────────────────

          GestureDetector(
            onTap: _toggleAudio,

            child: Padding(
              padding: const EdgeInsets.all(10),

              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),

                child: Stack(
                  alignment: Alignment.center,

                  children: [
                    Image.asset(
                      widget.story.imagePath,
                      height: 190,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),

                    // طبقة شفافة خفيفة
                    Container(
                      height: 190,
                      color: Colors.black.withOpacity(0.12),
                    ),

                    // زر التشغيل
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),

                      width: 72,
                      height: 72,

                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.35),
                        shape: BoxShape.circle,
                      ),

                      child: Icon(
                        _playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 42,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ───────────────────────────────────
          // النصوص
          // ───────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              16,
              6,
              16,
              18,
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  widget.story.title,

                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1A1A2E),
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  widget.story.description,

                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

