import 'dart:math';

/// One piece of a message: fixed wording, or a number placeholder.
class MessagePart {
  const MessagePart.text(this.value) : isNumber = false;
  const MessagePart.number(this.value) : isNumber = true; // 'stars' | 'total' | 'max'
  final bool isNumber;
  final String value;
}

/// A chosen message, ready to show and to speak.
class Congrats {
  Congrats({required this.text, required this.parts, required this.stars, required this.total, required this.max});
  final String text; // filled in, for the screen
  final List<MessagePart> parts; // for audio
  final int stars, total, max;
}

/// Congratulation messages, loaded from assets/data/messages.json.
/// Pure Dart (no Flutter import) so tests can read the file directly.
class MessageLibrary {
  MessageLibrary(this._byTier);

  /// Tier names used in messages.json, by stars earned (0–3).
  static const tiers = ['none', 'bronze', 'silver', 'gold'];

  /// Placeholders a message may use.
  static const placeholders = ['{stars}', '{total}', '{max}'];

  static final _placeholder = RegExp(r'\{(stars|total|max)\}');

  final Map<String, List<String>> _byTier;

  factory MessageLibrary.fromJson(Map<String, dynamic> j) => MessageLibrary({
        for (final t in tiers) t: List<String>.from(j[t] as List? ?? const []),
      });

  List<String> messagesFor(int stars) => _byTier[tiers[stars.clamp(0, 3)]] ?? const [];

  /// A random message for [stars] earned.
  Congrats? pick({required int stars, required int total, required int max, Random? random}) {
    final list = messagesFor(stars);
    if (list.isEmpty) return null;
    final template = list[(random ?? Random()).nextInt(list.length)];
    return Congrats(
      text: fill(template, stars: stars, total: total, max: max),
      parts: split(template),
      stars: stars,
      total: total,
      max: max,
    );
  }

  static String fill(String template, {required int stars, required int total, required int max}) =>
      template
          .replaceAll('{stars}', _starCount(stars))
          .replaceAll('{total}', _starCount(total))
          .replaceAll('{max}', '$max');

  static String _starCount(int n) => n == 1 ? '1 star' : '$n stars';

  /// Splits a message into spoken pieces.
  /// MUST match split() in tool/make_message_audio.py, which makes the clips.
  static List<MessagePart> split(String template) {
    final parts = <MessagePart>[];
    var pos = 0;
    for (final m in _placeholder.allMatches(template)) {
      final text = normalise(template.substring(pos, m.start));
      if (text.isNotEmpty) parts.add(MessagePart.text(text));
      parts.add(MessagePart.number(m.group(1)!));
      pos = m.end;
    }
    final text = normalise(template.substring(pos));
    if (text.isNotEmpty) parts.add(MessagePart.text(text));
    return parts;
  }

  /// Trim, drop leading punctuation, collapse spaces; '' if no letters left.
  static String normalise(String piece) {
    var s = piece.replaceAll(RegExp(r'\s+'), ' ').trim();
    s = s.replaceFirst(RegExp(r'^[\s.,!?;:]+'), '');
    return RegExp('[A-Za-z]').hasMatch(s) ? s : '';
  }
}
