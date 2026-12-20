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
    'badge_0_0',
    'badge_0_1',
    'badge_0_2',
    'badge_1_0',
    'badge_1_1',
    'badge_1_2',
    'badge_2_0',
    'badge_2_1',
    'badge_2_2',
  ];

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String wordAudio(String wordId, Voice v) => 'assets/audio/words/${v.name}/$wordId.mp3';

  static String sentenceAudio(int sentenceId, Voice v) => 'assets/audio/sentences/${v.name}/s${_two(sentenceId)}.mp3';

  static String avatar(int index) => 'assets/images/avatars/avatar_${_two(index)}.png';

  static String badge(String id) => 'assets/images/badges/$id.png';

  /// Spoken congratulation messages, made by tool/make_message_audio.py.
  static const messageAudioManifest = 'assets/audio/messages/manifest.json';
  static String messageAudio(String file) => 'assets/audio/messages/$file';

  static const lockedSound = 'assets/audio/ui/locked.mp3';

  /// Spoken instructions, made by tool/make_prompt_audio.py.
  static const prompts = 'assets/data/prompts.json';
  static const promptAudioManifest = 'assets/audio/prompts/manifest.json';
  static String promptAudio(String id) => 'assets/audio/prompts/$id.m4a';
}
