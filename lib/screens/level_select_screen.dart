import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import 'game_screen.dart';
import 'dart:math' as math;

// ── Chapter definitions ───────────────────────────────────────────────────────

class Chapter {
  final String name;
  final String emoji;
  final String description;
  final int startLevel;
  final int endLevel;
  final List<Color> colors;

  const Chapter({
    required this.name,
    required this.emoji,
    required this.description,
    required this.startLevel,
    required this.endLevel,
    required this.colors,
  });
}

const List<Chapter> kChapters = [
  Chapter(
    name: 'Garden Paradise',
    emoji: '🌸',
    description: 'A serene garden of blooming flowers',
    startLevel: 1,
    endLevel: 30,
    colors: [Color(0xFF56AB2F), Color(0xFF00E676)],
  ),
  Chapter(
    name: 'Ocean Adventure',
    emoji: '🌊',
    description: 'Dive into the deep blue sea',
    startLevel: 31,
    endLevel: 60,
    colors: [Color(0xFF0288D1), Color(0xFF00B0FF)],
  ),
  Chapter(
    name: 'Mountain Quest',
    emoji: '🏔️',
    description: 'Conquer the misty peaks',
    startLevel: 61,
    endLevel: 100,
    colors: [Color(0xFF7B1FA2), Color(0xFFCE93D8)],
  ),
  Chapter(
    name: 'City Explorer',
    emoji: '🏙️',
    description: 'Navigate the neon cityscape',
    startLevel: 101,
    endLevel: 150,
    colors: [Color(0xFFF57F17), Color(0xFFFFD54F)],
  ),
  Chapter(
    name: 'Desert Oasis',
    emoji: '🌵',
    description: 'Find life in the golden sands',
    startLevel: 151,
    endLevel: 220,
    colors: [Color(0xFFE64A19), Color(0xFFFFCC02)],
  ),
  Chapter(
    name: 'Jungle Temple',
    emoji: '🌴',
    description: 'Ancient ruins and wild creatures',
    startLevel: 221,
    endLevel: 300,
    colors: [Color(0xFF2E7D32), Color(0xFF00BCD4)],
  ),
  Chapter(
    name: 'Arctic Tundra',
    emoji: '❄️',
    description: 'Crystal ice and polar wonders',
    startLevel: 301,
    endLevel: 400,
    colors: [Color(0xFF0097A7), Color(0xFF80DEEA)],
  ),
  Chapter(
    name: 'Space Odyssey',
    emoji: '🚀',
    description: 'Journey through the cosmos',
    startLevel: 401,
    endLevel: 550,
    colors: [Color(0xFF4527A0), Color(0xFF7C4DFF)],
  ),
  Chapter(
    name: 'Enchanted Forest',
    emoji: '🦄',
    description: 'Where magic meets mystery',
    startLevel: 551,
    endLevel: 750,
    colors: [Color(0xFFC2185B), Color(0xFFF48FB1)],
  ),
  Chapter(
    name: 'Dragon\'s Peak',
    emoji: '🐉',
    description: 'The ultimate tile challenge',
    startLevel: 751,
    endLevel: 1000,
    colors: [Color(0xFFB71C1C), Color(0xFFFF8A65)],
  ),
];

// ── Main screen ───────────────────────────────────────────────────────────────

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentChapterIndex = 0;

  @override
  void initState() {
    super.initState();
    final game = Provider.of<GameProvider>(context, listen: false);
    _currentChapterIndex = _getChapterForLevel(game.highestLevel);
    _tabController = TabController(
        length: kChapters.length,
        vsync: this,
        initialIndex: _currentChapterIndex);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _currentChapterIndex = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  int _getChapterForLevel(int level) {
    for (int i = 0; i < kChapters.length; i++) {
      if (level <= kChapters[i].endLevel) return i;
    }
    return kChapters.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    final chapter = kChapters[_currentChapterIndex];

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              chapter.colors[0].withOpacity(0.25),
              AppTheme.bgDeep,
              AppTheme.bgMid,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              _buildChapterTabBar(),
              _buildChapterInfoBanner(chapter),
              Expanded(
                child: Consumer<GameProvider>(
                  builder: (context, game, _) {
                    return TabBarView(
                      controller: _tabController,
                      children: kChapters.map((ch) {
                        return _buildChapterLevels(context, game, ch);
                      }).toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 44,
              height: 44,
              decoration: AppTheme.glassDecoration(radius: 14),
              child: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.white, size: 20),
            ),
          ),
          const Expanded(
            child: Text(
              'World Map',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
          ),
          Consumer<GameProvider>(
            builder: (context, game, _) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppTheme.goldGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppTheme.goldShadow,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('⭐', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 5),
                  Text(
                    '${game.totalStarsEarned}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      shadows: [Shadow(color: Colors.black38, blurRadius: 4)],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Chapter tab bar ───────────────────────────────────────────────────────

  Widget _buildChapterTabBar() {
    return SizedBox(
      height: 56,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: kChapters.length,
        itemBuilder: (context, i) {
          final ch = kChapters[i];
          final isSelected = i == _currentChapterIndex;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              _tabController.animateTo(i);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              padding: EdgeInsets.symmetric(
                horizontal: isSelected ? 14 : 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(colors: ch.colors)
                    : null,
                color: isSelected ? null : Colors.white.withOpacity(0.07),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? ch.colors[0].withOpacity(0.6)
                      : Colors.white.withOpacity(0.12),
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: ch.colors[0].withOpacity(0.45),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(ch.emoji,
                      style: TextStyle(fontSize: isSelected ? 18 : 16)),
                  if (isSelected) ...[
                    const SizedBox(width: 6),
                    Text(
                      ch.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Chapter info banner ───────────────────────────────────────────────────

  Widget _buildChapterInfoBanner(Chapter chapter) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            chapter.colors[0].withOpacity(0.25),
            chapter.colors[1].withOpacity(0.10),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: chapter.colors[0].withOpacity(0.35),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Text(chapter.emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (b) =>
                      LinearGradient(colors: chapter.colors).createShader(b),
                  child: Text(
                    chapter.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  chapter.description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: chapter.colors[0].withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: chapter.colors[0].withOpacity(0.4),
              ),
            ),
            child: Text(
              '${chapter.startLevel}–${chapter.endLevel}',
              style: TextStyle(
                color: chapter.colors[1],
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Level grid ────────────────────────────────────────────────────────────

  Widget _buildChapterLevels(
      BuildContext context, GameProvider game, Chapter chapter) {
    final levels = List.generate(
      chapter.endLevel - chapter.startLevel + 1,
      (i) => chapter.startLevel + i,
    );

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 30),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.88,
      ),
      itemCount: levels.length,
      itemBuilder: (context, i) {
        final level = levels[i];
        final isUnlocked = level <= game.highestLevel;
        final isCurrent = level == game.highestLevel;
        final stars = game.getStarsForLevel(level);
        final isCompleted = stars > 0;

        return GestureDetector(
          onTap: isUnlocked
              ? () {
                  HapticFeedback.selectionClick();
                  game.startLevel(level);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GameScreen()),
                  );
                }
              : null,
          child: _LevelNode(
            level: level,
            isUnlocked: isUnlocked,
            isCurrent: isCurrent,
            isCompleted: isCompleted,
            stars: stars,
            chapter: chapter,
          ),
        );
      },
    );
  }
}

// ── Level node widget ─────────────────────────────────────────────────────────

class _LevelNode extends StatefulWidget {
  final int level;
  final bool isUnlocked;
  final bool isCurrent;
  final bool isCompleted;
  final int stars;
  final Chapter chapter;

  const _LevelNode({
    required this.level,
    required this.isUnlocked,
    required this.isCurrent,
    required this.isCompleted,
    required this.stars,
    required this.chapter,
  });

  @override
  State<_LevelNode> createState() => _LevelNodeState();
}

class _LevelNodeState extends State<_LevelNode>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _glow = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
    if (widget.isCurrent) {
      _glowController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isUnlocked) {
      return _buildLocked();
    }
    return AnimatedBuilder(
      animation: _glow,
      builder: (_, __) => _buildUnlocked(),
    );
  }

  Widget _buildLocked() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: Colors.white.withOpacity(0.04),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.lock_rounded,
            color: Colors.white.withOpacity(0.18),
            size: 20,
          ),
          const SizedBox(height: 3),
          Text(
            '${widget.level}',
            style: TextStyle(
              color: Colors.white.withOpacity(0.18),
              fontSize: widget.level >= 100 ? 9 : 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnlocked() {
    final c1 = widget.chapter.colors[0];
    final c2 = widget.chapter.colors[1];
    final glowColor = widget.isCurrent ? Colors.amber : c1;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: widget.isCompleted
              ? [c1, c2]
              : [c1.withOpacity(0.5), c2.withOpacity(0.3)],
        ),
        border: Border.all(
          color: widget.isCurrent
              ? Colors.amber.withOpacity(_glow.value)
              : widget.isCompleted
                  ? c2.withOpacity(0.7)
                  : Colors.white.withOpacity(0.15),
          width: widget.isCurrent ? 2.5 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: glowColor
                .withOpacity(widget.isCurrent ? 0.55 * _glow.value : 0.25),
            blurRadius: widget.isCurrent ? 16 : 8,
            spreadRadius: widget.isCurrent ? 2 : 0,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Top-left shine
          Positioned(
            top: 3,
            left: 3,
            right: 3,
            height: 8,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.35),
                    Colors.white.withOpacity(0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),

          // Content
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${widget.level}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: widget.level >= 100 ? 11 : 14,
                  fontWeight: FontWeight.w900,
                  shadows: const [
                    Shadow(color: Colors.black38, blurRadius: 4),
                  ],
                ),
              ),
              if (widget.isCompleted)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (si) => Icon(
                        si < widget.stars ? Icons.star_rounded : Icons.star_outline_rounded,
                        size: 9,
                        color: si < widget.stars
                            ? Colors.amber
                            : Colors.white.withOpacity(0.3),
                        shadows: si < widget.stars
                            ? [
                                const Shadow(
                                  color: Colors.orange,
                                  blurRadius: 4,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                ),
              if (widget.isCurrent && !widget.isCompleted)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    size: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
