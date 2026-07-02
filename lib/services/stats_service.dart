import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StatsService {
  static const String _keyStats = 'game_statistics';

  Future<GameStatistics> getStats() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyStats);
    
    if (jsonString == null) {
      return GameStatistics();
    }
    
    final Map<String, dynamic> decoded = jsonDecode(jsonString);
    return GameStatistics.fromJson(decoded);
  }

  Future<void> saveStats(GameStatistics stats) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyStats, jsonEncode(stats.toJson()));
  }

  Future<void> recordGamePlayed() async {
    final stats = await getStats();
    stats.totalGamesPlayed++;
    await saveStats(stats);
  }

  Future<void> recordGameWon({
    required int timeTaken,
    required int moves,
    required int combo,
    required int score,
    required int tilesMatched,
    required Map<String, int> tileTypeCounts,
  }) async {
    final stats = await getStats();
    
    stats.totalGamesWon++;
    stats.totalTilesMatched += tilesMatched;
    stats.totalScore += score;
    
    // Update bests
    if (combo > stats.highestCombo) {
      stats.highestCombo = combo;
    }
    
    if (stats.fastestCompletion == 0 || timeTaken < stats.fastestCompletion) {
      stats.fastestCompletion = timeTaken;
    }
    
    if (moves < stats.fewestMoves || stats.fewestMoves == 0) {
      stats.fewestMoves = moves;
    }
    
    // Update tile type stats
    for (final entry in tileTypeCounts.entries) {
      final currentCount = stats.tileTypeMatches[entry.key] ?? 0;
      stats.tileTypeMatches[entry.key] = currentCount + entry.value;
    }
    
    await saveStats(stats);
  }

  Future<void> recordBoosterUsed(String boosterType) async {
    final stats = await getStats();
    stats.boostersUsed++;
    await saveStats(stats);
  }

  Future<void> recordChallengeCompleted() async {
    final stats = await getStats();
    stats.challengesCompleted++;
    await saveStats(stats);
  }

  Future<void> updatePlaytime(int seconds) async {
    final stats = await getStats();
    stats.totalPlaytimeSeconds += seconds;
    await saveStats(stats);
  }

  Future<void> recordLevelCompleted(int levelNumber) async {
    final stats = await getStats();
    if (levelNumber > stats.highestLevelReached) {
      stats.highestLevelReached = levelNumber;
    }
    await saveStats(stats);
  }
}

class GameStatistics {
  int totalGamesPlayed;
  int totalGamesWon;
  int totalTilesMatched;
  int highestCombo;
  int fastestCompletion; // in seconds
  int fewestMoves;
  int totalScore;
  int totalPlaytimeSeconds;
  int boostersUsed;
  int challengesCompleted;
  int highestLevelReached;
  Map<String, int> tileTypeMatches;

  GameStatistics({
    this.totalGamesPlayed = 0,
    this.totalGamesWon = 0,
    this.totalTilesMatched = 0,
    this.highestCombo = 0,
    this.fastestCompletion = 0,
    this.fewestMoves = 0,
    this.totalScore = 0,
    this.totalPlaytimeSeconds = 0,
    this.boostersUsed = 0,
    this.challengesCompleted = 0,
    this.highestLevelReached = 0,
    Map<String, int>? tileTypeMatches,
  }) : tileTypeMatches = tileTypeMatches ?? {};

  double get winPercentage {
    if (totalGamesPlayed == 0) return 0;
    return (totalGamesWon / totalGamesPlayed) * 100;
  }

  String get totalPlaytime {
    final hours = totalPlaytimeSeconds ~/ 3600;
    final minutes = (totalPlaytimeSeconds % 3600) ~/ 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  String? get favoriteTileType {
    if (tileTypeMatches.isEmpty) return null;
    
    String? favorite;
    int maxCount = 0;
    
    for (final entry in tileTypeMatches.entries) {
      if (entry.value > maxCount) {
        maxCount = entry.value;
        favorite = entry.key;
      }
    }
    
    return favorite;
  }

  Map<String, dynamic> toJson() => {
    'totalGamesPlayed': totalGamesPlayed,
    'totalGamesWon': totalGamesWon,
    'totalTilesMatched': totalTilesMatched,
    'highestCombo': highestCombo,
    'fastestCompletion': fastestCompletion,
    'fewestMoves': fewestMoves,
    'totalScore': totalScore,
    'totalPlaytimeSeconds': totalPlaytimeSeconds,
    'boostersUsed': boostersUsed,
    'challengesCompleted': challengesCompleted,
    'highestLevelReached': highestLevelReached,
    'tileTypeMatches': tileTypeMatches,
  };

  factory GameStatistics.fromJson(Map<String, dynamic> json) {
    return GameStatistics(
      totalGamesPlayed: json['totalGamesPlayed'] ?? 0,
      totalGamesWon: json['totalGamesWon'] ?? 0,
      totalTilesMatched: json['totalTilesMatched'] ?? 0,
      highestCombo: json['highestCombo'] ?? 0,
      fastestCompletion: json['fastestCompletion'] ?? 0,
      fewestMoves: json['fewestMoves'] ?? 0,
      totalScore: json['totalScore'] ?? 0,
      totalPlaytimeSeconds: json['totalPlaytimeSeconds'] ?? 0,
      boostersUsed: json['boostersUsed'] ?? 0,
      challengesCompleted: json['challengesCompleted'] ?? 0,
      highestLevelReached: json['highestLevelReached'] ?? 0,
      tileTypeMatches: Map<String, int>.from(json['tileTypeMatches'] ?? {}),
    );
  }
}
