import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/game_provider.dart';
import '../services/ad_service.dart';
import '../services/sound_service.dart';
import '../widgets/slot_bar.dart';
import '../widgets/game_dialogs.dart';
import '../widgets/level_progress_bar.dart';
import '../widgets/combo_popup.dart';
import '../models/tile.dart';
import 'dart:math' as math;

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _hasShownDialog = false;
  final AdService _adService = AdService();
  final SoundService _soundService = SoundService();
  final GlobalKey _slotBarKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkGameState());
  }

  void _checkGameState() {
    if (!mounted) return;
    final game = Provider.of<GameProvider>(context, listen: false);

    if (!game.isGameOver && !game.isLevelComplete) {
      _hasShownDialog = false;
      return;
    }

    if (_hasShownDialog) return;

    if (game.isLevelComplete) {
      _hasShownDialog = true;
      _adService.showInterstitialAfterLevel();
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) GameDialogs.showLevelComplete(context);
      });
    } else if (game.isGameOver) {
      _hasShownDialog = true;
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) GameDialogs.showGameOver(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(_getBackgroundImage(context)),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.white.withOpacity(0.15),
              BlendMode.lighten,
            ),
          ),
        ),
        child: SafeArea(
          child: Consumer<GameProvider>(
            builder: (context, game, _) {
              WidgetsBinding.instance
                  .addPostFrameCallback((_) => _checkGameState());

              if (game.currentLevel == null) {
                return const Center(
                    child: CircularProgressIndicator(color: Colors.white));
              }

              return Stack(
                children: [
                  // Main game layout
                  Column(
                    children: [
                      const SizedBox(height: 8),
                      _buildHeader(context, game)
                          .animate()
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: -0.2, end: 0),
                      const SizedBox(height: 6),
                      // Progress bar
                      const LevelProgressBar(),
                      const SizedBox(height: 8),
                      SlotBar(key: _slotBarKey)
                          .animate()
                          .fadeIn(duration: 500.ms, delay: 200.ms)
                          .scale(begin: const Offset(0.9, 0.9)),
                      const SizedBox(height: 10),
                      Expanded(child: _buildGameBoard(game)),
                      _buildControls(context, game)
                          .animate()
                          .fadeIn(duration: 600.ms, delay: 400.ms)
                          .slideY(begin: 0.2, end: 0),
                      // Ad banner below controls
                      _adService.getBannerAdWidget(),
                      const SizedBox(height: 12),
                    ],
                  ),

                  // Combo popup overlay (centered)
                  const Positioned.fill(
                    child: ComboPopup(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGameBoard(GameProvider game) {
    final level = game.currentLevel!;
    final boardTiles =
        level.tiles.where((t) => !t.isMatched && !t.inSlotBar).toList();
    boardTiles.sort((a, b) => a.layer.compareTo(b.layer));

    return LayoutBuilder(
      builder: (context, constraints) {
        final boardWidth = constraints.maxWidth * 0.94;
        final tileSize =
            math.min(boardWidth / 6.5, constraints.maxHeight / 8.5);

        final offsetX = (constraints.maxWidth - (tileSize * 5.5)) / 2;
        final offsetY = (constraints.maxHeight - (tileSize * 7.0)) / 2;

        return Stack(
          children: boardTiles.map((tile) {
            final isBlocked = tile.isBlocked;
            final isHinted = game.hintHighlightIds.contains(tile.id);

            final x = offsetX + (tile.col * tileSize * 0.85);
            final y = offsetY + (tile.row * tileSize * 0.90) - (tile.layer * 4);

            return Positioned(
              left: x,
              top: y,
              child: _Premium3DTile(
                key: ValueKey(tile.id),
                tile: tile,
                size: tileSize,
                isBlocked: isBlocked,
                isHinted: isHinted,
                onTap: () => game.trySelectTile(tile),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  String _getBackgroundImage(BuildContext context) {
    final game = Provider.of<GameProvider>(context, listen: false);
    final level = game.currentLevel?.number ?? 1;
    final backgrounds = [
      'assets/images/background_mountains_1767954406554.png',
      'assets/images/background_waterfall.png',
      'assets/images/background_paris_1767954424035.png',
      'assets/images/background_sunset.png',
      'assets/images/background_beach_1767954442540.png',
      'assets/images/background_tropical.png',
    ];
    return backgrounds[(level - 1) % backgrounds.length];
  }

  Widget _buildHeader(BuildContext context, GameProvider game) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x1AFFFFFF), Color(0x08FFFFFF)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.14), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.30),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Pause button
          GestureDetector(
            onTap: () => _showPauseMenu(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF00E676), Color(0xFF00897B)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00E676).withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(Icons.pause_rounded, color: Colors.white, size: 22),
            ),
          ),

          const SizedBox(width: 8),

          // Coin display
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.4),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Row(
              children: [
                const Text('💰', style: TextStyle(fontSize: 13)),
                const SizedBox(width: 4),
                Text(
                  '${game.coins}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    color: Colors.white,
                    shadows: [Shadow(color: Colors.black38, blurRadius: 4)],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 6),

          // FREE button
          GestureDetector(
            onTap: () => _showRewardedAdForCoins(game),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFBE4BDB), Color(0xFF7B2FFF)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFBE4BDB).withOpacity(0.4),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: const Row(children: [
                Icon(Icons.play_circle_outline, color: Colors.white, size: 15),
                SizedBox(width: 3),
                Text('FREE',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                        color: Colors.white,
                        letterSpacing: 0.5)),
              ]),
            ),
          ).animate(onPlay: (controller) => controller.repeat(reverse: true))
            .shimmer(duration: 2000.ms, color: Colors.white24)
            .scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 1000.ms),

          // Live stars
          Expanded(child: _buildLiveStars(game)),

          const SizedBox(width: 6),

          // Level badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00D4FF), Color(0xFF0066FF)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00D4FF).withOpacity(0.4),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('LEVEL',
                    style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                        color: Colors.white70,
                        letterSpacing: 1)),
                Text(
                  '${game.currentLevel!.number}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Live star count based on moves vs optimal
  Widget _buildLiveStars(GameProvider game) {
    final optimal = math.max((game.totalTilesInLevel / 3).ceil(), 1);
    final ratio = game.moves / optimal;
    final stars = ratio <= 1.3 ? 3 : ratio <= 1.8 ? 2 : 1;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1),
          child: Icon(
            Icons.star,
            size: 22,
            color: i < stars ? Colors.amber : Colors.grey.withOpacity(0.4),
            shadows: i < stars
                ? const [Shadow(color: Colors.orange, blurRadius: 4)]
                : null,
          ),
        );
      }),
    );
  }

  Widget _buildControls(BuildContext context, GameProvider game) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x18FFFFFF), Color(0x08FFFFFF)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withOpacity(0.14), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Undo (20 coins)
          _buildBoosterButton(
            emoji: '↩️',
            label: '20',
            color: const Color(0xFF2196F3),
            isEnabled: game.coins >= 20 && game.selectedTiles.isNotEmpty,
            onTap: () => _handleBoosterTap(game, 'undo', 20),
          ),
          // Hint (50 coins)
          _buildBoosterButton(
            emoji: '💡',
            label: '50',
            color: const Color(0xFFFFD700),
            isEnabled: game.coins >= 50,
            onTap: () => _handleBoosterTap(game, 'hint', 50),
          ),
          // Shuffle (100 coins) - center, larger
          _buildBoosterButton(
            emoji: '🔀',
            label: '100',
            color: const Color(0xFFFF9800),
            isEnabled: game.coins >= 100,
            onTap: () => _handleBoosterTap(game, 'shuffle', 100),
            isCenter: true,
          ),
          // Magic Wand (150 coins)
          _buildBoosterButton(
            emoji: '🪄',
            label: '150',
            color: const Color(0xFF9C27B0),
            isEnabled: game.coins >= 150,
            onTap: () => _handleBoosterTap(game, 'wand', 150),
          ),
          // Bomb (200 coins)
          _buildBoosterButton(
            emoji: '💣',
            label: '200',
            color: const Color(0xFFF44336),
            isEnabled: game.coins >= 200 && game.selectedTiles.isNotEmpty,
            onTap: () => _handleBoosterTap(game, 'bomb', 200),
          ),
        ],
      ),
    );
  }

  Widget _buildBoosterButton({
    required String emoji,
    required String label,
    required Color color,
    required bool isEnabled,
    required VoidCallback onTap,
    bool isCenter = false,
  }) {
    final btnSize = isCenter ? 58.0 : 46.0;
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Opacity(
        opacity: isEnabled ? 1.0 : 0.35,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: btnSize,
              height: btnSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.withOpacity(isCenter ? 0.85 : 0.7),
                    color.withOpacity(isCenter ? 0.55 : 0.35),
                  ],
                ),
                border: Border.all(
                  color: color.withOpacity(0.6),
                  width: isCenter ? 2.5 : 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                  if (isEnabled)
                    BoxShadow(
                      color: color.withOpacity(0.45),
                      blurRadius: isCenter ? 16 : 10,
                      spreadRadius: isCenter ? 1 : 0,
                    ),
                ],
              ),
              child: Center(
                child: Text(emoji,
                    style: TextStyle(fontSize: isCenter ? 24 : 19)),
              ),
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: color,
                    shadows: [
                      Shadow(color: color.withOpacity(0.4), blurRadius: 4),
                    ],
                  ),
                ),
                const Text('🪙', style: TextStyle(fontSize: 8)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleBoosterTap(GameProvider game, String type, int cost) {
    if (game.coins >= cost) {
      HapticFeedback.mediumImpact();
      if (type == 'undo') game.undoMove();
      if (type == 'hint') game.useHint();
      if (type == 'shuffle') game.useShuffle();
      if (type == 'wand') game.useMagicWand();
      if (type == 'bomb') game.useBomb();
    } else {
      _showAdForBooster(game, type);
    }
  }

  void _showPauseMenu(BuildContext context) {
    _soundService.playButtonClick();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2E5A8F), Color(0xFF1a1a2e)],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white30,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text('⏸️ PAUSED',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 24),
            ListTile(
              leading: Icon(
                _soundService.isSoundEnabled
                    ? Icons.volume_up
                    : Icons.volume_off,
                color: Colors.white,
              ),
              title: const Text('Sound', style: TextStyle(color: Colors.white)),
              trailing: Switch(
                value: _soundService.isSoundEnabled,
                onChanged: (value) {
                  _soundService.toggleSound();
                  Navigator.pop(context);
                  _showPauseMenu(context);
                },
                activeColor: Colors.green,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('▶ RESUME',
                    style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('🏠 QUIT TO HOME',
                    style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showAdForBooster(GameProvider game, String type) {
    if (_adService.isRewardedLoaded) {
      _adService.showRewardedAd(onReward: (amount) {
        if (type == 'undo') {
          game.addCoins(20);
          game.undoMove();
        }
        if (type == 'hint') {
          game.addCoins(50);
          game.useHint();
        }
        if (type == 'shuffle') {
          game.addCoins(100);
          game.useShuffle();
        }
        if (type == 'wand') {
          game.addCoins(150);
          game.useMagicWand();
        }
        if (type == 'bomb') {
          game.addCoins(200);
          game.useBomb();
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✨ Free $type activated!'),
            backgroundColor: Colors.green,
          ),
        );
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ad not ready. Earn more coins or try later.')),
      );
    }
  }

  void _showRewardedAdForCoins(GameProvider game) {
    if (_adService.isRewardedLoaded) {
      _adService.showRewardedAd(onReward: (amount) {
        game.addCoins(100);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('🎉 +100 Coins!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        }
      });
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ad not ready yet, please try again')),
        );
      }
    }
  }
}

// ── Premium 3D Tile widget ────────────────────────────────────────────────────

class _Premium3DTile extends StatefulWidget {
  final Tile tile;
  final double size;
  final bool isBlocked;
  final bool isHinted;
  final VoidCallback onTap;

  const _Premium3DTile({
    super.key,
    required this.tile,
    required this.size,
    required this.isBlocked,
    required this.isHinted,
    required this.onTap,
  });

  @override
  State<_Premium3DTile> createState() => _Premium3DTileState();
}

class _Premium3DTileState extends State<_Premium3DTile>
    with TickerProviderStateMixin {
  late AnimationController _shakeController;
  late AnimationController _hintController;
  late Animation<double> _hintGlow;
  final SoundService _soundService = SoundService();

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    _hintController = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    )..repeat(reverse: true);
    _hintGlow = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _hintController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _hintController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (_shakeController.isAnimating) return;
    _shakeController.forward(from: 0.0);
    HapticFeedback.selectionClick();

    if (widget.isBlocked) {
      _soundService.playInvalidMove();
    } else {
      _soundService.playTileSelect();
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = widget.size * 0.18;
    final baseHeight = widget.size * 0.15;

    return AnimatedBuilder(
      animation: Listenable.merge([_shakeController, _hintController]),
      builder: (context, child) {
        final progress = _shakeController.value;
        final shake =
            progress > 0 ? math.sin(progress * math.pi * 4) * 6 * (1 - progress) : 0.0;

        return Transform.translate(
          offset: Offset(shake, 0),
          child: GestureDetector(
            onTap: _handleTap,
            child: SizedBox(
              width: widget.size,
              height: widget.size + baseHeight,
              child: Stack(
                children: [
                  // Hint glow ring
                  if (widget.isHinted)
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _hintGlow,
                        builder: (_, __) => Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(borderRadius + 4),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.amber
                                    .withOpacity(0.6 * _hintGlow.value),
                                blurRadius: 18,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Bottom 3D edge
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: widget.size,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: widget.isBlocked
                              ? [const Color(0xFF8899AA), const Color(0xFF667788)]
                              : [
                                  const Color(0xFF6B9BD0),
                                  const Color(0xFF4A7AB0),
                                ],
                        ),
                        borderRadius: BorderRadius.circular(borderRadius),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Main tile face
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: widget.size - 2,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: widget.isHinted
                              ? [
                                  Colors.amber.shade200,
                                  Colors.amber.shade100,
                                ]
                              : widget.isBlocked
                                  ? [
                                      Colors.blueGrey.shade800,
                                      Colors.blueGrey.shade900,
                                    ]
                                  : [
                                      Color.lerp(Colors.white,
                                          widget.tile.color, 0.28)!,
                                      Color.lerp(const Color(0xFFF0F4FF),
                                          widget.tile.color, 0.18)!,
                                    ],
                        ),
                        borderRadius: BorderRadius.circular(borderRadius),
                        border: Border.all(
                          color: widget.isHinted
                              ? Colors.amber.shade400
                              : widget.isBlocked
                                  ? Colors.blueGrey.shade600
                                  : widget.tile.color.withOpacity(0.55),
                          width: widget.isHinted ? 2.5 : 1.8,
                        ),
                      ),
                      child: Stack(
                        children: [
                          // Shine highlight
                          Positioned(
                            top: 2,
                            left: 4,
                            right: 4,
                            height: widget.size * 0.2,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white.withOpacity(0.6),
                                    Colors.white.withOpacity(0.0),
                                  ],
                                ),
                                borderRadius:
                                    BorderRadius.circular(borderRadius - 2),
                              ),
                            ),
                          ),
                          // Emoji
                          Center(
                            child: Opacity(
                              opacity: widget.isBlocked ? 0.35 : 1.0,
                              child: Text(
                                widget.tile.emoji,
                                style: TextStyle(
                                  fontSize: widget.size * 0.55,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Dark overlay for blocked tiles
                  if (widget.isBlocked)
                    Positioned.fill(
                      bottom: baseHeight,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(borderRadius),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
