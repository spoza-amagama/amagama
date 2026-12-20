import 'dart:math';

/// Congratulation messages, loaded from assets/data/messages.json.
/// Pure Dart (no Flutter import) so tests can read the file directly.
class MessageLibrary {
  MessageLibrary(this._byTier);

  /// Tier names used in messages.json, by stars earned (0–3).
  static const tiers = ['none', 'bronze', 'silver', 'gold'];

  /// Placeholders a message may use.
  static const placeholders = ['{stars}', '{total}', '{max}'];

  final Map<String, List<String>> _byTier;

  factory MessageLibrary.fromJson(Map<String, dynamic> j) => MessageLibrary({
        for (final t in tiers) t: List<String>.from(j[t] as List? ?? const []),
      });

  List<String> messagesFor(int stars) => _byTier[tiers[stars.clamp(0, 3)]] ?? const [];

  /// A random message for [stars] earned, with placeholders filled in.
  String pick({required int stars, required int total, required int max, Random? random}) {
    final list = messagesFor(stars);
    if (list.isEmpty) return '';
    final template = list[(random ?? Random()).nextInt(list.length)];
    return fill(template, stars: stars, total: total, max: max);
  }

  static String fill(String template, {required int stars, required int total, required int max}) =>
      template
          .replaceAll('{stars}', _starCount(stars))
          .replaceAll('{total}', _starCount(total))
          .replaceAll('{max}', '$max');

  static String _starCount(int n) => n == 1 ? '1 star' : '$n stars';
}
