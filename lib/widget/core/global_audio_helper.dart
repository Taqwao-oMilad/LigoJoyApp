
import 'package:audioplayers/audioplayers.dart';

class GlobalAudioHelper {
  // تطبيق مفهوم الـ Singleton في الـ OOP لمنع تكرار كائن الصوت في الذاكرة
  static final GlobalAudioHelper _instance = GlobalAudioHelper._internal();
  factory GlobalAudioHelper() => _instance;
  GlobalAudioHelper._internal();

  // مشغل صوت واحد ثابت لكل التطبيق
  final AudioPlayer _globalPlayer = AudioPlayer();
  bool isMusicPlaying = false;

  // دالة تشغيل الأغنية الخلفية المستمرة
  Future<void> toggleBackgroundMusic() async {
    if (isMusicPlaying) {
      await _globalPlayer.stop();
      isMusicPlaying = false;
    } else {
      // تشغيل الموسيقى وجعلها تتكرر تلقائياً (Loop) للأطفال
      await _globalPlayer.setReleaseMode(ReleaseMode.loop);
      await _globalPlayer.play(AssetSource('audio/music.mp3'));
      isMusicPlaying = true;
    }
  }

  // دالة مخصصة لقطع الأغنية فوراً (سنستدعيها لاحقاً عند فتح نطق الحروف أو الألعاب)
  Future<void> stopBackgroundMusicForLessons() async {
    if (isMusicPlaying) {
      await _globalPlayer.stop();
      isMusicPlaying = false;
    }
  }
}
