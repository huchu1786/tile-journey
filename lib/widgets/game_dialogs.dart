import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../providers/game_provider.dart';
import '../services/ad_service.dart';
import '../services/sound_service.dart';
import 'dart:math' as math;

class GameDialogs {
  static void showLevelComplete(BuildContext context) {
    final game = Provider.of<GameProvider>(context, listen: false);
    final level = game.currentLevel!.number;
    final score = game.score;
    final coinsEarned = 50 + (level * 5);
    final stars = game.levelStars; // real 1-3 star rating
    final maxCombo = game.maxCombo;

    // Note: coins already added inside _checkLevelComplete, so we only show the
    // dialog bonus here without double-awarding.

    // Play celebration sound
    SoundService().playLevelComplete();
    HapticFeedback.heavyImpact();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _LevelCompleteDialog(
        level: level,
        score: score,
        coinsEarned: coinsEarned,
        stars: stars,
        maxCombo: maxCombo,
      ),
    );
  }

  static void showGameOver(BuildContext context) {
    // Play game over sound
    SoundService().playGameOver();
    HapticFeedback.vibrate();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _GameOverDialog(),
    );
  }
}

class _LevelCompleteDialog extends StatefulWidget {
  final int level;
  final int score;
  final int coinsEarned;
  final int stars;
  final int maxCombo;

  const _LevelCompleteDialog({
    required this.level,
    required this.score,
    required this.coinsEarned,
    required this.stars,
    required this.maxCombo,
  });

  @override
  State<_LevelCompleteDialog> createState() => _LevelCompleteDialogState();
}

class _LevelCompleteDialogState extends State<_LevelCompleteDialog>
    with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late ConfettiController _confettiController2;
  late AnimationController _scaleController;
  late AnimationController _bounceController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    
    // Multiple confetti sources
    _confettiController = ConfettiController(duration: const Duration(seconds: 4));
    _confettiController2 = ConfettiController(duration: const Duration(seconds: 4));
    _confettiController.play();
    _confettiController2.play();
    
    // Scale animation for dialog entry
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    );
    _scaleController.forward();
    
    // Bounce animation for stars
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);
    _bounceAnimation = Tween<double>(begin: 0, end: 8).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _confettiController2.dispose();
    _scaleController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Left confetti
        Align(
          alignment: Alignment.topLeft,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirection: -math.pi / 4,
            emissionFrequency: 0.05,
            numberOfParticles: 10,
            maxBlastForce: 30,
            minBlastForce: 10,
            gravity: 0.2,
            colors: const [
              Colors.green, Colors.blue, Colors.pink, 
              Colors.orange, Colors.purple, Colors.amber,
              Colors.cyan, Colors.red, Colors.yellow,
            ],
          ),
        ),
        
        // Right confetti
        Align(
          alignment: Alignment.topRight,
          child: ConfettiWidget(
            confettiController: _confettiController2,
            blastDirection: -3 * math.pi / 4,
            emissionFrequency: 0.05,
            numberOfParticles: 10,
            maxBlastForce: 30,
            minBlastForce: 10,
            gravity: 0.2,
            colors: const [
              Colors.green, Colors.blue, Colors.pink, 
              Colors.orange, Colors.purple, Colors.amber,
              Colors.cyan, Colors.red, Colors.yellow,
            ],
          ),
        ),
        
        // Dialog with scale animation
        ScaleTransition(
          scale: _scaleAnimation,
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF4A7AB0),
                    Color(0xFF2E5A8F),
                    Color(0xFF1a1a2e),
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Colors.amber.withOpacity(0.6),
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.amber.withOpacity(0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Trophy icon
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.amber.shade300,
                          Colors.amber.shade600,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withOpacity(0.5),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Text('🏆', style: TextStyle(fontSize: 40)),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Star rating (1-3 stars earned)
                  AnimatedBuilder(
                    animation: _bounceAnimation,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, -_bounceAnimation.value),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildAnimatedStar(0, active: widget.stars >= 1),
                            const SizedBox(width: 12),
                            _buildAnimatedStar(1, big: true, active: widget.stars >= 2),
                            const SizedBox(width: 12),
                            _buildAnimatedStar(2, active: widget.stars >= 3),
                          ],
                        ),
                      );
                    },
                  ),
                  // Star label
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      widget.stars == 3
                          ? '⚡ Perfect! 3 Stars!'
                          : widget.stars == 2
                              ? '👍 Good! 2 Stars'
                              : '✅ Level Complete!',
                      style: TextStyle(
                        fontSize: 13,
                        color: widget.stars == 3
                            ? Colors.amber
                            : Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Victory text with glow
                  ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [Colors.amber.shade200, Colors.amber.shade400],
                    ).createShader(bounds),
                    child: const Text(
                      '✨ VICTORY! ✨',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    'Level ${widget.level} Complete!',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Stats with icons
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.1),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildStatRow('Score', '${widget.score}', Icons.star, Colors.amber),
                        const SizedBox(height: 10),
                        _buildStatRow('Coins', '+${widget.coinsEarned}', Icons.monetization_on, const Color(0xFFFFD700)),
                        if (widget.maxCombo >= 2) ...[  
                          const SizedBox(height: 10),
                          _buildStatRow('Best Combo', '×${widget.maxCombo}', Icons.local_fire_department, Colors.orange),
                        ],
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Next level button with gradient
                  _build3DButton(
                    label: '▶  NEXT LEVEL',
                    gradient: const [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                    onTap: () {
                      SoundService().playButtonClick();
                      Navigator.pop(context);
                      // Just update the provider state - GameScreen listens to it and will rebuild!
                      Provider.of<GameProvider>(context, listen: false)
                          .startLevel(widget.level + 1);
                    },
                  ),
                  
                  const SizedBox(height: 12),
                  
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Back to Home',
                      style: TextStyle(color: Colors.white.withOpacity(0.7)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedStar(int index, {bool big = false, bool active = true}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 300 + (index * 200)),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Icon(
            active ? Icons.star : Icons.star_border,
            color: active ? Colors.amber : Colors.white24,
            size: big ? 52 : 40,
            shadows: active
                ? [
                    Shadow(
                      color: Colors.amber.withOpacity(0.8),
                      blurRadius: 15,
                    ),
                  ]
                : null,
          ),
        );
      },
    );
  }

  Widget _buildStatRow(String label, String value, IconData icon, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 15)),
          ],
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ],
    );
  }

  Widget _build3DButton({
    required String label,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradient,
          ),
          boxShadow: [
            BoxShadow(
              color: HSLColor.fromColor(gradient[1]).withLightness(0.25).toColor(),
              offset: const Offset(0, 5),
              blurRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              offset: const Offset(0, 8),
              blurRadius: 12,
            ),
          ],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}

class _GameOverDialog extends StatefulWidget {
  const _GameOverDialog();

  @override
  State<_GameOverDialog> createState() => _GameOverDialogState();
}

class _GameOverDialogState extends State<_GameOverDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeController.forward();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = Provider.of<GameProvider>(context, listen: false);
    final adService = AdService();
    
    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final shake = math.sin(_shakeController.value * math.pi * 4) * 5 *
            (1 - _shakeController.value);
        return Transform.translate(
          offset: Offset(shake, 0),
          child: child,
        );
      },
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF8B3A3A),
                Color(0xFF5D2A2A),
                Color(0xFF1a1a2e),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.red.withOpacity(0.4), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.2),
                blurRadius: 25,
                spreadRadius: 5,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Sad emoji with pulsing effect
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.8, end: 1.0),
                duration: const Duration(milliseconds: 800),
                curve: Curves.elasticOut,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: const Text('😢', style: TextStyle(fontSize: 56)),
                  );
                },
              ),
              
              const SizedBox(height: 16),
              
              const Text(
                'GAME OVER',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                'The slot bar is full!',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Watch ad to revive
              _build3DButton(
                label: '▶ Watch Ad to Revive',
                gradient: const [Color(0xFF9C27B0), Color(0xFF7B1FA2)],
                onTap: () {
                  if (adService.isRewardedLoaded) {
                    adService.showRewardedAd(
                      onReward: (amount) {
                        SoundService().playPowerUp();
                        game.reviveGame(forFree: true);
                        Navigator.pop(context);
                      },
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ad not ready')),
                    );
                  }
                },
              ),
              
              const SizedBox(height: 12),
              
              // Use coins to revive
              if (game.coins >= 200)
                _build3DButton(
                  label: 'Revive (200 🪙)',
                  gradient: const [Color(0xFFFF9800), Color(0xFFF57C00)],
                  onTap: () {
                    SoundService().playCoins();
                    game.reviveGame();
                    Navigator.pop(context);
                  },
                ),
              
              if (game.coins >= 200) const SizedBox(height: 12),
              
              _build3DButton(
                label: '🔄 Try Again',
                gradient: const [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                onTap: () {
                  SoundService().playButtonClick();
                  Navigator.pop(context);
                  game.startLevel(game.currentLevel!.number);
                },
              ),
              
              const SizedBox(height: 12),
              
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: Text(
                  'Back to Home',
                  style: TextStyle(color: Colors.white.withOpacity(0.7)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _build3DButton({
    required String label,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradient,
          ),
          boxShadow: [
            BoxShadow(
              color: HSLColor.fromColor(gradient[1]).withLightness(0.25).toColor(),
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              offset: const Offset(0, 6),
              blurRadius: 8,
            ),
          ],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
