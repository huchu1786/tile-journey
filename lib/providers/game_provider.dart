import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;
import '../models/tile.dart';
import '../models/level.dart';
import '../services/level_generator.dart';
import '../services/sound_service.dart';

/// STRICT TILE SELECTION - PUZZLE GAME LOGIC
///
/// Rules:
/// 1. Only 100% uncovered tiles are selectable
/// 2. A tile is covered if ANY higher-layer tile overlaps it
/// 3. Overlap = within 1 row AND 1 col of each other
/// 4. Covered tiles stay disabled until covering tiles are removed
class GameProvider with ChangeNotifier {
  Level? _currentLevel;
  List<Tile> _selectedTiles = [];
  int _score = 0;
  int _moves = 0;
  int _highestLevel = 1;
  int _coins = 1000;
  bool _isGameOver = false;
  bool _isLevelComplete = false;
  int _comboCount = 0;
  int _maxCombo = 0;
  DateTime? _lastMatchTime;

  // ── Star rating & timer ───────────────────────────────────────────────────
  int _levelStars = 0;
  DateTime? _levelStartTime;
  int _totalTilesInLevel = 0;
  int _tilesMatchedInLevel = 0;
  Map<int, int> _levelStarsMap = {};

  // ── Hint highlight state ──────────────────────────────────────────────────
  List<String> _hintHighlightIds = [];
  bool _hintActive = false;

  // ── Combo popup ───────────────────────────────────────────────────────────
  String? _latestComboText;
  bool _showComboPopup = false;

  // ── Getters ───────────────────────────────────────────────────────────────
  Level? get currentLevel => _currentLevel;
  List<Tile> get selectedTiles => _selectedTiles;
  int get score => _score;
  int get moves => _moves;
  int get highestLevel => _highestLevel;
  int get coins => _coins;
  bool get isGameOver => _isGameOver;
  bool get isLevelComplete => _isLevelComplete;
  int get comboCount => _comboCount;
  int get maxCombo => _maxCombo;
  int get maxSlots => _currentLevel?.maxSlots ?? 7;
  int get remainingTiles =>
      _currentLevel?.tiles.where((t) => !t.isMatched && !t.inSlotBar).length ??
      0;

  // New getters
  int get levelStars => _levelStars;
  int get totalTilesInLevel => _totalTilesInLevel;
  int get tilesMatchedInLevel => _tilesMatchedInLevel;
  double get levelProgress =>
      _totalTilesInLevel == 0 ? 0 : _tilesMatchedInLevel / _totalTilesInLevel;
  List<String> get hintHighlightIds => _hintHighlightIds;
  bool get hintActive => _hintActive;
  String? get latestComboText => _latestComboText;
  bool get showComboPopup => _showComboPopup;
  Map<int, int> get levelStarsMap => _levelStarsMap;
  int get totalStarsEarned => _levelStarsMap.values.fold(0, (a, b) => a + b);
  int get levelsCompleted => _levelStarsMap.length;

  int getStarsForLevel(int level) => _levelStarsMap[level] ?? 0;

  final SoundService _soundService = SoundService();

  GameProvider() {
    _loadProgress();
    _soundService.initialize();
  }

  // ── Persistence ───────────────────────────────────────────────────────────

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    _highestLevel = prefs.getInt('highest_level') ?? 1;
    _coins = prefs.getInt('coins') ?? 1000;

    // Load stars map from individual keys
    final allKeys = prefs.getKeys();
    _levelStarsMap = {};
    for (final key in allKeys) {
      if (key.startsWith('stars_')) {
        final levelNum = int.tryParse(key.replaceFirst('stars_', ''));
        if (levelNum != null) {
          _levelStarsMap[levelNum] = prefs.getInt(key) ?? 0;
        }
      }
    }
    notifyListeners();
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('highest_level', _highestLevel);
    await prefs.setInt('coins', _coins);
    for (final entry in _levelStarsMap.entries) {
      await prefs.setInt('stars_${entry.key}', entry.value);
    }
  }

  Future<void> resetProgress() async {
    _highestLevel = 1;
    _coins = 1000;
    _levelStarsMap = {};
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await _saveProgress();
    notifyListeners();
  }

  void addCoins(int amount) {
    _coins += amount;
    if (amount > 0) _soundService.playCoins();
    _saveProgress();
    notifyListeners();
  }

  // ── Level start ───────────────────────────────────────────────────────────

  void startLevel(int levelNumber) {
    _currentLevel = LevelGenerator.generateLevel(levelNumber);
    _selectedTiles = [];
    _score = 0;
    _moves = 0;
    _comboCount = 0;
    _maxCombo = 0;
    _lastMatchTime = null;
    _isGameOver = false;
    _isLevelComplete = false;
    _levelStars = 0;
    _levelStartTime = DateTime.now();
    _hintHighlightIds = [];
    _hintActive = false;
    _latestComboText = null;
    _showComboPopup = false;

    _totalTilesInLevel =
        _currentLevel!.tiles.where((t) => !t.isMatched).length;
    _tilesMatchedInLevel = 0;

    _recalculateBlocked();
    notifyListeners();
  }

  // ── Blocked tile logic ────────────────────────────────────────────────────

  bool isTileBlocked(Tile tile) {
    if (_currentLevel == null) return true;
    if (tile.isMatched || tile.inSlotBar) return true;

    final tileRect = math.Rectangle(tile.col, tile.row, 1.0, 1.0);

    for (var other in _currentLevel!.tiles) {
      if (other.id == tile.id) continue;
      if (other.isMatched || other.inSlotBar) continue;
      if (other.layer <= tile.layer) continue;

      final otherRect = math.Rectangle(other.col, other.row, 1.0, 1.0);

      final bool overlaps = tileRect.left < otherRect.right - 0.001 &&
          tileRect.right > otherRect.left + 0.001 &&
          tileRect.top < otherRect.bottom - 0.001 &&
          tileRect.bottom > otherRect.top + 0.001;

      if (overlaps) return true;
    }
    return false;
  }

  void _recalculateBlocked() {
    if (_currentLevel == null) return;
    for (var tile in _currentLevel!.tiles) {
      tile.isBlocked = isTileBlocked(tile);
    }
  }

  // ── Tile selection ────────────────────────────────────────────────────────

  bool trySelectTile(Tile tile) {
    if (_isGameOver || _isLevelComplete) return false;
    if (tile.isMatched || tile.inSlotBar) return false;
    if (_selectedTiles.length >= maxSlots) return false;
    if (_selectedTiles.any((t) => t.id == tile.id)) return false;

    if (isTileBlocked(tile)) {
      _soundService.playInvalidMove();
      return false;
    }

    _clearHintHighlight();

    final index = _currentLevel!.tiles.indexWhere((t) => t.id == tile.id);
    if (index == -1) return false;

    _soundService.playTileSelect();

    _currentLevel!.tiles[index].inSlotBar = true;
    _currentLevel!.tiles[index].isSelected = true;
    _selectedTiles.add(_currentLevel!.tiles[index]);
    _moves++;

    _recalculateBlocked();
    _checkConsecutiveMatch();

    if (_selectedTiles.length >= maxSlots) {
      _isGameOver = true;
      _soundService.playGameOver();
    }

    _checkLevelComplete();
    notifyListeners();
    return true;
  }

  void selectTile(Tile tile) => trySelectTile(tile);

  // ── Match logic ───────────────────────────────────────────────────────────

  void _checkConsecutiveMatch() {
    if (_selectedTiles.length < 3) return;

    for (int i = 0; i <= _selectedTiles.length - 3; i++) {
      if (_selectedTiles[i].type == _selectedTiles[i + 1].type &&
          _selectedTiles[i + 1].type == _selectedTiles[i + 2].type) {
        _performMatch(i);
        return;
      }
    }
  }

  void _performMatch(int startIndex) {
    final matched = _selectedTiles.sublist(startIndex, startIndex + 3);
    _selectedTiles.removeRange(startIndex, startIndex + 3);

    for (var tile in matched) {
      final index = _currentLevel!.tiles.indexWhere((t) => t.id == tile.id);
      if (index != -1) {
        _currentLevel!.tiles[index].isMatched = true;
        _currentLevel!.tiles[index].inSlotBar = false;
      }
    }

    _tilesMatchedInLevel += 3;

    final now = DateTime.now();
    if (_lastMatchTime != null &&
        now.difference(_lastMatchTime!).inSeconds < 3) {
      _comboCount++;
      if (_comboCount > _maxCombo) _maxCombo = _comboCount;
      _soundService.playCombo(_comboCount);
      _latestComboText = 'COMBO ×$_comboCount!';
    } else {
      _comboCount = 1;
      _soundService.playMatch();
      _latestComboText = null;
    }
    _lastMatchTime = now;

    _score += 300 + (_comboCount - 1) * 150;

    // Trigger combo popup for combos >= 2
    if (_comboCount >= 2) {
      _showComboPopup = true;
      Future.delayed(const Duration(milliseconds: 1200), () {
        _showComboPopup = false;
        notifyListeners();
      });
    }

    _recalculateBlocked();
    _checkConsecutiveMatch();
  }

  void _checkLevelComplete() {
    if (_currentLevel!.tiles.every((t) => t.isMatched)) {
      _isLevelComplete = true;
      _soundService.playLevelComplete();

      // ── Star rating calculation ────────────────────────────────────────────
      final elapsed = _levelStartTime != null
          ? DateTime.now().difference(_levelStartTime!).inSeconds
          : 999;
      final optimalMoves = math.max((_totalTilesInLevel / 3).ceil(), 1);
      final moveRatio = _moves / optimalMoves;

      if (moveRatio <= 1.3 && elapsed < 120) {
        _levelStars = 3;
      } else if (moveRatio <= 1.8 || elapsed < 180) {
        _levelStars = 2;
      } else {
        _levelStars = 1;
      }

      // Save best stars
      final levelNum = _currentLevel!.number;
      if ((_levelStarsMap[levelNum] ?? 0) < _levelStars) {
        _levelStarsMap[levelNum] = _levelStars;
      }

      _coins += 50 + (_currentLevel!.number * 2);
      if (_currentLevel!.number >= _highestLevel) {
        _highestLevel = _currentLevel!.number + 1;
      }
      _saveProgress();
    }
  }

  // ── Hint highlight ────────────────────────────────────────────────────────

  void activateHintHighlight() {
    if (_currentLevel == null) return;

    final boardTiles = _currentLevel!.tiles
        .where((t) => !t.isMatched && !t.inSlotBar && !t.isBlocked)
        .toList();

    final grouped = <TileType, List<Tile>>{};
    for (var t in boardTiles) {
      grouped.putIfAbsent(t.type, () => []).add(t);
    }

    TileType? hintType;
    for (var entry in grouped.entries) {
      if (entry.value.length >= 3) {
        hintType = entry.key;
        break;
      }
    }

    if (hintType != null) {
      _hintHighlightIds =
          grouped[hintType]!.take(3).map((t) => t.id).toList();
      _hintActive = true;

      Future.delayed(const Duration(seconds: 3), () {
        _clearHintHighlight();
        notifyListeners();
      });
    }
    notifyListeners();
  }

  void _clearHintHighlight() {
    _hintHighlightIds = [];
    _hintActive = false;
  }

  // ── Boosters ──────────────────────────────────────────────────────────────

  void undoMove() {
    if (_selectedTiles.isEmpty || _coins < 20) return;

    _soundService.playUndo();
    _coins -= 20;
    final lastTile = _selectedTiles.removeLast();

    final index = _currentLevel!.tiles.indexWhere((t) => t.id == lastTile.id);
    if (index != -1) {
      _currentLevel!.tiles[index].inSlotBar = false;
      _currentLevel!.tiles[index].isSelected = false;
    }

    _isGameOver = false;
    _recalculateBlocked();
    _saveProgress();
    notifyListeners();
  }

  void useHint() {
    if (_coins < 50 || _currentLevel == null) return;
    _soundService.playHint();
    _coins -= 50;
    activateHintHighlight();
    _saveProgress();
    notifyListeners();
  }

  void useShuffle() {
    if (_coins < 100 || _currentLevel == null) return;

    _soundService.playShuffle();
    _coins -= 100;

    final boardTiles = _currentLevel!.tiles
        .where((t) => !t.isMatched && !t.inSlotBar)
        .toList();
    if (boardTiles.isEmpty) return;

    final positions = boardTiles.map((t) => (t.col, t.row, t.layer)).toList();
    positions.shuffle();

    for (int i = 0; i < boardTiles.length; i++) {
      final tile = boardTiles[i];
      final newPos = positions[i];
      final tileIndex =
          _currentLevel!.tiles.indexWhere((t) => t.id == tile.id);
      if (tileIndex != -1) {
        _currentLevel!.tiles[tileIndex] =
            _currentLevel!.tiles[tileIndex].copyWith(
          col: newPos.$1,
          row: newPos.$2,
          layer: newPos.$3,
        );
      }
    }

    _recalculateBlocked();
    _saveProgress();
    notifyListeners();
  }

  /// Magic Wand — auto-matches one triplet instantly (costs 150 coins)
  void useMagicWand() {
    if (_coins < 150 || _currentLevel == null) return;

    final boardTiles = _currentLevel!.tiles
        .where((t) => !t.isMatched && !t.inSlotBar)
        .toList();

    final grouped = <TileType, List<Tile>>{};
    for (var t in boardTiles) {
      grouped.putIfAbsent(t.type, () => []).add(t);
    }

    TileType? targetType;
    for (var entry in grouped.entries) {
      if (entry.value.length >= 3) {
        targetType = entry.key;
        break;
      }
    }

    if (targetType == null) return;

    _soundService.playPowerUp();
    _coins -= 150;

    final toMatch = grouped[targetType]!.take(3).toList();
    for (var tile in toMatch) {
      final index = _currentLevel!.tiles.indexWhere((t) => t.id == tile.id);
      if (index != -1) {
        _currentLevel!.tiles[index].isMatched = true;
        _currentLevel!.tiles[index].inSlotBar = false;
      }
    }

    _tilesMatchedInLevel += 3;
    _score += 300;

    _recalculateBlocked();
    _checkLevelComplete();
    _saveProgress();
    notifyListeners();
  }

  /// Bomb — removes up to 3 tiles from slot bar, freeing space (costs 200 coins)
  void useBomb() {
    if (_coins < 200 || _selectedTiles.isEmpty) return;

    _soundService.playPowerUp();
    _coins -= 200;

    final count = math.min(3, _selectedTiles.length);
    for (int i = 0; i < count; i++) {
      final tile = _selectedTiles.removeLast();
      final index = _currentLevel!.tiles.indexWhere((t) => t.id == tile.id);
      if (index != -1) {
        _currentLevel!.tiles[index].isMatched = true;
        _currentLevel!.tiles[index].inSlotBar = false;
      }
    }

    _isGameOver = false;
    _recalculateBlocked();
    _checkLevelComplete();
    _saveProgress();
    notifyListeners();
  }

  void reviveGame({bool forFree = false}) {
    if (!forFree) {
      if (_coins < 200) return;
      _coins -= 200;
    }

    int count = 0;
    while (_selectedTiles.isNotEmpty && count < 3) {
      final tile = _selectedTiles.removeLast();
      final index = _currentLevel!.tiles.indexWhere((t) => t.id == tile.id);
      if (index != -1) {
        _currentLevel!.tiles[index].inSlotBar = false;
        _currentLevel!.tiles[index].isSelected = false;
      }
      count++;
    }

    _isGameOver = false;
    _recalculateBlocked();
    _saveProgress();
    notifyListeners();
  }
}
