import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'home_screen.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _ringController;
  late AnimationController _titleController;
  late AnimationController _tilesController;
  late AnimationController _shimmerController;

  late Animation<double> _titleFade;
  late Animation<double> _titleScale;
  late Animation<double> _shimmerProgress;

  @override
  void initState() {
    super.initState();

    // Pulsing rings
    _ringController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    // Title fade + scale
    _titleController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _titleFade = CurvedAnimation(parent: _titleController, curve: Curves.easeOut);
    _titleScale = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.elasticOut),
    );

    // Tiles staggered bounce
    _tilesController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Shimmer bar (progress)
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 1600),
      vsync: this,
    );
    _shimmerProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );

    // Sequence: rings start → tiles bounce in → title → shimmer → navigate
    _tilesController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _titleController.forward();
    });
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) _shimmerController.forward();
    });

    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const HomeScreen(),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _ringController.dispose();
    _titleController.dispose();
    _tilesController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.bgDeep,
              AppTheme.bgPurple,
              AppTheme.bgMid,
            ],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // ── Animated glow rings ──────────────────────────────────────────
            ..._buildRings(size),

            // ── Content ──────────────────────────────────────────────────────
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated tiles row
                _buildAnimatedTilesRow(),

                const SizedBox(height: 32),

                // Title with gradient + glow
                FadeTransition(
                  opacity: _titleFade,
                  child: ScaleTransition(
                    scale: _titleScale,
                    child: _buildTitle(),
                  ),
                ),

                const SizedBox(height: 10),

                FadeTransition(
                  opacity: _titleFade,
                  child: Text(
                    'Match • Explore • Win',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.neonBlue.withOpacity(0.85),
                      letterSpacing: 3,
                    ),
                  ),
                ),

                const SizedBox(height: 52),

                // Shimmer loading bar
                _buildShimmerBar(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildRings(Size size) {
    return List.generate(4, (i) {
      final delay = i * 0.25;
      return AnimatedBuilder(
        animation: _ringController,
        builder: (_, __) {
          final t = ((_ringController.value - delay) % 1.0 + 1.0) % 1.0;
          final scale = 0.4 + t * 1.2;
          final opacity = (1.0 - t).clamp(0.0, 1.0) * 0.18;
          return Center(
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: size.width * 0.65,
                height: size.width * 0.65,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.neonBlue.withOpacity(opacity),
                    width: 2,
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildAnimatedTilesRow() {
    const tileEmojis = ['🍒', '🌊', '⭐', '🦋', '🌺'];
    const colors = [
      Color(0xFFE91E63),
      Color(0xFF2196F3),
      Color(0xFFFFD700),
      Color(0xFF9C27B0),
      Color(0xFFFF5722),
    ];

    return AnimatedBuilder(
      animation: _tilesController,
      builder: (_, __) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(tileEmojis.length, (i) {
            final delay = i * 0.15;
            final rawT = (_tilesController.value - delay).clamp(0.0, 1.0);
            final t = Curves.elasticOut.transform(rawT);
            return Transform.scale(
              scale: t,
              child: Transform.translate(
                offset: Offset(0, (1.0 - t) * 30),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  width: 56,
                  height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colors[i].withOpacity(0.9),
                        colors[i].withOpacity(0.5),
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors[i].withOpacity(0.45),
                        blurRadius: 14,
                        spreadRadius: 1,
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
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildTitle() {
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
          fontSize: 52,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          letterSpacing: 7,
          shadows: [
            Shadow(
              color: Color(0x8800D4FF),
              blurRadius: 20,
              offset: Offset(0, 0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerBar() {
    return AnimatedBuilder(
      animation: _shimmerProgress,
      builder: (_, __) {
        return Container(
          width: 200,
          height: 5,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          clipBehavior: Clip.hardEdge,
          child: Stack(
            children: [
              // Filled portion
              FractionallySizedBox(
                widthFactor: _shimmerProgress.value,
                alignment: Alignment.centerLeft,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF00D4FF),
                        Color(0xFF7B2FFF),
                        Color(0xFFFF2D78),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.neonBlue.withOpacity(0.6),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
