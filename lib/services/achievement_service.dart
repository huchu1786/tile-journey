import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

enum AchievementCategory {
  beginner,
  progression,
  skills,
  collection,
}

class AchievementService {
  static const String _keyUnlockedAchievements = 'unlocked_achievements';
  static const String _keyAchievementProgress = 'achievement_progress';

  static final List<Achievement> allAchievements = [
    // Beginner
    Achievement(
      id: 'first_win',
      category: AchievementCategory.beginner,
      title: 'First Win',
      description: 'Complete your first level',
      icon: '🎉',
      rewardCoins: 50,
      requiredProgress: 1,
    ),
    Achievement(
      id: 'getting_started',
      category: AchievementCategory.beginner,
      title: 'Getting Started',
      description: 'Complete 10 levels',
      icon: '🌱',
      rewardCoins: 100,
      requiredProgress: 10,
    ),
    Achievement(
      id: 'dedicated',
      category: AchievementCategory.beginner,
      title: 'Dedicated',
      description: 'Play 3 days in a row',
      icon: '📅',
      rewardCoins: 200,
      requiredProgress: 3,
    ),

    // Progression
    Achievement(
      id: 'level_master',
      category: AchievementCategory.progression,
      title: 'Level Master',
      description: 'Complete 50 levels',
      icon: '🎯',
      rewardCoins: 500,
      requiredProgress: 50,
    ),
    Achievement(
      id: 'expert_player',
      category: AchievementCategory.progression,
      title: 'Expert Player',
      description: 'Complete 100 levels',
      icon: '⭐',
      rewardCoins: 1000,
      requiredProgress: 100,
    ),
    Achievement(
      id: 'legend',
      category: AchievementCategory.progression,
      title: 'Legend',
      description: 'Complete 500 levels',
      icon: '👑',
      rewardCoins: 5000,
      requiredProgress: 500,
    ),
    Achievement(
      id: 'coin_collector',
      category: AchievementCategory.progression,
      title: 'Coin Collector',
      description: 'Earn 10,000 coins',
      icon: '💰',
      rewardCoins: 1000,
      requiredProgress: 10000,
    ),
    Achievement(
      id: 'rich',
      category: AchievementCategory.progression,
      title: 'Rich',
      description: 'Earn 50,000 coins',
      icon: '💎',
      rewardCoins: 5000,
      requiredProgress: 50000,
    ),

    // Skills
    Achievement(
      id: 'speedster',
      category: AchievementCategory.skills,
      title: 'Speedster',
      description: 'Complete a level in under 60 seconds',
      icon: '⚡',
      rewardCoins: 300,
      requiredProgress: 1,
    ),
    Achievement(
      id: 'perfectionist',
      category: AchievementCategory.skills,
      title: 'Perfectionist',
      description: 'Complete 10 levels without using hints',
      icon: '💯',
      rewardCoins: 500,
      requiredProgress: 10,
    ),
    Achievement(
      id: 'combo_king',
      category: AchievementCategory.skills,
      title: 'Combo King',
      description: 'Achieve a 5x combo',
      icon: '🔥',
      rewardCoins: 400,
      requiredProgress: 5,
    ),
    Achievement(
      id: 'combo_master',
      category: AchievementCategory.skills,
      title: 'Combo Master',
      description: 'Achieve a 10x combo',
      icon: '🌟',
      rewardCoins: 800,
      requiredProgress: 10,
    ),
    Achievement(
      id: 'efficient',
      category: AchievementCategory.skills,
      title: 'Efficient',
      description: 'Complete a level with less than 20 moves',
      icon: '🎪',
      rewardCoins: 300,
      requiredProgress: 1,
    ),

    // Collection
    Achievement(
      id: 'tile_collector',
      category: AchievementCategory.collection,
      title: 'Tile Collector',
      description: 'Match 1,000 tiles',
      icon: '🎨',
      rewardCoins: 800,
      requiredProgress: 1000,
    ),
    Achievement(
      id: 'tile_master',
      category: AchievementCategory.collection,
      title: 'Tile Master',
      description: 'Match 5,000 tiles',
      icon: '🖼️',
      rewardCoins: 2000,
      requiredProgress: 5000,
    ),
    Achievement(
      id: 'fruit_lover',
      category: AchievementCategory.collection,
      title: 'Fruit Lover',
      description: 'Match 500 fruit tiles',
      icon: '🍎',
      rewardCoins: 300,
      requiredProgress: 500,
    ),
    Achievement(
      id: 'animal_friend',
      category: AchievementCategory.collection,
      title: 'Animal Friend',
      description: 'Match 500 animal tiles',
      icon: '🐼',
      rewardCoins: 300,
      requiredProgress: 500,
    ),
    Achievement(
      id: 'flower_power',
      category: AchievementCategory.collection,
      title: 'Flower Power',
      description: 'Match 300 flower tiles',
      icon: '🌸',
      rewardCoins: 250,
      requiredProgress: 300,
    ),

    // Challenge achievements
    Achievement(
      id: 'challenge_starter',
      category: AchievementCategory.skills,
      title: 'Challenge Starter',
      description: 'Complete 5 daily challenges',
      icon: '🎁',
      rewardCoins: 500,
      requiredProgress: 5,
    ),
    Achievement(
      id: 'challenge_master',
      category: AchievementCategory.skills,
      title: 'Challenge Master',
      description: 'Complete 30 daily challenges',
      icon: '🏆',
      rewardCoins: 2000,
      requiredProgress: 30,
    ),

    // Streak achievements
    Achievement(
      id: 'week_warrior',
      category: AchievementCategory.beginner,
      title: 'Week Warrior',
      description: '7-day login streak',
      icon: '🔥',
      rewardCoins: 500,
      requiredProgress: 7,
    ),
    Achievement(
      id: 'month_champion',
      category: AchievementCategory.progression,
      title: 'Month Champion',
      description: '30-day login streak',
      icon: '🏅',
      rewardCoins: 2000,
      requiredProgress: 30,
    ),
  ];

  Future<List<String>> getUnlockedAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyUnlockedAchievements);
    
    if (jsonString == null) return [];
    
    final List<dynamic> decoded = jsonDecode(jsonString);
    return decoded.cast<String>();
  }

  Future<Map<String, int>> getAchievementProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyAchievementProgress);
    
    if (jsonString == null) return {};
    
    final Map<String, dynamic> decoded = jsonDecode(jsonString);
    return decoded.map((key, value) => MapEntry(key, value as int));
  }

  Future<List<Achievement>?> updateProgress(String achievementId, int progress) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get current progress
    final progressMap = await getAchievementProgress();
    final currentProgress = progressMap[achievementId] ?? 0;
    final newProgress = currentProgress + progress;
    
    // Update progress
    progressMap[achievementId] = newProgress;
    await prefs.setString(_keyAchievementProgress, jsonEncode(progressMap));
    
    // Check if achievement should be unlocked
    final achievement = allAchievements.firstWhere((a) => a.id == achievementId);
    
    if (newProgress >= achievement.requiredProgress) {
      return await _unlockAchievement(achievementId);
    }
    
    return null;
  }

  Future<List<Achievement>> _unlockAchievement(String achievementId) async {
    final prefs = await SharedPreferences.getInstance();
    final unlocked = await getUnlockedAchievements();
    
    if (unlocked.contains(achievementId)) {
      return []; // Already unlocked
    }
    
    unlocked.add(achievementId);
    await prefs.setString(_keyUnlockedAchievements, jsonEncode(unlocked));
    
    final achievement = allAchievements.firstWhere((a) => a.id == achievementId);
    return [achievement];
  }

  Future<List<Achievement>> checkMultipleAchievements(Map<String, int> updates) async {
    final List<Achievement> newlyUnlocked = [];
    
    for (final entry in updates.entries) {
      final unlocked = await updateProgress(entry.key, entry.value);
      if (unlocked != null && unlocked.isNotEmpty) {
        newlyUnlocked.addAll(unlocked);
      }
    }
    
    return newlyUnlocked;
  }

  Future<AchievementStats> getStats() async {
    final unlocked = await getUnlockedAchievements();
    final progress = await getAchievementProgress();
    
    return AchievementStats(
      totalAchievements: allAchievements.length,
      unlockedCount: unlocked.length,
      totalCoinsEarned: unlocked.fold(
        0,
        (sum, id) => sum + (allAchievements.firstWhere((a) => a.id == id).rewardCoins),
      ),
    );
  }
}

class Achievement {
  final String id;
  final AchievementCategory category;
  final String title;
  final String description;
  final String icon;
  final int rewardCoins;
  final int requiredProgress;

  Achievement({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.icon,
    required this.rewardCoins,
    required this.requiredProgress,
  });

  String get categoryName {
    switch (category) {
      case AchievementCategory.beginner:
        return 'Beginner';
      case AchievementCategory.progression:
        return 'Progression';
      case AchievementCategory.skills:
        return 'Skills';
      case AchievementCategory.collection:
        return 'Collection';
    }
  }
}

class AchievementStats {
  final int totalAchievements;
  final int unlockedCount;
  final int totalCoinsEarned;

  AchievementStats({
    required this.totalAchievements,
    required this.unlockedCount,
    required this.totalCoinsEarned,
  });

  double get completionPercentage => 
      (unlockedCount / totalAchievements) * 100;
}
