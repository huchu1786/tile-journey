import 'package:shared_preferences/shared_preferences.dart';

class DailyRewardService {
  static const String _keyLastLoginDate = 'last_login_date';
  static const String _keyLoginStreak = 'login_streak';
  static const String _keyLongestStreak = 'longest_streak';
  static const String _keyTodayRewardClaimed = 'today_reward_claimed';
  static const String _keyStreakWeekMultiplier = 'streak_week_multiplier';

  Future<DailyRewardInfo> checkDailyReward() async {
    final prefs = await SharedPreferences.getInstance();
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayString = today.toIso8601String();
    
    final lastLoginString = prefs.getString(_keyLastLoginDate);
    final currentStreak = prefs.getInt(_keyLoginStreak) ?? 0;
    final longestStreak = prefs.getInt(_keyLongestStreak) ?? 0;
    final todayRewardClaimed = prefs.getString(_keyTodayRewardClaimed) == todayString;
    final weekMultiplier = prefs.getInt(_keyStreakWeekMultiplier) ?? 0;

    if (todayRewardClaimed) {
      return DailyRewardInfo(
        canClaim: false,
        rewardAmount: 0,
        currentStreak: currentStreak,
        longestStreak: longestStreak,
        nextReward: _calculateReward(currentStreak + 1, weekMultiplier),
        isNewStreak: false,
      );
    }

    int newStreak = currentStreak;
    bool isNewStreak = false;
    int newWeekMultiplier = weekMultiplier;

    if (lastLoginString == null) {
      // First time login
      newStreak = 1;
      isNewStreak = true;
    } else {
      final lastLogin = DateTime.parse(lastLoginString);
      final daysDifference = today.difference(lastLogin).inDays;

      if (daysDifference == 1) {
        // Consecutive day
        newStreak = currentStreak + 1;
        isNewStreak = true;
        
        // Check if completed a week
        if (newStreak % 7 == 0) {
          newWeekMultiplier++;
        }
      } else if (daysDifference > 1) {
        // Streak broken
        newStreak = 1;
        isNewStreak = true;
        newWeekMultiplier = 0;
      } else {
        // Same day (shouldn't happen but handle it)
        newStreak = currentStreak;
      }
    }

    final rewardAmount = _calculateReward(newStreak, newWeekMultiplier);
    final newLongestStreak = newStreak > longestStreak ? newStreak : longestStreak;

    return DailyRewardInfo(
      canClaim: true,
      rewardAmount: rewardAmount,
      currentStreak: newStreak,
      longestStreak: newLongestStreak,
      nextReward: _calculateReward(newStreak + 1, newWeekMultiplier),
      isNewStreak: isNewStreak,
      streakMilestone: _checkStreakMilestone(newStreak),
      weekMultiplier: newWeekMultiplier,
    );
  }

  int _calculateReward(int streakDay, int weekMultiplier) {
    final dayInWeek = ((streakDay - 1) % 7) + 1;
    
    final baseRewards = {
      1: 100,
      2: 150,
      3: 200,
      4: 250,
      5: 300,
      6: 400,
      7: 500,
    };

    final baseReward = baseRewards[dayInWeek] ?? 100;
    final multiplier = 1.0 + (weekMultiplier * 0.1); // 10% bonus per week completed
    
    return (baseReward * multiplier).round();
  }

  StreakMilestone? _checkStreakMilestone(int streak) {
    if (streak == 7) {
      return StreakMilestone(
        days: 7,
        title: '7-Day Streak!',
        bonusCoins: 1000,
        message: 'Amazing dedication! 🔥',
      );
    } else if (streak == 30) {
      return StreakMilestone(
        days: 30,
        title: '30-Day Streak!',
        bonusCoins: 5000,
        message: 'Incredible commitment! 🌟',
      );
    } else if (streak == 100) {
      return StreakMilestone(
        days: 100,
        title: '100-Day Streak!',
        bonusCoins: 20000,
        message: 'Legendary dedication! 👑',
      );
    }
    return null;
  }

  Future<void> claimDailyReward(int streakDays, int weekMultiplier) async {
    final prefs = await SharedPreferences.getInstance();
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayString = today.toIso8601String();
    
    await prefs.setString(_keyLastLoginDate, todayString);
    await prefs.setInt(_keyLoginStreak, streakDays);
    await prefs.setString(_keyTodayRewardClaimed, todayString);
    await prefs.setInt(_keyStreakWeekMultiplier, weekMultiplier);
    
    final longestStreak = prefs.getInt(_keyLongestStreak) ?? 0;
    if (streakDays > longestStreak) {
      await prefs.setInt(_keyLongestStreak, streakDays);
    }
  }

  Future<void> resetStreak() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLoginStreak);
    await prefs.remove(_keyStreakWeekMultiplier);
  }
}

class DailyRewardInfo {
  final bool canClaim;
  final int rewardAmount;
  final int currentStreak;
  final int longestStreak;
  final int nextReward;
  final bool isNewStreak;
  final StreakMilestone? streakMilestone;
  final int weekMultiplier;

  DailyRewardInfo({
    required this.canClaim,
    required this.rewardAmount,
    required this.currentStreak,
    required this.longestStreak,
    required this.nextReward,
    required this.isNewStreak,
    this.streakMilestone,
    this.weekMultiplier = 0,
  });
}

class StreakMilestone {
  final int days;
  final String title;
  final int bonusCoins;
  final String message;

  StreakMilestone({
    required this.days,
    required this.title,
    required this.bonusCoins,
    required this.message,
  });
}
