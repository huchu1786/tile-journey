import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import 'tile_widget.dart';

class GameBoard extends StatelessWidget {
  const GameBoard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, game, _) {
        if (game.currentLevel == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final level = game.currentLevel!;
        final tiles = level.tiles.where((t) => !t.isMatched).toList();
        
        // Sort tiles by layer so higher layers render on top
        tiles.sort((a, b) => a.layer.compareTo(b.layer));

        return LayoutBuilder(
          builder: (context, constraints) {
            final boardSize = constraints.maxWidth * 0.98;
            // Increased tile size for better visibility
            final tileSize = boardSize / 6;
            final centerOffset = boardSize / 2 - (2.5 * tileSize);

            return Center(
              child: SizedBox(
                width: boardSize,
                height: boardSize,
                child: Stack(
                  children: [
                    ...tiles.map((tile) {
                      // Calculate position with stacking offset
                      final xPos = centerOffset + (tile.col * tileSize * 0.52);
                      final yPos = centerOffset + (tile.row * tileSize * 0.52);
                      
                      // Layer offset creates 3D stacked effect
                      final layerOffsetX = tile.layer * 4.0;
                      final layerOffsetY = -tile.layer * 4.0;

                      return Positioned(
                        left: xPos + layerOffsetX,
                        top: yPos + layerOffsetY,
                        child: TileWidget(
                          tile: tile,
                          size: tileSize,
                          onTap: () => game.selectTile(tile),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
