import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/level.dart';
import 'level_generator.dart';

enum ChallengeType {
  speedRun,    // Complete in under X seconds
  moveLimit,   // Complete with max X moves
  perfectGame, // No mistakes (slot bar never full)
  noHints,     // Complete without using any boosters
}

class DailyChallengeService {
  static const String _keyLastChallengeDate = 'last_challenge_date';
  static const String _keyChallengeCompleted = 'challenge_completed';
  static const String _keyBestTime = 'challenge_best_time';
  static const String _keyBestMoves = 'challenge_best_moves';
  static const String _keyChallengesCompleted = 'total_challenges_completed';

  DailyChallenge getTodaysChallenge() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // Use date as seed for consistent daily challenge
    final seed = today.year * 10000 + today.month * 100 + today.day;
    final random = Random(seed);
    
    // Select challenge type
    final typeIndex = random.nextInt(ChallengeType.values.length);
    final type = ChallengeType.values[typeIndex];
    
    // Generate level (moderate difficulty)
    final levelNumber = 20 + random.nextInt(30); // Levels 20-50
    final level = LevelGenerator.generateLevel(levelNumber);
    
    // Determine challenge parameters
    int? timeLimit;
    int? moveLimit;
    int rewardCoins;
    String description;
    String title;

    switch (type) {
      case ChallengeType.speedRun:
        timeLimit = 90 + random.nextInt(60); // 90-150 seconds
        rewardCoins = 800;
        title = 'Speed Run Challenge';
        description = 'Complete the level in under $timeLimit seconds!';
        break;
      
      case ChallengeType.moveLimit:
        moveLimit = 25 + random.nextInt(20); // 25-45 moves
        rewardCoins = 1000;
        title = 'Move Master Challenge';
        description = 'Complete the level using maximum $moveLimit moves!';
        break;
      
      case ChallengeType.perfectGame:
        rewardCoins = 1200;
        title = 'Perfect Game Challenge';
        description = 'Complete without filling the slot bar!';
        break;
      
      case ChallengeType.noHints:
        rewardCoins = 700;
        title = 'No Help Challenge';
        description = 'Complete without using any boosters!';
        break;
    }

    return DailyChallenge(
      date: today,
      type: type,
      level: level,
      timeLimit: timeLimit,
      moveLimit: moveLimit,
      rewardCoins: rewardCoins,
      title: title,
      description: description,
    );
  }

  Future<DailyChallengeStatus> getChallengeStatus() async {
    final prefs = await SharedPreferences.getInstance();
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayString = today.toIso8601String();
    
    final lastChallengeDate = prefs.getString(_keyLastChallengeDate);
    final isCompleted = lastChallengeDate == todayString && 
                       (prefs.getBool(_keyChallengeCompleted) ?? false);
    
    final bestTime = prefs.getInt(_keyBestTime) ?? 0;
    final bestMoves = prefs.getInt(_keyBestMoves) ?? 0;
    final totalCompleted = prefs.getInt(_keyChallengesCompleted) ?? 0;

    return DailyChallengeStatus(
      isCompleted: isCompleted,
      bestTime: bestTime,
      bestMoves: bestMoves,
      totalChallengesCompleted: totalCompleted,
    );
  }

  Future<void> markChallengeComplete({
    required int timeTaken,
    required int movesTaken,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayString = today.toIso8601String();
    
    await prefs.setString(_keyLastChallengeDate, todayString);
    await prefs.setBool(_keyChallengeCompleted, true);
    
    // Update best scores
    final currentBestTime = prefs.getInt(_keyBestTime) ?? 999999;
    final currentBestMoves = prefs.getInt(_keyBestMoves) ?? 999999;
    
    if (timeTaken < currentBestTime) {
      await prefs.setInt(_keyBestTime, timeTaken);
    }
    if (movesTaken < currentBestMoves) {
      await prefs.setInt(_keyBestMoves, movesTaken);
    }
    
    // Increment total challenges completed
    final totalCompleted = (prefs.getInt(_keyChallengesCompleted) ?? 0) + 1;
    await prefs.setInt(_keyChallengesCompleted, totalCompleted);
  }

  bool validateChallenge({
    required ChallengeType type,
    required int timeTaken,
    required int movesTaken,
    required bool usedHints,
    required int maxSlotsFilled,
    int? timeLimit,
    int? moveLimit,
  }) {
    switch (type) {
      case ChallengeType.speedRun:
        return timeTaken <= (timeLimit ?? 120);
      
      case ChallengeType.moveLimit:
        return movesTaken <= (moveLimit ?? 30);
      
      case ChallengeType.perfectGame:
        return maxSlotsFilled < 7; // Never filled the slot bar
      
      case ChallengeType.noHints:
        return !usedHints;
    }
  }
}

class DailyChallenge {
  final DateTime date;
  final ChallengeType type;
  final Level level;
  final int? timeLimit;
  final int? moveLimit;
  final int rewardCoins;
  final String title;
  final String description;

  DailyChallenge({
    required this.date,
    required this.type,
    required this.level,
    this.timeLimit,
    this.moveLimit,
    required this.rewardCoins,
    required this.title,
    required this.description,
  });

  String get icon {
    switch (type) {
      case ChallengeType.speedRun:
        return '⚡';
      case ChallengeType.moveLimit:
        return '🎯';
      case ChallengeType.perfectGame:
        return '💎';
      case ChallengeType.noHints:
        return '🚫';
    }
  }
}

class DailyChallengeStatus {
  final bool isCompleted;
  final int bestTime;
  final int bestMoves;
  final int totalChallengesCompleted;

  DailyChallengeStatus({
    required this.isCompleted,
    required this.bestTime,
    required this.bestMoves,
    required this.totalChallengesCompleted,
  });
}
