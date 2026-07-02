import 'package:flutter/material.dart';
import '../models/tile.dart';
import 'dart:ui';

class TileWidget extends StatelessWidget {
  final Tile tile;
  final double size;
  final VoidCallback onTap;

  const TileWidget({
    super.key,
    required this.tile,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (tile.isMatched) {
      return SizedBox(width: size, height: size);
    }

    return GestureDetector(
      onTap: tile.isBlocked ? null : onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.18),
          // Glassmorphism effect
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: tile.isBlocked
                ? [
                    Colors.grey.shade400.withOpacity(0.7),
                    Colors.grey.shade500.withOpacity(0.5),
                  ]
                : tile.isSelected
                    ? [
                        Colors.amber.shade200.withOpacity(0.95),
                        Colors.amber.shade100.withOpacity(0.85),
                      ]
                    : [
                        Colors.white.withOpacity(0.95),
                        Colors.white.withOpacity(0.75),
                      ],
          ),
          border: Border.all(
            color: tile.isSelected
                ? Colors.amber.shade500
                : tile.isBlocked
                    ? Colors.grey.shade500
                    : Colors.white.withOpacity(0.8),
            width: tile.isSelected ? 3 : 2,
          ),
          boxShadow: [
            // Main shadow for 3D depth
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              offset: const Offset(3, 5),
              blurRadius: 8,
            ),
            // Bottom edge shadow
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              offset: const Offset(1, 3),
              blurRadius: 3,
            ),
            // Glow when selected
            if (tile.isSelected)
              BoxShadow(
                color: Colors.amber.withOpacity(0.5),
                blurRadius: 12,
                spreadRadius: 2,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
            child: Center(
              child: Text(
                tile.emoji,
                style: TextStyle(
                  fontSize: size * 0.6,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
