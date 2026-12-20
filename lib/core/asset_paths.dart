// Single source of truth for asset file names.
// Pure Dart (no Flutter import) so tests can use it with dart:io.

enum Voice { boy, girl }

enum RewardTier { regular, bronze, silver, gold }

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

  /// Number of clips per reward tier (files are 01.mp3, 02.mp3, ...).
  static const rewardClipCount = {
    RewardTier.regular: 19,
    RewardTier.bronze: 5,
    RewardTier.silver: 5,
    RewardTier.gold: 7,
  };

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String wordAudio(String wordId, Voice v) =>
      'assets/audio/words/${v.name}/$wordId.mp3';

  static String sentenceAudio(int sentenceId, Voice v) =>
      'assets/audio/sentences/${v.name}/s${_two(sentenceId)}.mp3';

  static String rewardAudio(RewardTier t, int n) =>
      'assets/audio/rewards/${t.name}/${_two(n)}.mp3';

  static String avatar(int index) => 'assets/images/avatars/avatar_${_two(index)}.png';

  static String badge(String id) => 'assets/images/badges/$id.png';

  static const tapSound = 'assets/audio/ui/drum.wav';
  static const lockedSound = 'assets/audio/ui/locked.mp3';
}
