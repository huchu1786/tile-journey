import 'dart:math';
import '../models/tile.dart';
import '../models/level.dart';

class LevelGenerator {
  static final Random _random = Random();

  static Level generateLevel(int levelNumber) {
    final difficulty = _getDifficulty(levelNumber);
    final tiles = _generateStackedPuzzle(difficulty, levelNumber);
    
    return Level(
      number: levelNumber,
      name: _getLevelName(levelNumber),
      tiles: tiles,
      maxSlots: 7,
      requiredMatches: [],
      background: _getBackground(levelNumber),
      targetScore: levelNumber * 100 + (difficulty.tileTypes * 50),
    );
  }

  static LevelDifficulty _getDifficulty(int level) {
    // 10 difficulty tiers for 1000 levels
    if (level <= 5) {
      // Tutorial: Very easy introduction
      return LevelDifficulty(tileTypes: 3, triplets: 6, layers: 3, gridSize: 5);
    } else if (level <= 15) {
      // Beginner: Gentle learning curve
      return LevelDifficulty(tileTypes: 4, triplets: 10, layers: 3, gridSize: 6);
    } else if (level <= 30) {
      // Easy: Building confidence
      return LevelDifficulty(tileTypes: 5, triplets: 14, layers: 4, gridSize: 6);
    } else if (level <= 50) {
      // Normal: Standard challenge
      return LevelDifficulty(tileTypes: 6, triplets: 18, layers: 5, gridSize: 7);
    } else if (level <= 80) {
      // Hard: Significant challenge
      return LevelDifficulty(tileTypes: 7, triplets: 24, layers: 6, gridSize: 7);
    } else if (level <= 150) {
      // Expert: Advanced players
      return LevelDifficulty(tileTypes: 8, triplets: 28, layers: 7, gridSize: 8);
    } else if (level <= 300) {
      // Master: Highly skilled
      return LevelDifficulty(tileTypes: 9, triplets: 32, layers: 7, gridSize: 8);
    } else if (level <= 500) {
      // Legend: Elite players
      return LevelDifficulty(tileTypes: 10, triplets: 36, layers: 8, gridSize: 8);
    } else if (level <= 800) {
      // Grandmaster: Near peak difficulty
      return LevelDifficulty(tileTypes: 11, triplets: 38, layers: 8, gridSize: 8);
    } else {
      // Ultimate (801-1000+): Maximum challenge
      return LevelDifficulty(tileTypes: 12, triplets: 40, layers: 8, gridSize: 8);
    }
  }

  static String _getLevelName(int level) {
    if (level <= 5) return 'Tutorial $level';
    if (level <= 15) return 'Beginner ${level - 5}';
    if (level <= 30) return 'Easy ${level - 15}';
    if (level <= 50) return 'Normal ${level - 30}';
    if (level <= 80) return 'Hard ${level - 50}';
    if (level <= 150) return 'Expert ${level - 80}';
    if (level <= 300) return 'Master ${level - 150}';
    if (level <= 500) return 'Legend ${level - 300}';
    if (level <= 800) return 'Grandmaster ${level - 500}';
    return 'Ultimate ${level - 800}';
  }


  /// Generate a stacked puzzle with different shapes based on level
  static List<Tile> _generateStackedPuzzle(LevelDifficulty diff, int level) {
    final tiles = <Tile>[];
    
    // Get diverse tile types from different categories for visual variety
    final availableTypes = _selectDiverseTileTypes(diff.tileTypes);
    
    // Create triplets - ensure each tile type is used before repeating
    final tripletTiles = <Tile>[];
    
    // Create a list where each type appears exactly once per "round"
    final typeAssignments = <TileType>[];
    for (int i = 0; i < diff.triplets; i++) {
      if (i % availableTypes.length == 0) {
        final shuffledTypes = List<TileType>.from(availableTypes)..shuffle(_random);
        typeAssignments.addAll(shuffledTypes);
      }
    }
    
    // Create triplets with the assigned types
    for (int i = 0; i < diff.triplets; i++) {
      final type = typeAssignments[i];
      for (int j = 0; j < 3; j++) {
        tripletTiles.add(Tile(
          id: 'tile_${level}_${i}_$j',
          type: type,
          layer: 0,
          row: 0,
          col: 0,
        ));
      }
    }
    tripletTiles.shuffle(_random);
    
    // Select shape pattern based on level
    final shapeIndex = (level - 1) % 10;
    final basePositions = _getShapePositions(shapeIndex, diff.gridSize);
    
    int tileIndex = 0;
    
    // Place tiles on multiple layers with the shape pattern
    for (int layer = 0; layer < diff.layers && tileIndex < tripletTiles.length; layer++) {
      final isHalfOffset = layer % 2 != 0;
      final offset = isHalfOffset ? 0.5 : 0.0;
      
      // Shrink pattern slightly for higher layers (stacking effect)
      final shrinkFactor = 1.0 - (layer * 0.1);
      final centerX = diff.gridSize / 2.0;
      final centerY = diff.gridSize / 2.0;
      
      final layerPositions = <Point<double>>[];
      for (final pos in basePositions) {
        // Apply shrink towards center for higher layers
        final newX = centerX + (pos.x - centerX) * shrinkFactor + offset;
        final newY = centerY + (pos.y - centerY) * shrinkFactor + offset;
        
        // Only add if within bounds and randomly (for variety)
        if (newX >= 0 && newX < diff.gridSize && newY >= 0 && newY < diff.gridSize) {
          if (layer == 0 || _random.nextDouble() > 0.25) {
            layerPositions.add(Point(newX, newY));
          }
        }
      }
      layerPositions.shuffle(_random);
      
      final tilesInThisLayer = min(
        (tripletTiles.length / diff.layers).ceil() + (layer == 0 ? 3 : -layer),
        layerPositions.length
      );
      
      for (int i = 0; i < tilesInThisLayer && tileIndex < tripletTiles.length; i++) {
        final pos = layerPositions[i];
        tiles.add(tripletTiles[tileIndex].copyWith(
          layer: layer,
          row: pos.x,
          col: pos.y,
        ));
        tileIndex++;
      }
    }
    
    // Distribute any leftovers
    while (tileIndex < tripletTiles.length) {
      final layer = _random.nextInt(2) + max<int>(0, diff.layers - 2);
      final pos = basePositions[_random.nextInt(basePositions.length)];
      final offset = layer % 2 == 0 ? 0.0 : 0.5;
      tiles.add(tripletTiles[tileIndex].copyWith(
        layer: layer,
        row: pos.x + offset,
        col: pos.y + offset,
      ));
      tileIndex++;
    }
    
    // Initial blocked status calculation
    _updateBlockedStatus(tiles);
    
    return tiles;
  }

  /// Get positions for different shape patterns
  static List<Point<double>> _getShapePositions(int shapeIndex, int gridSize) {
    final positions = <Point<double>>[];
    final center = gridSize / 2.0;
    
    switch (shapeIndex) {
      case 0: // Pyramid
        for (int row = 0; row < gridSize; row++) {
          final width = gridSize - row;
          final startCol = row ~/ 2;
          for (int col = startCol; col < startCol + width && col < gridSize; col++) {
            positions.add(Point(row.toDouble(), col.toDouble()));
          }
        }
        break;
        
      case 1: // Diamond
        for (int row = 0; row < gridSize; row++) {
          final distFromCenter = (row - center).abs();
          final width = ((gridSize / 2) - distFromCenter).floor() * 2 + 1;
          final startCol = ((gridSize - width) / 2).floor();
          for (int col = startCol; col < startCol + width && col < gridSize; col++) {
            positions.add(Point(row.toDouble(), col.toDouble()));
          }
        }
        break;
        
      case 2: // Heart shape
        for (int row = 0; row < gridSize; row++) {
          for (int col = 0; col < gridSize; col++) {
            final x = (col - center) / (gridSize / 4);
            final y = (center - row) / (gridSize / 4);
            // Heart equation approximation
            final heart = pow(x * x + y * y - 1, 3) - x * x * y * y * y;
            if (heart <= 0) {
              positions.add(Point(row.toDouble(), col.toDouble()));
            }
          }
        }
        break;
        
      case 3: // Circle
        final radius = (gridSize / 2) - 0.5;
        for (int row = 0; row < gridSize; row++) {
          for (int col = 0; col < gridSize; col++) {
            final dist = sqrt(pow(row - center, 2) + pow(col - center, 2));
            if (dist <= radius) {
              positions.add(Point(row.toDouble(), col.toDouble()));
            }
          }
        }
        break;
        
      case 4: // Cross / Plus
        for (int row = 0; row < gridSize; row++) {
          for (int col = 0; col < gridSize; col++) {
            final inVertical = col >= (gridSize ~/ 3) && col < (gridSize * 2 ~/ 3);
            final inHorizontal = row >= (gridSize ~/ 3) && row < (gridSize * 2 ~/ 3);
            if (inVertical || inHorizontal) {
              positions.add(Point(row.toDouble(), col.toDouble()));
            }
          }
        }
        break;
        
      case 5: // Stairs (ascending)
        for (int row = 0; row < gridSize; row++) {
          final cols = row + 1;
          for (int col = 0; col < cols && col < gridSize; col++) {
            positions.add(Point(row.toDouble(), col.toDouble()));
          }
        }
        break;
        
      case 6: // Hexagon
        for (int row = 0; row < gridSize; row++) {
          final distFromCenter = (row - center).abs();
          final maxDist = gridSize / 2;
          final widthReduction = (distFromCenter * 0.5).floor();
          final startCol = widthReduction;
          final endCol = gridSize - widthReduction;
          for (int col = startCol; col < endCol; col++) {
            positions.add(Point(row.toDouble(), col.toDouble()));
          }
        }
        break;
        
      case 7: // Triangle pointing down
        for (int row = 0; row < gridSize; row++) {
          final width = row + 1;
          final startCol = ((gridSize - width) / 2).floor();
          for (int col = startCol; col < startCol + width && col < gridSize; col++) {
            positions.add(Point(row.toDouble(), col.toDouble()));
          }
        }
        break;
        
      case 8: // Hourglass
        for (int row = 0; row < gridSize; row++) {
          final distFromCenter = (row - center).abs();
          final width = (distFromCenter * 2 / gridSize * gridSize).floor().clamp(2, gridSize);
          final startCol = ((gridSize - width) / 2).floor();
          for (int col = startCol; col < startCol + width && col < gridSize; col++) {
            positions.add(Point(row.toDouble(), col.toDouble()));
          }
        }
        break;
        
      default: // Random scattered (case 9 and fallback)
        for (int row = 0; row < gridSize; row++) {
          for (int col = 0; col < gridSize; col++) {
            if (_random.nextDouble() > 0.2) {
              positions.add(Point(row.toDouble(), col.toDouble()));
            }
          }
        }
    }
    
    // Ensure we have at least some positions
    if (positions.isEmpty) {
      for (int row = 0; row < gridSize; row++) {
        for (int col = 0; col < gridSize; col++) {
          positions.add(Point(row.toDouble(), col.toDouble()));
        }
      }
    }
    
    return positions;
  }

  /// Authoritative blocked status calculation for the generator
  static void _updateBlockedStatus(List<Tile> tiles) {
    for (var tile in tiles) {
      if (tile.isMatched || tile.inSlotBar) {
        tile.isBlocked = true;
        continue;
      }
      
      // A tile is blocked if ANY higher-layer tile overlaps its bounding box
      // In this system, each tile is 1x1. Overlap occurs if |rowDiff| < 1 AND |colDiff| < 1
      tile.isBlocked = tiles.any((other) =>
        !other.isMatched &&
        !other.inSlotBar &&
        other.layer > tile.layer &&
        (tile.row - other.row).abs() < 0.99 &&
        (tile.col - other.col).abs() < 0.99
      );
    }
  }

  /// Select tile types ensuring diversity across categories
  static List<TileType> _selectDiverseTileTypes(int count) {
    // Define tile categories
    final categories = {
      'fruits': [
        TileType.cherry, TileType.strawberry, TileType.watermelon, TileType.grape, TileType.lemon,
        TileType.orange, TileType.blueberry, TileType.apple, TileType.peach, TileType.pineapple,
        TileType.banana, TileType.kiwi, TileType.pear, TileType.mango, TileType.coconut,
        TileType.avocado, TileType.melon, TileType.pomegranate, TileType.apricot, TileType.raspberry,
      ],
      'vegetables': [
        TileType.carrot, TileType.tomato, TileType.corn, TileType.pepper, TileType.eggplant,
        TileType.broccoli, TileType.mushroom, TileType.potato, TileType.pumpkin, TileType.cucumber,
        TileType.onion, TileType.garlic, TileType.lettuce, TileType.radish, TileType.cabbage,
      ],
      'animals': [
        TileType.dog, TileType.cat, TileType.rabbit, TileType.bear, TileType.fox,
        TileType.lion, TileType.panda, TileType.koala, TileType.penguin, TileType.dolphin,
        TileType.butterfly, TileType.bee, TileType.tiger, TileType.elephant, TileType.giraffe,
        TileType.monkey, TileType.pig, TileType.cow, TileType.horse, TileType.sheep,
      ],
      'marine': [
        TileType.whale, TileType.shark, TileType.octopus, TileType.crab, TileType.lobster,
        TileType.shrimp, TileType.squid, TileType.jellyfish, TileType.seahorse, TileType.turtle,
        TileType.tropical_fish, TileType.blowfish, TileType.shell, TileType.coral, TileType.anchor,
      ],
      'insects': [
        TileType.ant, TileType.spider, TileType.ladybug, TileType.cricket, TileType.beetle,
        TileType.scorpion, TileType.mosquito, TileType.fly, TileType.dragon_fly, TileType.worm,
      ],
      'flowers': [
        TileType.rose, TileType.tulip, TileType.sunflower, TileType.cherry_blossom, TileType.hibiscus,
        TileType.daisy, TileType.blossom, TileType.orchid, TileType.cactus_flower, TileType.bouquet,
        TileType.wilt_flower, TileType.lotus,
      ],
      'nature': [
        TileType.tree, TileType.leaf, TileType.acorn, TileType.snowflake, TileType.raindrop,
        TileType.mountain, TileType.cactus, TileType.volcano, TileType.rock, TileType.wood,
        TileType.bamboo, TileType.palm_tree, TileType.clover, TileType.seedling, TileType.evergreen,
      ],
      'food': [
        TileType.pizza, TileType.hamburger, TileType.fries, TileType.taco, TileType.burrito,
        TileType.sushi, TileType.ramen, TileType.spaghetti, TileType.bread, TileType.egg,
        TileType.cheese, TileType.bacon, TileType.steak, TileType.popcorn, TileType.donut,
        TileType.cookie, TileType.cake, TileType.ice_cream, TileType.chocolate, TileType.pancake,
      ],
      'drinks': [
        TileType.coffee, TileType.tea, TileType.bubble_tea, TileType.juice, TileType.soda,
        TileType.beer, TileType.cocktail, TileType.wine, TileType.milk, TileType.water_bottle,
      ],
      'objects': [
        TileType.gem, TileType.heart, TileType.balloon, TileType.gift, TileType.crown,
        TileType.trophy, TileType.rocket, TileType.rainbow, TileType.key, TileType.lock,
        TileType.shield, TileType.sword, TileType.magnifying_glass, TileType.compass, TileType.battery,
        TileType.light_bulb, TileType.clock, TileType.camera, TileType.laptop, TileType.phone,
      ],
      'activities': [
        TileType.soccer, TileType.basketball, TileType.tennis, TileType.baseball, TileType.volleyball,
        TileType.golf, TileType.swimming, TileType.boxing, TileType.guitar, TileType.piano,
        TileType.violin, TileType.drums, TileType.microphone, TileType.easel, TileType.palette,
      ],
      'space': [
        TileType.sun, TileType.moon, TileType.star, TileType.planet_saturn, TileType.planet_mars,
        TileType.comet, TileType.alien, TileType.flying_saucer, TileType.telescope, TileType.satellite,
      ],
      'travel': [
        TileType.airplane, TileType.car, TileType.bus, TileType.train, TileType.ship,
        TileType.bicycle, TileType.motorcycle, TileType.castle, TileType.beach_umbrella, TileType.campfire,
        TileType.map, TileType.compass_travel,
      ],
      'weather': [
        TileType.sunny, TileType.cloudy, TileType.rainy, TileType.lightning, TileType.tornado,
        TileType.fog, TileType.wind, TileType.rainbow_weather, TileType.thermometer, TileType.umbrella,
      ],
      'clothing': [
        TileType.dress, TileType.shirt, TileType.jeans, TileType.coat, TileType.hat,
        TileType.shoes, TileType.sneakers, TileType.boots, TileType.glasses, TileType.watch,
      ],
      'home': [
        TileType.bed, TileType.lamp, TileType.chair, TileType.mirror, TileType.bathtub,
        TileType.toilet, TileType.television, TileType.sofa, TileType.door, TileType.window,
        TileType.key_home, TileType.house,
      ],
      'medical': [
        TileType.hammer, TileType.wrench, TileType.screwdriver, TileType.syringe, TileType.pill,
        TileType.test_tube, TileType.microscope, TileType.stethoscope, TileType.scale, TileType.DNA,
      ],
    };

    final selectedTypes = <TileType>[];
    final categoryKeys = categories.keys.toList()..shuffle(_random);
    
    // Distribute types across categories for variety
    int typesPerCategory = (count / categories.length).ceil();
    
    for (final categoryKey in categoryKeys) {
      if (selectedTypes.length >= count) break;
      
      final categoryTiles = List<TileType>.from(categories[categoryKey]!);
      categoryTiles.shuffle(_random);
      
      // Take 1-2 types from each category for variety
      int toTake = selectedTypes.length + typesPerCategory > count
          ? count - selectedTypes.length
          : min(typesPerCategory, categoryTiles.length);
      
      selectedTypes.addAll(categoryTiles.take(toTake));
    }
    
    // If we still need more types, add random ones
    if (selectedTypes.length < count) {
      final allTypes = categories.values.expand((list) => list).toList();
      allTypes.removeWhere((type) => selectedTypes.contains(type));
      allTypes.shuffle(_random);
      selectedTypes.addAll(allTypes.take(count - selectedTypes.length));
    }
    
    return selectedTypes.take(count).toList();
  }

  static String _getBackground(int level) {
    final backgrounds = ['mountains', 'waterfall', 'paris', 'sunset', 'beach', 'tropical'];
    return backgrounds[(level - 1) % backgrounds.length];
  }
}

class LevelDifficulty {
  final int tileTypes;
  final int triplets;
  final int layers;
  final int gridSize;

  LevelDifficulty({
    required this.tileTypes,
    required this.triplets,
    required this.layers,
    required this.gridSize,
  });
}
