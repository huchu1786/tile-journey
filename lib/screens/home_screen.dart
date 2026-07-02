import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../services/ad_service.dart';
import '../services/sound_service.dart';
import '../services/daily_reward_service.dart';
import '../widgets/daily_reward_dialog.dart';
import '../theme/app_theme.dart';
import 'game_screen.dart';
import 'level_select_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'dart:math' as math;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _pulseController;
  late AnimationController _bgController;
  late AnimationController _particleController;
  late Animation<double> _floatAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _bgAnimation;

  DailyRewardInfo? _rewardInfo;
  bool _checkedDailyReward = false;

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);
    _floatAnimation = Tween<double>(begin: 0, end: 12).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.055).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _bgController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat(reverse: true);
    _bgAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_bgController);

    _particleController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) => _checkDailyReward());
  }

  @override
  void dispose() {
    _floatController.dispose();
    _pulseController.dispose();
    _bgController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  Future<void> _checkDailyReward() async {
    if (_checkedDailyReward) return;
    _checkedDailyReward = true;
    final info = await DailyRewardService().checkDailyReward();
    if (mounted) {
      setState(() => _rewardInfo = info);
      if (info.canClaim) {
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => DailyRewardDialog(
              rewardInfo: info,
              onClaimed: () {
                Navigator.pop(context);
                _loadStreak();
              },
            ),
          );
        }
      }
    }
  }

  Future<void> _loadStreak() async {
    final info = await DailyRewardService().checkDailyReward();
    if (mounted) setState(() => _rewardInfo = info);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => await _showExitDialog(context) ?? false,
      child: Scaffold(
        body: AnimatedBuilder(
          animation: _bgAnimation,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(
                      const Color(0xFF080B1A),
                      const Color(0xFF1A0533),
                      _bgAnimation.value,
                    )!,
                    Color.lerp(
                      const Color(0xFF0F1530),
                      const Color(0xFF0D1B4A),
                      _bgAnimation.value,
                    )!,
                    Color.lerp(
                      const Color(0xFF051E35),
                      const Color(0xFF1A0E3B),
                      _bgAnimation.value,
                    )!,
                  ],
                ),
              ),
              child: child,
            );
          },
          child: SafeArea(
            child: Stack(
              children: [
                // ── Deep-space particles ──────────────────────────────────────
                ..._buildParticles(),
                // ── Background floating glows ─────────────────────────────────
                ..._buildGlowOrbs(),
                // ── Background tile decorations ───────────────────────────────
                ..._buildBackgroundDecorations(),

                SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: MediaQuery.of(context).size.height -
                          MediaQuery.of(context).padding.top -
                          MediaQuery.of(context).padding.bottom,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          _buildTopBar(context),
                          const SizedBox(height: 6),
                          _buildStreakBanner(),
                          const Spacer(),
                          _buildFloatingTilesRow(),
                          const SizedBox(height: 20),
                          _buildGameTitle(),
                          const SizedBox(height: 8),
                          _buildSubtitle(),
                          const SizedBox(height: 36),
                          _buildPlayButton(context),
                          const SizedBox(height: 28),
                          _buildBottomNavRow(context),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Particles (tiny dots) ─────────────────────────────────────────────────

  List<Widget> _buildParticles() {
    final rand = math.Random(99);
    final size = MediaQuery.of(context).size;
    return List.generate(18, (i) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      final r = 1.5 + rand.nextDouble() * 2;
      final colors = [
        AppTheme.neonBlue,
        AppTheme.neonPink,
        AppTheme.neonGold,
        AppTheme.neonGreen,
      ];
      final c = colors[i % colors.length];
      return Positioned(
        left: x,
        top: y,
        child: AnimatedBuilder(
          animation: _particleController,
          builder: (_, __) {
            final t = (_particleController.value + i * 0.055) % 1.0;
            final opacity = math.sin(t * math.pi) * 0.5;
            return Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Container(
                width: r * 2,
                height: r * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c,
                  boxShadow: [
                    BoxShadow(color: c.withOpacity(0.5), blurRadius: 4),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }

  // ── Glow orbs ─────────────────────────────────────────────────────────────

  List<Widget> _buildGlowOrbs() {
    return [
      Positioned(
        top: -60,
        right: -40,
        child: AnimatedBuilder(
          animation: _bgAnimation,
          builder: (_, __) => Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppTheme.neonPurple.withOpacity(0.18 + _bgAnimation.value * 0.06),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
      Positioned(
        bottom: 80,
        left: -50,
        child: AnimatedBuilder(
          animation: _bgAnimation,
          builder: (_, __) => Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppTheme.neonBlue.withOpacity(0.12 + (1 - _bgAnimation.value) * 0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
    ];
  }

  // ── Background decorations ────────────────────────────────────────────────

  List<Widget> _buildBackgroundDecorations() {
    const emojis = ['🍎', '🌸', '🐼', '⭐', '🦋', '🍇', '🌺', '🐬'];
    final rand = math.Random(42);
    final size = MediaQuery.of(context).size;
    return List.generate(8, (i) {
      final x = rand.nextDouble();
      final y = rand.nextDouble();
      final fontSize = 28.0 + rand.nextDouble() * 16;
      return Positioned(
        left: x * size.width,
        top: y * size.height * 0.75,
        child: Opacity(
          opacity: 0.10 + rand.nextDouble() * 0.08,
          child: Text(
            emojis[i % emojis.length],
            style: TextStyle(fontSize: fontSize),
          ),
        ),
      );
    });
  }

  // ── Top bar ───────────────────────────────────────────────────────────────

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Consumer<GameProvider>(
            builder: (context, game, _) => _buildCoinChip(game.coins),
          ),
          const Spacer(),
          _buildGlassIconButton(
            icon: Icons.bar_chart_rounded,
            color: AppTheme.neonGreen,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const StatsScreen())),
          ),
          const SizedBox(width: 10),
          _buildGlassIconButton(
            icon: Icons.settings_rounded,
            color: AppTheme.neonBlue.withOpacity(0.9),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
    );
  }

  Widget _buildCoinChip(int coins) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        gradient: AppTheme.goldGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        boxShadow: AppTheme.goldShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('💰', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 6),
          Text(
            '$coins',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              shadows: [Shadow(color: Colors.black38, blurRadius: 4)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassIconButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.18),
              color.withOpacity(0.08),
            ],
          ),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }

  // ── Streak banner ─────────────────────────────────────────────────────────

  Widget _buildStreakBanner() {
    final streak = _rewardInfo?.currentStreak ?? 0;
    final canClaim = _rewardInfo?.canClaim ?? false;

    return GestureDetector(
      onTap: () async {
        final info = await DailyRewardService().checkDailyReward();
        if (mounted && info.canClaim) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => DailyRewardDialog(
              rewardInfo: info,
              onClaimed: () {
                Navigator.pop(context);
                _loadStreak();
              },
            ),
          );
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('✅ Daily reward already claimed! Come back tomorrow.'),
              backgroundColor: AppTheme.neonGreen.withOpacity(0.85),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      },
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (_, child) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 18),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            decoration: BoxDecoration(
              gradient: canClaim
                  ? LinearGradient(
                      colors: [
                        const Color(0xFFFF6B35).withOpacity(0.9),
                        const Color(0xFFFF1744).withOpacity(0.85),
                      ],
                    )
                  : AppTheme.glassDecoration(radius: 16).gradient,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: canClaim
                    ? Colors.orange.withOpacity(0.7 * _pulseAnimation.value)
                    : Colors.white.withOpacity(0.12),
                width: 1.5,
              ),
              boxShadow: canClaim
                  ? [
                      BoxShadow(
                        color: const Color(0xFFFF6B35)
                            .withOpacity(0.35 * _pulseAnimation.value),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Text(
                  streak > 0 ? '🔥' : '📅',
                  style: const TextStyle(fontSize: 22),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      streak > 0 ? '$streak Day Streak!' : 'Start Your Streak',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      canClaim ? 'Tap to claim daily reward! 🎁' : 'Reward claimed ✓',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.72),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                if (canClaim) ...[
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.22),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'CLAIM',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Floating tiles row ────────────────────────────────────────────────────

  Widget _buildFloatingTilesRow() {
    const tileEmojis = ['🍓', '🌺', '🦋', '⭐', '🍇'];
    const tileColors = [
      Color(0xFFE91E63),
      Color(0xFFFF5722),
      Color(0xFF9C27B0),
      Color(0xFFFFD700),
      Color(0xFF673AB7),
    ];

    return AnimatedBuilder(
      animation: _floatAnimation,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(tileEmojis.length, (i) {
            final offset = math.sin(
                  (i * 0.72) + _floatController.value * math.pi * 2,
                ) *
                9;
            return Transform.translate(
              offset: Offset(0, offset),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 7),
                width: 56,
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      tileColors[i].withOpacity(0.75),
                      tileColors[i].withOpacity(0.35),
                    ],
                  ),
                  border: Border.all(
                    color: tileColors[i].withOpacity(0.5),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: tileColors[i].withOpacity(0.4),
                      blurRadius: 16,
                      spreadRadius: 0,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    tileEmojis[i],
                    style: const TextStyle(fontSize: 30),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  // ── Game title ────────────────────────────────────────────────────────────

  Widget _buildGameTitle() {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [
          Color(0xFF00D4FF),
          Color(0xFF7B2FFF),
          Color(0xFFFF2D78),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bounds),
      child: const Text(
        'TILE JOURNEY',
        style: TextStyle(
          fontSize: 48,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          letterSpacing: 4,
          shadows: [
            Shadow(
              color: Color(0x8800D4FF),
              blurRadius: 24,
              offset: Offset(0, 0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
      decoration: AppTheme.glassDecoration(radius: 20),
      child: const Text(
        '✨  Match • Explore • Win  ✨',
        style: TextStyle(
          fontSize: 13,
          color: Color(0xCCE8EEFF),
          fontWeight: FontWeight.w600,
          letterSpacing: 1.8,
        ),
      ),
    );
  }

  // ── Play button ───────────────────────────────────────────────────────────

  Widget _buildPlayButton(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) {
        return AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: child,
            );
          },
          child: GestureDetector(
            onTap: () {
              HapticFeedback.heavyImpact();
              SoundService().playButtonClick();
              game.startLevel(game.highestLevel);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GameScreen()),
              );
            },
            child: Consumer<GameProvider>(
              builder: (_, g, __) => Container(
                width: 220,
                height: 72,
                decoration: BoxDecoration(
                  gradient: AppTheme.playButtonGradient,
                  borderRadius: BorderRadius.circular(36),
                  boxShadow: AppTheme.neonBlueShadow,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.play_arrow_rounded,
                        color: Colors.white, size: 36),
                    const SizedBox(width: 6),
                    Text(
                      'LEVEL ${g.highestLevel}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 2,
                        shadows: [Shadow(color: Colors.black38, blurRadius: 8)],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Bottom nav row ────────────────────────────────────────────────────────

  Widget _buildBottomNavRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavCard(
            emoji: '🗺️',
            label: 'LEVELS',
            color: const Color(0xFFFF9800),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LevelSelectScreen()),
            ),
          ),
          _buildNavCard(
            emoji: '🎁',
            label: 'FREE 💰',
            color: AppTheme.neonPurple,
            onTap: () => _showRewardedAd(context),
          ),
          _buildNavCard(
            emoji: '📊',
            label: 'STATS',
            color: AppTheme.neonGreen,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StatsScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavCard({
    required String emoji,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        width: 94,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.22),
              color.withOpacity(0.08),
            ],
          ),
          border: Border.all(color: color.withOpacity(0.35), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: color,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  void _showRewardedAd(BuildContext context) {
    final adService = AdService();
    final game = Provider.of<GameProvider>(context, listen: false);
    if (adService.isRewardedLoaded) {
      adService.showRewardedAd(
        onReward: (amount) {
          game.addCoins(100);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('🎉 You earned 100 coins!'),
              backgroundColor: AppTheme.neonGreen.withOpacity(0.85),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Ad not ready. Try again later.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<bool?> _showExitDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1A1F3A), Color(0xFF0D1230)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(0.15),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 30,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🚪', style: TextStyle(fontSize: 40)),
              const SizedBox(height: 12),
              const Text(
                'Exit Game?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to exit?',
                style: TextStyle(color: Colors.white.withOpacity(0.65), fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context, false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: AppTheme.glassDecoration(radius: 12),
                        child: const Center(
                          child: Text(
                            'Stay',
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context, true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF2D78), Color(0xFFFF1744)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF2D78).withOpacity(0.4),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            'Exit',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
