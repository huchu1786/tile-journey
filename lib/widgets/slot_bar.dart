import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

class SlotBar extends StatelessWidget {
  const SlotBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) {
        final maxSlots = game.maxSlots;
        final selectedTiles = game.selectedTiles;
        
        // Calculate how full the bar is for danger indicator
        final fillPercentage = selectedTiles.length / maxSlots;
        final isDanger = fillPercentage >= 0.7;
        final isCritical = fillPercentage >= 0.85;

        return Container(
          height: 85,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            // Premium gradient background
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isCritical
                  ? [
                      const Color(0xFF2D1B1B),
                      const Color(0xFF1A0F0F),
                    ]
                  : isDanger
                      ? [
                          const Color(0xFF2D2418),
                          const Color(0xFF1A1510),
                        ]
                      : [
                          const Color(0xFF1E2530),
                          const Color(0xFF141A22),
                        ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isCritical
                  ? Colors.red.withOpacity(0.4)
                  : isDanger
                      ? Colors.orange.withOpacity(0.3)
                      : Colors.white.withOpacity(0.15),
              width: 1.5,
            ),
            boxShadow: [
              // Main shadow
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              // Colored glow based on state
              if (isCritical)
                BoxShadow(
                  color: Colors.red.withOpacity(0.3),
                  blurRadius: 25,
                  spreadRadius: -5,
                ),
              if (isDanger && !isCritical)
                BoxShadow(
                  color: Colors.orange.withOpacity(0.2),
                  blurRadius: 20,
                  spreadRadius: -5,
                ),
            ],
          ),
          child: Stack(
            children: [
              // Progress indicator at bottom
              Positioned(
                left: 10,
                right: 10,
                bottom: 8,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: fillPercentage,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isCritical
                              ? [Colors.red.shade400, Colors.red.shade600]
                              : isDanger
                                  ? [Colors.orange.shade400, Colors.orange.shade600]
                                  : [Colors.blue.shade400, Colors.cyan.shade400],
                        ),
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: [
                          BoxShadow(
                            color: (isCritical
                                    ? Colors.red
                                    : isDanger
                                        ? Colors.orange
                                        : Colors.cyan)
                                .withOpacity(0.5),
                            blurRadius: 6,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Slots row
              Positioned(
                left: 8,
                right: 8,
                top: 10,
                bottom: 18,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final availableWidth = constraints.maxWidth;
                    final slotWidth = (availableWidth / maxSlots) - 6;
                    final clampedSlotWidth = slotWidth.clamp(42.0, 52.0);
                    
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(maxSlots, (index) {
                        final hasTile = index < selectedTiles.length;
                        final tile = hasTile ? selectedTiles[index] : null;
                        
                        return _SlotWidget(
                          key: ValueKey('slot_$index'),
                          size: clampedSlotWidth,
                          hasTile: hasTile,
                          emoji: tile?.emoji,
                          slotIndex: index,
                          isCritical: isCritical && index >= maxSlots - 2,
                        );
                      }),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SlotWidget extends StatefulWidget {
  final double size;
  final bool hasTile;
  final String? emoji;
  final int slotIndex;
  final bool isCritical;

  const _SlotWidget({
    super.key,
    required this.size,
    required this.hasTile,
    this.emoji,
    required this.slotIndex,
    required this.isCritical,
  });

  @override
  State<_SlotWidget> createState() => _SlotWidgetState();
}

class _SlotWidgetState extends State<_SlotWidget> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    if (widget.isCritical && widget.hasTile) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(_SlotWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCritical && widget.hasTile && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isCritical || !widget.hasTile) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.hasTile ? _pulseAnimation.value : 1.0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              gradient: widget.hasTile
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.95),
                        Colors.grey.shade100.withOpacity(0.9),
                      ],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.08),
                        Colors.white.withOpacity(0.04),
                      ],
                    ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: widget.hasTile
                    ? Colors.white.withOpacity(0.8)
                    : Colors.white.withOpacity(0.15),
                width: widget.hasTile ? 2 : 1,
              ),
              boxShadow: widget.hasTile
                  ? [
                      // Tile shadow
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                      // Subtle glow
                      BoxShadow(
                        color: Colors.white.withOpacity(0.15),
                        blurRadius: 6,
                        spreadRadius: -2,
                      ),
                    ]
                  : null,
            ),
            child: widget.hasTile && widget.emoji != null
                ? Stack(
                    children: [
                      // Shine effect at top
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: widget.size * 0.35,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(11),
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withOpacity(0.4),
                                Colors.white.withOpacity(0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Emoji
                      Center(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.elasticOut,
                          builder: (context, value, child) {
                            return Transform.scale(
                              scale: value,
                              child: Text(
                                widget.emoji!,
                                style: TextStyle(
                                  fontSize: widget.size * 0.55,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  )
                : Center(
                    // Empty slot indicator
                    child: Container(
                      width: widget.size * 0.3,
                      height: widget.size * 0.3,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.08),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                          width: 1,
                        ),
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}
