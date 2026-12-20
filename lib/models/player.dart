/// One child using the app. Each player has their own name, animal,
/// voice and progress.
class Player {
  const Player({required this.id, required this.name, required this.avatar});

  final String id; // never shown; keeps storage keys stable if renamed
  final String name;
  final int avatar;

  static const maxNameLength = 20;

  Player copyWith({String? name, int? avatar}) =>
      Player(id: id, name: name ?? this.name, avatar: avatar ?? this.avatar);

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'avatar': avatar};

  factory Player.fromJson(Map<String, dynamic> j) => Player(
        id: j['id'] as String,
        name: j['name'] as String,
        avatar: j['avatar'] as int,
      );
}
