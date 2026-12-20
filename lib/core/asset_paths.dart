// Single source of truth for asset file names.
// Pure Dart (no Flutter import) so tests can use it with dart:io.

enum Voice { boy, girl }

class AssetPaths {
  AssetPaths._();

  static const curriculum = 'assets/data/curriculum.json';
  static const messages = 'assets/data/messages.json';
  static const logo = 'assets/images/logo/amagama_logo.png';

  static const avatarCount = 17;
  static const badgeFiles = [
    'badge_0_0', 'badge_0_1', 'badge_0_2',
    'badge_1_0', 'badge_1_1', 'badge_1_2',
    'badge_2_0', 'badge_2_1', 'badge_2_2',
  ];

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String wordAudio(String wordId, Voice v) =>
      'assets/audio/words/${v.name}/$wordId.mp3';

  static String sentenceAudio(int sentenceId, Voice v) =>
      'assets/audio/sentences/${v.name}/s${_two(sentenceId)}.mp3';

  static String avatar(int index) => 'assets/images/avatars/avatar_${_two(index)}.png';

  static String badge(String id) => 'assets/images/badges/$id.png';

  /// Spoken congratulation messages, made by tool/make_message_audio.py.
  static const messageAudioDir = 'assets/audio/messages';
  static const messageAudioManifest = '$messageAudioDir/manifest.json';
  static String messagePhrase(String file) => '$messageAudioDir/$file';
  static String messageStars(int n) => '$messageAudioDir/numbers/stars_$n.m4a';
  static String messageNumber(int n) => '$messageAudioDir/numbers/num_$n.m4a';

  static const tapSound = 'assets/audio/ui/drum.wav';
  static const lockedSound = 'assets/audio/ui/locked.mp3';
}
