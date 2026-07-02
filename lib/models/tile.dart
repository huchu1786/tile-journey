import 'package:flutter/material.dart';

enum TileType {
  // Fruits (20)
  cherry, strawberry, watermelon, grape, lemon, orange, blueberry, apple, peach, pineapple,
  banana, kiwi, pear, mango, coconut, avocado, melon, pomegranate, apricot, raspberry,
  
  // Vegetables (15)
  carrot, tomato, corn, pepper, eggplant, broccoli, mushroom, potato, pumpkin, cucumber,
  onion, garlic, lettuce, radish, cabbage,
  
  // Animals (20)
  dog, cat, rabbit, bear, fox, lion, panda, koala, penguin, dolphin,
  butterfly, bee, tiger, elephant, giraffe, monkey, pig, cow, horse, sheep,
  
  // Marine Life (15)
  whale, shark, octopus, crab, lobster, shrimp, squid, jellyfish, seahorse, turtle,
  tropical_fish, blowfish, shell, coral, anchor,
  
  // Insects (10)
  ant, spider, ladybug, cricket, beetle, scorpion, mosquito, fly, dragon_fly, worm,
  
  // Flowers (12)
  rose, tulip, sunflower, cherry_blossom, hibiscus, daisy, blossom, orchid, cactus_flower, bouquet,
  wilt_flower, lotus,
  
  // Nature (15)
  tree, leaf, acorn, snowflake, raindrop, mountain, cactus, volcano, rock, wood,
  bamboo, palm_tree, clover, seedling, evergreen,
  
  // Food (20)
  pizza, hamburger, fries, taco, burrito, sushi, ramen, spaghetti, bread, egg,
  cheese, bacon, steak, popcorn, donut, cookie, cake, ice_cream, chocolate, pancake,
  
  // Drinks (10)
  coffee, tea, bubble_tea, juice, soda, beer, cocktail, wine, milk, water_bottle,
  
  // Objects (20)
  gem, heart, balloon, gift, crown, trophy, rocket, rainbow, key, lock,
  shield, sword, magnifying_glass, compass, battery, light_bulb, clock, camera, laptop, phone,
  
  // Activities (15)
  soccer, basketball, tennis, baseball, volleyball, golf, swimming, boxing, guitar, piano,
  violin, drums, microphone, easel, palette,
  
  // Space (10)
  sun, moon, star, planet_saturn, planet_mars, comet, alien, flying_saucer, telescope, satellite,
  
  // Travel (12)
  airplane, car, bus, train, ship, bicycle, motorcycle, castle, beach_umbrella, campfire,
  map, compass_travel,
  
  // Weather (10)
  sunny, cloudy, rainy, lightning, tornado, fog, wind, rainbow_weather, thermometer, umbrella,
  
  // Clothing (10)
  dress, shirt, jeans, coat, hat, shoes, sneakers, boots, glasses, watch,
  
  // Home (12)
  bed, lamp, chair, mirror, bathtub, toilet, television, sofa, door, window,
  key_home, house,
  
  // Medical & Tools (10)
  hammer, wrench, screwdriver, syringe, pill, test_tube, microscope, stethoscope, scale, DNA,
}

class Tile {
  final String id;
  final TileType type;
  final int layer;
  final double row;
  final double col;
  bool isSelected;
  bool isMatched;
  bool isBlocked;
  bool isFrozen;  // Advanced: needs 2 taps
  bool isChained; // Advanced: needs adjacent match first
  bool inSlotBar; // True when tile is in the slot bar (hidden from grid)

  Tile({
    required this.id,
    required this.type,
    required this.layer,
    required this.row,
    required this.col,
    this.isSelected = false,
    this.isMatched = false,
    this.isBlocked = false,
    this.isFrozen = false,
    this.isChained = false,
    this.inSlotBar = false,
  });

  Tile copyWith({
    String? id,
    TileType? type,
    int? layer,
    double? row,
    double? col,
    bool? isSelected,
    bool? isMatched,
    bool? isBlocked,
    bool? isFrozen,
    bool? isChained,
    bool? inSlotBar,
  }) {
    return Tile(
      id: id ?? this.id,
      type: type ?? this.type,
      layer: layer ?? this.layer,
      row: row ?? this.row,
      col: col ?? this.col,
      isSelected: isSelected ?? this.isSelected,
      isMatched: isMatched ?? this.isMatched,
      isBlocked: isBlocked ?? this.isBlocked,
      isFrozen: isFrozen ?? this.isFrozen,
      isChained: isChained ?? this.isChained,
    )..inSlotBar = inSlotBar ?? this.inSlotBar;
  }

  String get emoji {
    switch (type) {
      // Fruits
      case TileType.cherry: return '🍒';
      case TileType.strawberry: return '🍓';
      case TileType.watermelon: return '🍉';
      case TileType.grape: return '🍇';
      case TileType.lemon: return '🍋';
      case TileType.orange: return '🍊';
      case TileType.blueberry: return '🫐';
      case TileType.apple: return '🍎';
      case TileType.peach: return '🍑';
      case TileType.pineapple: return '🍍';
      case TileType.banana: return '🍌';
      case TileType.kiwi: return '🥝';
      case TileType.pear: return '🍐';
      case TileType.mango: return '🥭';
      case TileType.coconut: return '🥥';
      case TileType.avocado: return '🥑';
      case TileType.melon: return '🍈';
      case TileType.pomegranate: return '🍎'; // Fallback
      case TileType.apricot: return '🍑'; // Similar to peach
      case TileType.raspberry: return '🍓'; // Fallback
      
      // Vegetables
      case TileType.carrot: return '🥕';
      case TileType.tomato: return '🍅';
      case TileType.corn: return '🌽';
      case TileType.pepper: return '🌶️';
      case TileType.eggplant: return '🍆';
      case TileType.broccoli: return '🥦';
      case TileType.mushroom: return '🍄';
      case TileType.potato: return '🥔';
      case TileType.pumpkin: return '🎃';
      case TileType.cucumber: return '🥒';
      case TileType.onion: return '🧅';
      case TileType.garlic: return '🧄';
      case TileType.lettuce: return '🥬';
      case TileType.radish: return '🥕'; // Similar to carrot
      case TileType.cabbage: return '🥬'; // Similar to lettuce
      
      // Animals
      case TileType.dog: return '🐕';
      case TileType.cat: return '🐱';
      case TileType.rabbit: return '🐰';
      case TileType.bear: return '🐻';
      case TileType.fox: return '🦊';
      case TileType.lion: return '🦁';
      case TileType.panda: return '🐼';
      case TileType.koala: return '🐨';
      case TileType.penguin: return '🐧';
      case TileType.dolphin: return '🐬';
      case TileType.butterfly: return '🦋';
      case TileType.bee: return '🐝';
      case TileType.tiger: return '🐯';
      case TileType.elephant: return '🐘';
      case TileType.giraffe: return '🦒';
      case TileType.monkey: return '🐵';
      case TileType.pig: return '🐷';
      case TileType.cow: return '🐮';
      case TileType.horse: return '🐴';
      case TileType.sheep: return '🐑';
      
      // Marine Life
      case TileType.whale: return '🐋';
      case TileType.shark: return '🦈';
      case TileType.octopus: return '🐙';
      case TileType.crab: return '🦀';
      case TileType.lobster: return '🦞';
      case TileType.shrimp: return '🦐';
      case TileType.squid: return '🦑';
      case TileType.jellyfish: return '🪼';
      case TileType.seahorse: return '🦑'; // Fallback
      case TileType.turtle: return '🐢';
      case TileType.tropical_fish: return '🐠';
      case TileType.blowfish: return '🐡';
      case TileType.shell: return '🐚';
      case TileType.coral: return '🪸';
      case TileType.anchor: return '⚓';
      
      // Insects
      case TileType.ant: return '🐜';
      case TileType.spider: return '🕷️';
      case TileType.ladybug: return '🐞';
      case TileType.cricket: return '🦗';
      case TileType.beetle: return '🪲';
      case TileType.scorpion: return '🦂';
      case TileType.mosquito: return '🦟';
      case TileType.fly: return '🪰';
      case TileType.dragon_fly: return '🦋'; // Fallback
      case TileType.worm: return '🪱';
      
      // Flowers
      case TileType.rose: return '🌹';
      case TileType.tulip: return '🌷';
      case TileType.sunflower: return '🌻';
      case TileType.cherry_blossom: return '🌸';
      case TileType.hibiscus: return '🌺';
      case TileType.daisy: return '🌼';
      case TileType.blossom: return '🌼'; // Fallback
      case TileType.orchid: return '🌸'; // Fallback
      case TileType.cactus_flower: return '🌵';
      case TileType.bouquet: return '💐';
      case TileType.wilt_flower: return '🥀';
      case TileType.lotus: return '🪷';
      
      // Nature
      case TileType.tree: return '🌲';
      case TileType.leaf: return '🍃';
      case TileType.acorn: return '🌰';
      case TileType.snowflake: return '❄️';
      case TileType.raindrop: return '💧';
      case TileType.mountain: return '⛰️';
      case TileType.cactus: return '🌵';
      case TileType.volcano: return '🌋';
      case TileType.rock: return '🪨';
      case TileType.wood: return '🪵';
      case TileType.bamboo: return '🎍';
      case TileType.palm_tree: return '🌴';
      case TileType.clover: return '🍀';
      case TileType.seedling: return '🌱';
      case TileType.evergreen: return '🌲';
      
      // Food
      case TileType.pizza: return '🍕';
      case TileType.hamburger: return '🍔';
      case TileType.fries: return '🍟';
      case TileType.taco: return '🌮';
      case TileType.burrito: return '🌯';
      case TileType.sushi: return '🍣';
      case TileType.ramen: return '🍜';
      case TileType.spaghetti: return '🍝';
      case TileType.bread: return '🍞';
      case TileType.egg: return '🥚';
      case TileType.cheese: return '🧀';
      case TileType.bacon: return '🥓';
      case TileType.steak: return '🥩';
      case TileType.popcorn: return '🍿';
      case TileType.donut: return '🍩';
      case TileType.cookie: return '🍪';
      case TileType.cake: return '🍰';
      case TileType.ice_cream: return '🍦';
      case TileType.chocolate: return '🍫';
      case TileType.pancake: return '🥞';
      
      // Drinks
      case TileType.coffee: return '☕';
      case TileType.tea: return '🍵';
      case TileType.bubble_tea: return '🧋';
      case TileType.juice: return '🧃';
      case TileType.soda: return '🥤';
      case TileType.beer: return '🍺';
      case TileType.cocktail: return '🍸';
      case TileType.wine: return '🍷';
      case TileType.milk: return '🥛';
      case TileType.water_bottle: return '🍼';
      
      // Objects
      case TileType.gem: return '💎';
      case TileType.heart: return '❤️';
      case TileType.balloon: return '🎈';
      case TileType.gift: return '🎁';
      case TileType.crown: return '👑';
      case TileType.trophy: return '🏆';
      case TileType.rocket: return '🚀';
      case TileType.rainbow: return '🌈';
      case TileType.key: return '🔑';
      case TileType.lock: return '🔒';
      case TileType.shield: return '🛡️';
      case TileType.sword: return '⚔️';
      case TileType.magnifying_glass: return '🔍';
      case TileType.compass: return '🧭';
      case TileType.battery: return '🔋';
      case TileType.light_bulb: return '💡';
      case TileType.clock: return '⏰';
      case TileType.camera: return '📷';
      case TileType.laptop: return '💻';
      case TileType.phone: return '📱';
      
      // Activities
      case TileType.soccer: return '⚽';
      case TileType.basketball: return '🏀';
      case TileType.tennis: return '🎾';
      case TileType.baseball: return '⚾';
      case TileType.volleyball: return '🏐';
      case TileType.golf: return '⛳';
      case TileType.swimming: return '🏊';
      case TileType.boxing: return '🥊';
      case TileType.guitar: return '🎸';
      case TileType.piano: return '🎹';
      case TileType.violin: return '🎻';
      case TileType.drums: return '🥁';
      case TileType.microphone: return '🎤';
      case TileType.easel: return '🖼️';
      case TileType.palette: return '🎨';
      
      // Space
      case TileType.sun: return '☀️';
      case TileType.moon: return '🌙';
      case TileType.star: return '⭐';
      case TileType.planet_saturn: return '🪐';
      case TileType.planet_mars: return '🔴';
      case TileType.comet: return '☄️';
      case TileType.alien: return '👽';
      case TileType.flying_saucer: return '🛸';
      case TileType.telescope: return '🔭';
      case TileType.satellite: return '📡';
      
      // Travel
      case TileType.airplane: return '✈️';
      case TileType.car: return '🚗';
      case TileType.bus: return '🚌';
      case TileType.train: return '🚂';
      case TileType.ship: return '🚢';
      case TileType.bicycle: return '🚲';
      case TileType.motorcycle: return '🏍️';
      case TileType.castle: return '🏰';
      case TileType.beach_umbrella: return '🏖️';
      case TileType.campfire: return '🔥';
      case TileType.map: return '🗺️';
      case TileType.compass_travel: return '🧭';
      
      // Weather
      case TileType.sunny: return '☀️';
      case TileType.cloudy: return '☁️';
      case TileType.rainy: return '🌧️';
      case TileType.lightning: return '⚡';
      case TileType.tornado: return '🌪️';
      case TileType.fog: return '🌫️';
      case TileType.wind: return '🌬️';
      case TileType.rainbow_weather: return '🌈';
      case TileType.thermometer: return '🌡️';
      case TileType.umbrella: return '☂️';
      
      // Clothing
      case TileType.dress: return '👗';
      case TileType.shirt: return '👕';
      case TileType.jeans: return '👖';
      case TileType.coat: return '🧥';
      case TileType.hat: return '🎩';
      case TileType.shoes: return '👞';
      case TileType.sneakers: return '👟';
      case TileType.boots: return '🥾';
      case TileType.glasses: return '👓';
      case TileType.watch: return '⌚';
      
      // Home
      case TileType.bed: return '🛏️';
      case TileType.lamp: return '💡';
      case TileType.chair: return '🪑';
      case TileType.mirror: return '🪞';
      case TileType.bathtub: return '🛀';
      case TileType.toilet: return '🚽';
      case TileType.television: return '📺';
      case TileType.sofa: return '🛋️';
      case TileType.door: return '🚪';
      case TileType.window: return '🪟';
      case TileType.key_home: return '🔑';
      case TileType.house: return '🏠';
      
      // Medical & Tools
      case TileType.hammer: return '🔨';
      case TileType.wrench: return '🔧';
      case TileType.screwdriver: return '🪛';
      case TileType.syringe: return '💉';
      case TileType.pill: return '💊';
      case TileType.test_tube: return '🧪';
      case TileType.microscope: return '🔬';
      case TileType.stethoscope: return '🩺';
      case TileType.scale: return '⚖️';
      case TileType.DNA: return '🧬';
    }
  }

  Color get color {
    switch (type) {
      // Fruits
      case TileType.cherry: return Colors.red.shade700;
      case TileType.strawberry: return Colors.pink.shade600;
      case TileType.watermelon: return Colors.green.shade600;
      case TileType.grape: return Colors.purple.shade600;
      case TileType.lemon: return Colors.yellow.shade700;
      case TileType.orange: return Colors.orange.shade600;
      case TileType.blueberry: return Colors.blue.shade700;
      case TileType.apple: return Colors.red.shade600;
      case TileType.peach: return Colors.orange.shade300;
      case TileType.pineapple: return Colors.yellow.shade600;
      case TileType.banana: return Colors.yellow.shade500;
      case TileType.kiwi: return Colors.green.shade700;
      case TileType.pear: return Colors.lightGreen.shade400;
      case TileType.mango: return Colors.orange.shade500;
      case TileType.coconut: return Colors.brown.shade400;
      case TileType.avocado: return Colors.green.shade800;
      case TileType.melon: return Colors.lightGreen.shade300;
      case TileType.pomegranate: return Colors.red.shade800;
      case TileType.apricot: return Colors.orange.shade400;
      case TileType.raspberry: return Colors.pink.shade700;
      
      // Vegetables
      case TileType.carrot: return Colors.orange.shade800;
      case TileType.tomato: return Colors.red.shade500;
      case TileType.corn: return Colors.yellow.shade600;
      case TileType.pepper: return Colors.red.shade700;
      case TileType.eggplant: return Colors.purple.shade700;
      case TileType.broccoli: return Colors.green.shade700;
      case TileType.mushroom: return Colors.brown.shade300;
      case TileType.potato: return Colors.brown.shade400;
      case TileType.pumpkin: return Colors.orange.shade900;
      case TileType.cucumber: return Colors.green.shade500;
      case TileType.onion: return Colors.white70;
      case TileType.garlic: return Colors.grey.shade200;
      case TileType.lettuce: return Colors.green.shade400;
      case TileType.radish: return Colors.pink.shade200;
      case TileType.cabbage: return Colors.green.shade300;
      
      // Animals
      case TileType.dog: return Colors.brown.shade400;
      case TileType.cat: return Colors.orange.shade400;
      case TileType.rabbit: return Colors.grey.shade400;
      case TileType.bear: return Colors.brown.shade600;
      case TileType.fox: return Colors.orange.shade700;
      case TileType.lion: return Colors.amber.shade600;
      case TileType.panda: return Colors.grey.shade800;
      case TileType.koala: return Colors.grey.shade500;
      case TileType.penguin: return Colors.blueGrey.shade700;
      case TileType.dolphin: return Colors.blue.shade400;
      case TileType.butterfly: return Colors.purple.shade400;
      case TileType.bee: return Colors.amber.shade500;
      case TileType.tiger: return Colors.orange.shade800;
      case TileType.elephant: return Colors.grey.shade600;
      case TileType.giraffe: return Colors.amber.shade700;
      case TileType.monkey: return Colors.brown.shade500;
      case TileType.pig: return Colors.pink.shade200;
      case TileType.cow: return Colors.grey.shade300;
      case TileType.horse: return Colors.brown.shade700;
      case TileType.sheep: return Colors.grey.shade100;
      
      // Marine Life
      case TileType.whale: return Colors.blue.shade800;
      case TileType.shark: return Colors.blueGrey.shade600;
      case TileType.octopus: return Colors.purple.shade500;
      case TileType.crab: return Colors.red.shade600;
      case TileType.lobster: return Colors.red.shade800;
      case TileType.shrimp: return Colors.pink.shade300;
      case TileType.squid: return Colors.pink.shade200;
      case TileType.jellyfish: return Colors.lightBlue.shade200;
      case TileType.seahorse: return Colors.orange.shade300;
      case TileType.turtle: return Colors.green.shade600;
      case TileType.tropical_fish: return Colors.orange.shade400;
      case TileType.blowfish: return Colors.yellow.shade400;
      case TileType.shell: return Colors.amber.shade100;
      case TileType.coral: return Colors.pink.shade400;
      case TileType.anchor: return Colors.blueGrey.shade800;
      
      // Insects
      case TileType.ant: return Colors.black87;
      case TileType.spider: return Colors.grey.shade900;
      case TileType.ladybug: return Colors.red.shade700;
      case TileType.cricket: return Colors.green.shade800;
      case TileType.beetle: return Colors.blueGrey.shade900;
      case TileType.scorpion: return Colors.brown.shade800;
      case TileType.mosquito: return Colors.grey.shade700;
      case TileType.fly: return Colors.black54;
      case TileType.dragon_fly: return Colors.cyan.shade600;
      case TileType.worm: return Colors.pink.shade100;
      
      // Flowers
      case TileType.rose: return Colors.red.shade400;
      case TileType.tulip: return Colors.pink.shade400;
      case TileType.sunflower: return Colors.yellow.shade600;
      case TileType.cherry_blossom: return Colors.pink.shade300;
      case TileType.hibiscus: return Colors.pink.shade500;
      case TileType.daisy: return Colors.white;
      case TileType.blossom: return Colors.pink.shade100;
      case TileType.orchid: return Colors.purple.shade300;
      case TileType.cactus_flower: return Colors.green.shade600;
      case TileType.bouquet: return Colors.pink.shade200;
      case TileType.wilt_flower: return Colors.grey.shade600;
      case TileType.lotus: return Colors.pink.shade200;
      
      // Nature
      case TileType.tree: return Colors.green.shade800;
      case TileType.leaf: return Colors.green.shade500;
      case TileType.acorn: return Colors.brown.shade600;
      case TileType.snowflake: return Colors.cyan.shade300;
      case TileType.raindrop: return Colors.blue.shade400;
      case TileType.mountain: return Colors.grey.shade600;
      case TileType.cactus: return Colors.green.shade700;
      case TileType.volcano: return Colors.red.shade900;
      case TileType.rock: return Colors.grey.shade700;
      case TileType.wood: return Colors.brown.shade800;
      case TileType.bamboo: return Colors.green.shade900;
      case TileType.palm_tree: return Colors.green.shade600;
      case TileType.clover: return Colors.lightGreen.shade600;
      case TileType.seedling: return Colors.lightGreen.shade400;
      case TileType.evergreen: return Colors.teal.shade900;
      
      // Food
      case TileType.pizza: return Colors.orange.shade700;
      case TileType.hamburger: return Colors.brown.shade500;
      case TileType.fries: return Colors.yellow.shade700;
      case TileType.taco: return Colors.orange.shade800;
      case TileType.burrito: return Colors.brown.shade400;
      case TileType.sushi: return Colors.white;
      case TileType.ramen: return Colors.amber.shade200;
      case TileType.spaghetti: return Colors.yellow.shade100;
      case TileType.bread: return Colors.brown.shade300;
      case TileType.egg: return Colors.white;
      case TileType.cheese: return Colors.amber.shade400;
      case TileType.bacon: return Colors.red.shade300;
      case TileType.steak: return Colors.red.shade900;
      case TileType.popcorn: return Colors.white70;
      case TileType.donut: return Colors.pink.shade200;
      case TileType.cookie: return Colors.brown.shade400;
      case TileType.cake: return Colors.pink.shade100;
      case TileType.ice_cream: return Colors.lightBlue.shade100;
      case TileType.chocolate: return Colors.brown.shade900;
      case TileType.pancake: return Colors.orange.shade300;
      
      // Drinks
      case TileType.coffee: return Colors.brown.shade800;
      case TileType.tea: return Colors.green.shade800;
      case TileType.bubble_tea: return Colors.orange.shade200;
      case TileType.juice: return Colors.orange.shade400;
      case TileType.soda: return Colors.red.shade600;
      case TileType.beer: return Colors.amber.shade700;
      case TileType.cocktail: return Colors.green.shade300;
      case TileType.wine: return Colors.red.shade900;
      case TileType.milk: return Colors.blueGrey.shade100;
      case TileType.water_bottle: return Colors.lightBlue.shade300;
      
      // Objects
      case TileType.gem: return Colors.cyan.shade400;
      case TileType.heart: return Colors.red;
      case TileType.balloon: return Colors.pink.shade400;
      case TileType.gift: return Colors.red.shade300;
      case TileType.crown: return Colors.amber.shade400;
      case TileType.trophy: return Colors.amber.shade600;
      case TileType.rocket: return Colors.blueGrey.shade400;
      case TileType.rainbow: return Colors.purple.shade300;
      case TileType.key: return Colors.amber.shade200;
      case TileType.lock: return Colors.grey.shade700;
      case TileType.shield: return Colors.blueGrey.shade600;
      case TileType.sword: return Colors.grey.shade400;
      case TileType.magnifying_glass: return Colors.blue.shade200;
      case TileType.compass: return Colors.blueGrey.shade800;
      case TileType.battery: return Colors.green.shade600;
      case TileType.light_bulb: return Colors.amber.shade300;
      case TileType.clock: return Colors.red.shade300;
      case TileType.camera: return Colors.grey.shade800;
      case TileType.laptop: return Colors.blueGrey.shade700;
      case TileType.phone: return Colors.black87;
      
      // Activities
      case TileType.soccer: return Colors.white;
      case TileType.basketball: return Colors.orange.shade800;
      case TileType.tennis: return Colors.lightGreen.shade400;
      case TileType.baseball: return Colors.grey.shade100;
      case TileType.volleyball: return Colors.yellow.shade100;
      case TileType.golf: return Colors.green.shade600;
      case TileType.swimming: return Colors.blue.shade300;
      case TileType.boxing: return Colors.red.shade800;
      case TileType.guitar: return Colors.brown.shade600;
      case TileType.piano: return Colors.black87;
      case TileType.violin: return Colors.brown.shade700;
      case TileType.drums: return Colors.red.shade600;
      case TileType.microphone: return Colors.grey.shade700;
      case TileType.easel: return Colors.brown.shade400;
      case TileType.palette: return Colors.white70;
      
      // Space
      case TileType.sun: return Colors.orange;
      case TileType.moon: return Colors.amber.shade100;
      case TileType.star: return Colors.yellow;
      case TileType.planet_saturn: return Colors.orange.shade300;
      case TileType.planet_mars: return Colors.red.shade700;
      case TileType.comet: return Colors.cyan.shade100;
      case TileType.alien: return Colors.lightGreen.shade600;
      case TileType.flying_saucer: return Colors.blueGrey.shade500;
      case TileType.telescope: return Colors.indigo.shade800;
      case TileType.satellite: return Colors.grey.shade600;
      
      // Travel
      case TileType.airplane: return Colors.blue.shade100;
      case TileType.car: return Colors.red.shade600;
      case TileType.bus: return Colors.yellow.shade700;
      case TileType.train: return Colors.grey.shade700;
      case TileType.ship: return Colors.blueGrey.shade800;
      case TileType.bicycle: return Colors.blue.shade600;
      case TileType.motorcycle: return Colors.black87;
      case TileType.castle: return Colors.grey.shade500;
      case TileType.beach_umbrella: return Colors.pink.shade300;
      case TileType.campfire: return Colors.deepOrange;
      case TileType.map: return Colors.amber.shade200;
      case TileType.compass_travel: return Colors.blueGrey.shade900;
      
      // Weather
      case TileType.sunny: return Colors.yellow;
      case TileType.cloudy: return Colors.grey.shade300;
      case TileType.rainy: return Colors.blue.shade600;
      case TileType.lightning: return Colors.amber;
      case TileType.tornado: return Colors.blueGrey.shade400;
      case TileType.fog: return Colors.grey.shade400;
      case TileType.wind: return Colors.lightBlue.shade100;
      case TileType.rainbow_weather: return Colors.purple.shade300;
      case TileType.thermometer: return Colors.red.shade400;
      case TileType.umbrella: return Colors.purple.shade500;
      
      // Clothing
      case TileType.dress: return Colors.pink.shade300;
      case TileType.shirt: return Colors.blue.shade300;
      case TileType.jeans: return Colors.indigo.shade400;
      case TileType.coat: return Colors.brown.shade600;
      case TileType.hat: return Colors.black87;
      case TileType.shoes: return Colors.brown.shade800;
      case TileType.sneakers: return Colors.red.shade500;
      case TileType.boots: return Colors.brown.shade900;
      case TileType.glasses: return Colors.grey.shade800;
      case TileType.watch: return Colors.blueGrey.shade600;
      
      // Home
      case TileType.bed: return Colors.blue.shade800;
      case TileType.lamp: return Colors.amber.shade200;
      case TileType.chair: return Colors.brown.shade500;
      case TileType.mirror: return Colors.cyan.shade100;
      case TileType.bathtub: return Colors.white70;
      case TileType.toilet: return Colors.white;
      case TileType.television: return Colors.black87;
      case TileType.sofa: return Colors.teal.shade700;
      case TileType.door: return Colors.brown.shade800;
      case TileType.window: return Colors.lightBlue.shade100;
      case TileType.key_home: return Colors.amber.shade300;
      case TileType.house: return Colors.orange.shade100;
      
      // Medical & Tools
      case TileType.hammer: return Colors.grey.shade700;
      case TileType.wrench: return Colors.blueGrey.shade400;
      case TileType.screwdriver: return Colors.orange.shade700;
      case TileType.syringe: return Colors.blueGrey.shade200;
      case TileType.pill: return Colors.red.shade400;
      case TileType.test_tube: return Colors.purple.shade200;
      case TileType.microscope: return Colors.grey.shade800;
      case TileType.stethoscope: return Colors.black54;
      case TileType.scale: return Colors.amber.shade600;
      case TileType.DNA: return Colors.blue.shade600;
    }
  }

  IconData get icon {
    // Fallback icons if emoji doesn't render
    switch (type) {
      // Fruits
      case TileType.cherry: return Icons.nature;
      case TileType.strawberry: return Icons.eco;
      case TileType.watermelon: return Icons.spa;
      case TileType.grape: return Icons.grain;
      case TileType.lemon: return Icons.circle;
      case TileType.orange: return Icons.circle_outlined;
      case TileType.blueberry: return Icons.bubble_chart;
      case TileType.apple: return Icons.apple;
      case TileType.peach: return Icons.favorite;
      case TileType.pineapple: return Icons.grass;
      case TileType.banana: return Icons.wb_sunny_outlined;
      case TileType.kiwi: return Icons.lens;
      case TileType.pear: return Icons.nature;
      case TileType.mango: return Icons.eco;
      case TileType.coconut: return Icons.blur_on;
      case TileType.avocado: return Icons.spa;
      case TileType.melon: return Icons.circle;
      case TileType.pomegranate: return Icons.circle;
      case TileType.apricot: return Icons.circle;
      case TileType.raspberry: return Icons.bubble_chart;
      
      // Vegetables
      case TileType.carrot: return Icons.local_florist;
      case TileType.tomato: return Icons.circle;
      case TileType.corn: return Icons.grain;
      case TileType.pepper: return Icons.whatshot;
      case TileType.eggplant: return Icons.egg;
      case TileType.broccoli: return Icons.forest;
      case TileType.mushroom: return Icons.forest;
      case TileType.potato: return Icons.circle;
      case TileType.pumpkin: return Icons.circle;
      case TileType.cucumber: return Icons.horizontal_rule;
      case TileType.onion: return Icons.circle;
      case TileType.garlic: return Icons.cloud_outlined;
      case TileType.lettuce: return Icons.grass;
      case TileType.radish: return Icons.circle;
      case TileType.cabbage: return Icons.grass;
      
      // Animals
      case TileType.dog: return Icons.pets;
      case TileType.cat: return Icons.pets;
      case TileType.rabbit: return Icons.cruelty_free;
      case TileType.bear: return Icons.pets;
      case TileType.fox: return Icons.pets;
      case TileType.lion: return Icons.pets;
      case TileType.panda: return Icons.pets;
      case TileType.koala: return Icons.pets;
      case TileType.penguin: return Icons.ac_unit;
      case TileType.dolphin: return Icons.water;
      case TileType.butterfly: return Icons.flutter_dash;
      case TileType.bee: return Icons.bug_report;
      case TileType.tiger: return Icons.pets;
      case TileType.elephant: return Icons.pets;
      case TileType.giraffe: return Icons.pets;
      case TileType.monkey: return Icons.pets;
      case TileType.pig: return Icons.pets;
      case TileType.cow: return Icons.pets;
      case TileType.horse: return Icons.pets;
      case TileType.sheep: return Icons.pets;
      
      // Marine Life
      case TileType.whale: return Icons.water;
      case TileType.shark: return Icons.water;
      case TileType.octopus: return Icons.water;
      case TileType.crab: return Icons.water;
      case TileType.lobster: return Icons.water;
      case TileType.shrimp: return Icons.water;
      case TileType.squid: return Icons.water;
      case TileType.jellyfish: return Icons.water;
      case TileType.seahorse: return Icons.water;
      case TileType.turtle: return Icons.water;
      case TileType.tropical_fish: return Icons.water;
      case TileType.blowfish: return Icons.water;
      case TileType.shell: return Icons.water;
      case TileType.coral: return Icons.water;
      case TileType.anchor: return Icons.anchor;
      
      // Insects
      case TileType.ant: return Icons.bug_report;
      case TileType.spider: return Icons.bug_report;
      case TileType.ladybug: return Icons.bug_report;
      case TileType.cricket: return Icons.bug_report;
      case TileType.beetle: return Icons.bug_report;
      case TileType.scorpion: return Icons.bug_report;
      case TileType.mosquito: return Icons.bug_report;
      case TileType.fly: return Icons.bug_report;
      case TileType.dragon_fly: return Icons.bug_report;
      case TileType.worm: return Icons.bug_report;
      
      // Flowers
      case TileType.rose: return Icons.local_florist;
      case TileType.tulip: return Icons.local_florist;
      case TileType.sunflower: return Icons.wb_sunny;
      case TileType.cherry_blossom: return Icons.filter_vintage;
      case TileType.hibiscus: return Icons.local_florist;
      case TileType.daisy: return Icons.filter_vintage;
      case TileType.blossom: return Icons.filter_vintage;
      case TileType.orchid: return Icons.local_florist;
      case TileType.cactus_flower: return Icons.local_florist;
      case TileType.bouquet: return Icons.local_florist;
      case TileType.wilt_flower: return Icons.local_florist;
      case TileType.lotus: return Icons.local_florist;
      
      // Nature
      case TileType.tree: return Icons.park;
      case TileType.leaf: return Icons.eco;
      case TileType.acorn: return Icons.park;
      case TileType.snowflake: return Icons.ac_unit;
      case TileType.raindrop: return Icons.water_drop;
      case TileType.mountain: return Icons.terrain;
      case TileType.cactus: return Icons.grass;
      case TileType.volcano: return Icons.terrain;
      case TileType.rock: return Icons.terrain;
      case TileType.wood: return Icons.park;
      case TileType.bamboo: return Icons.park;
      case TileType.palm_tree: return Icons.park;
      case TileType.clover: return Icons.eco;
      case TileType.seedling: return Icons.eco;
      case TileType.evergreen: return Icons.park;
      
      // Food
      case TileType.pizza: return Icons.local_pizza;
      case TileType.hamburger: return Icons.lunch_dining;
      case TileType.fries: return Icons.fastfood;
      case TileType.taco: return Icons.fastfood;
      case TileType.burrito: return Icons.fastfood;
      case TileType.sushi: return Icons.fastfood;
      case TileType.ramen: return Icons.ramen_dining;
      case TileType.spaghetti: return Icons.dinner_dining;
      case TileType.bread: return Icons.bakery_dining;
      case TileType.egg: return Icons.egg;
      case TileType.cheese: return Icons.fastfood;
      case TileType.bacon: return Icons.fastfood;
      case TileType.steak: return Icons.dinner_dining;
      case TileType.popcorn: return Icons.fastfood;
      case TileType.donut: return Icons.bakery_dining;
      case TileType.cookie: return Icons.cookie;
      case TileType.cake: return Icons.cake;
      case TileType.ice_cream: return Icons.icecream;
      case TileType.chocolate: return Icons.fastfood;
      case TileType.pancake: return Icons.bakery_dining;
      
      // Drinks
      case TileType.coffee: return Icons.coffee;
      case TileType.tea: return Icons.coffee;
      case TileType.bubble_tea: return Icons.coffee;
      case TileType.juice: return Icons.local_drink;
      case TileType.soda: return Icons.local_drink;
      case TileType.beer: return Icons.sports_bar;
      case TileType.cocktail: return Icons.local_bar;
      case TileType.wine: return Icons.wine_bar;
      case TileType.milk: return Icons.local_drink;
      case TileType.water_bottle: return Icons.local_drink;
      
      // Objects
      case TileType.gem: return Icons.diamond;
      case TileType.heart: return Icons.favorite;
      case TileType.balloon: return Icons.celebration;
      case TileType.gift: return Icons.card_giftcard;
      case TileType.crown: return Icons.workspace_premium;
      case TileType.trophy: return Icons.emoji_events;
      case TileType.rocket: return Icons.rocket_launch;
      case TileType.rainbow: return Icons.lens_blur;
      case TileType.key: return Icons.key;
      case TileType.lock: return Icons.lock;
      case TileType.shield: return Icons.shield;
      case TileType.sword: return Icons.flash_on;
      case TileType.magnifying_glass: return Icons.search;
      case TileType.compass: return Icons.explore;
      case TileType.battery: return Icons.battery_charging_full;
      case TileType.light_bulb: return Icons.lightbulb;
      case TileType.clock: return Icons.access_time;
      case TileType.camera: return Icons.camera_alt;
      case TileType.laptop: return Icons.laptop;
      case TileType.phone: return Icons.smartphone;
      
      // Activities
      case TileType.soccer: return Icons.sports_soccer;
      case TileType.basketball: return Icons.sports_basketball;
      case TileType.tennis: return Icons.sports_tennis;
      case TileType.baseball: return Icons.sports_baseball;
      case TileType.volleyball: return Icons.sports_volleyball;
      case TileType.golf: return Icons.sports_golf;
      case TileType.swimming: return Icons.pool;
      case TileType.boxing: return Icons.sports_mma;
      case TileType.guitar: return Icons.music_note;
      case TileType.piano: return Icons.music_note;
      case TileType.violin: return Icons.music_note;
      case TileType.drums: return Icons.music_note;
      case TileType.microphone: return Icons.mic;
      case TileType.easel: return Icons.palette;
      case TileType.palette: return Icons.palette;
      
      // Space
      case TileType.sun: return Icons.wb_sunny;
      case TileType.moon: return Icons.nightlight_round;
      case TileType.star: return Icons.star;
      case TileType.planet_saturn: return Icons.public;
      case TileType.planet_mars: return Icons.public;
      case TileType.comet: return Icons.speed;
      case TileType.alien: return Icons.face;
      case TileType.flying_saucer: return Icons.rocket;
      case TileType.telescope: return Icons.search;
      case TileType.satellite: return Icons.settings_input_antenna;
      
      // Travel
      case TileType.airplane: return Icons.flight;
      case TileType.car: return Icons.directions_car;
      case TileType.bus: return Icons.directions_bus;
      case TileType.train: return Icons.directions_railway;
      case TileType.ship: return Icons.directions_boat;
      case TileType.bicycle: return Icons.directions_bike;
      case TileType.motorcycle: return Icons.motorcycle;
      case TileType.castle: return Icons.fort;
      case TileType.beach_umbrella: return Icons.beach_access;
      case TileType.campfire: return Icons.local_fire_department;
      case TileType.map: return Icons.map;
      case TileType.compass_travel: return Icons.explore;
      
      // Weather
      case TileType.sunny: return Icons.wb_sunny;
      case TileType.cloudy: return Icons.cloud;
      case TileType.rainy: return Icons.umbrella;
      case TileType.lightning: return Icons.flash_on;
      case TileType.tornado: return Icons.cyclone;
      case TileType.fog: return Icons.waves;
      case TileType.wind: return Icons.air;
      case TileType.rainbow_weather: return Icons.lens_blur;
      case TileType.thermometer: return Icons.thermostat;
      case TileType.umbrella: return Icons.umbrella;
      
      // Clothing
      case TileType.dress: return Icons.checkroom;
      case TileType.shirt: return Icons.checkroom;
      case TileType.jeans: return Icons.checkroom;
      case TileType.coat: return Icons.checkroom;
      case TileType.hat: return Icons.checkroom;
      case TileType.shoes: return Icons.checkroom;
      case TileType.sneakers: return Icons.checkroom;
      case TileType.boots: return Icons.checkroom;
      case TileType.glasses: return Icons.remove_red_eye;
      case TileType.watch: return Icons.watch;
      
      // Home
      case TileType.bed: return Icons.bed;
      case TileType.lamp: return Icons.lightbulb;
      case TileType.chair: return Icons.chair;
      case TileType.mirror: return Icons.square;
      case TileType.bathtub: return Icons.bathtub;
      case TileType.toilet: return Icons.wc;
      case TileType.television: return Icons.tv;
      case TileType.sofa: return Icons.chair_alt;
      case TileType.door: return Icons.door_front_door;
      case TileType.window: return Icons.window;
      case TileType.key_home: return Icons.key;
      case TileType.house: return Icons.home;
      
      // Medical & Tools
      case TileType.hammer: return Icons.build;
      case TileType.wrench: return Icons.build;
      case TileType.screwdriver: return Icons.build;
      case TileType.syringe: return Icons.medical_services;
      case TileType.pill: return Icons.medical_services;
      case TileType.test_tube: return Icons.science;
      case TileType.microscope: return Icons.biotech;
      case TileType.stethoscope: return Icons.medical_services;
      case TileType.scale: return Icons.scale;
      case TileType.DNA: return Icons.biotech;
    }
  }
}
