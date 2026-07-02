import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String keyHighestLevel = 'highest_level';

  Future<int> getHighestLevel() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(keyHighestLevel) ?? 1;
  }

  Future<void> saveHighestLevel(int level) async {
    final prefs = await SharedPreferences.getInstance();
    int currentHighest = prefs.getInt(keyHighestLevel) ?? 1;
    if (level > currentHighest) {
      await prefs.setInt(keyHighestLevel, level);
    }
  }
  
  Future<void> resetProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keyHighestLevel);
  }
}
