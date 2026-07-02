import 'tile.dart';

class Level {
  final int number;
  final String name;
  final List<Tile> tiles;
  final int maxSlots;
  final List<TileType> requiredMatches;
  final String background;
  final int targetScore;

  Level({
    required this.number,
    required this.name,
    required this.tiles,
    this.maxSlots = 7,
    required this.requiredMatches,
    required this.background,
    this.targetScore = 1000,
  });

  Level copyWith({
    int? number,
    String? name,
    List<Tile>? tiles,
    int? maxSlots,
    List<TileType>? requiredMatches,
    String? background,
    int? targetScore,
  }) {
    return Level(
      number: number ?? this.number,
      name: name ?? this.name,
      tiles: tiles ?? this.tiles,
      maxSlots: maxSlots ?? this.maxSlots,
      requiredMatches: requiredMatches ?? this.requiredMatches,
      background: background ?? this.background,
      targetScore: targetScore ?? this.targetScore,
    );
  }
}
