import 'package:flutter/material.dart';

enum StatType {
  height('Height', 'cm', false, Icons.height, 160, 225),
  weight('Weight', 'kg', false, Icons.fitness_center, 70, 175),
  matchesWon('Matches Won', 'wins', false, Icons.emoji_events, 200, 2000),
  matchesLost('Matches Lost', 'losses', true, Icons.trending_down, 50, 750),
  winRatio('Win Ratio', '%', false, Icons.percent, 55, 92),
  worldTitles('World Titles', '', false, Icons.military_tech, 1, 16),
  finisherImpact('Impact Rating', '/100', false, Icons.bolt, 80, 100),
  brawlRating('Brawl Rating', '/100', false, Icons.local_fire_department, 70, 100);

  final String label;
  final String unit;
  final bool lowerWins;
  final IconData icon;
  final double minRef;
  final double maxRef;

  const StatType(
    this.label,
    this.unit,
    this.lowerWins,
    this.icon,
    this.minRef,
    this.maxRef,
  );

  String formatValue(double value) {
    final formatted = value.toStringAsFixed(0);
    if (unit.isEmpty) return formatted;
    if (unit == '%' || unit == '/100') return '$formatted$unit';
    return '$formatted $unit';
  }

  /// Returns a 0.0–1.0 strength score where higher is always better.
  double normalizedScore(double value) {
    final raw = ((value - minRef) / (maxRef - minRef)).clamp(0.0, 1.0);
    return lowerWins ? 1.0 - raw : raw;
  }
}

enum CardRarity {
  legend('LEGEND', Color(0xFFFFB300)),
  icon('ICON', Color(0xFFB388FF)),
  champion('CHAMPION', Color(0xFF40C4FF)),
  contender('CONTENDER', Color(0xFF69F0AE));

  final String label;
  final Color color;

  const CardRarity(this.label, this.color);
}

enum WrestlerStyle {
  powerhouse('Powerhouse'),
  highFlyer('High-Flyer'),
  technician('Technician'),
  brawler('Brawler'),
  showstopper('Showstopper');

  final String label;

  const WrestlerStyle(this.label);
}

enum Difficulty {
  rookie('Rookie', 'CPU often overlooks its best stat'),
  pro('Pro', 'CPU picks its strongest normalized stat'),
  legend('Legend', 'CPU picks near-optimal counters');

  final String label;
  final String description;

  const Difficulty(this.label, this.description);
}

enum DeckSize {
  quick('Quick', 8),
  standard('Standard', 12),
  full('Full Roster', 16);

  final String label;
  final int count;

  const DeckSize(this.label, this.count);
}

class WrestlerCard {
  final String id;
  final String name;
  final String alias;
  final String signatureMove;
  final String origin;
  final CardRarity rarity;
  final WrestlerStyle style;
  final IconData icon;
  final Color primaryColor;
  final Color secondaryColor;
  final Map<StatType, double> stats;

  const WrestlerCard({
    required this.id,
    required this.name,
    required this.alias,
    required this.signatureMove,
    required this.origin,
    required this.rarity,
    required this.style,
    required this.icon,
    required this.primaryColor,
    required this.secondaryColor,
    required this.stats,
  });

  double valueFor(StatType stat) => stats[stat] ?? 0;

  double normalizedFor(StatType stat) => stat.normalizedScore(valueFor(stat));

  /// Overall power score (0–99) derived from normalized stats.
  int get overallRating {
    double sum = 0;
    for (final stat in StatType.values) {
      sum += normalizedFor(stat);
    }
    return ((sum / StatType.values.length) * 35 + 65).round().clamp(60, 99);
  }

  static List<WrestlerCard> getFullDeck() {
    return const [
      WrestlerCard(
        id: '1',
        name: 'The Gravedigger',
        alias: 'Phenom of the Ring',
        signatureMove: 'Tombstone Slam',
        origin: 'Death Valley',
        rarity: CardRarity.legend,
        style: WrestlerStyle.brawler,
        icon: Icons.nights_stay,
        primaryColor: Color(0xFF4A148C),
        secondaryColor: Color(0xFF1A0E2E),
        stats: {
          StatType.height: 208,
          StatType.weight: 136,
          StatType.matchesWon: 1768,
          StatType.matchesLost: 492,
          StatType.winRatio: 78,
          StatType.worldTitles: 7,
          StatType.finisherImpact: 98,
          StatType.brawlRating: 94,
        },
      ),
      WrestlerCard(
        id: '2',
        name: 'The Franchise',
        alias: 'Chain Gang Leader',
        signatureMove: 'Attitude Drop',
        origin: 'West Newbury',
        rarity: CardRarity.legend,
        style: WrestlerStyle.showstopper,
        icon: Icons.workspace_premium,
        primaryColor: Color(0xFF1565C0),
        secondaryColor: Color(0xFF0B1F3A),
        stats: {
          StatType.height: 185,
          StatType.weight: 114,
          StatType.matchesWon: 1795,
          StatType.matchesLost: 420,
          StatType.winRatio: 81,
          StatType.worldTitles: 16,
          StatType.finisherImpact: 95,
          StatType.brawlRating: 91,
        },
      ),
      WrestlerCard(
        id: '3',
        name: 'The Beast Incarnate',
        alias: 'Suplex Destroyer',
        signatureMove: 'Whirlwind F-Slam',
        origin: 'Minnesota',
        rarity: CardRarity.legend,
        style: WrestlerStyle.powerhouse,
        icon: Icons.pets,
        primaryColor: Color(0xFFB71C1C),
        secondaryColor: Color(0xFF2A0C0C),
        stats: {
          StatType.height: 191,
          StatType.weight: 130,
          StatType.matchesWon: 340,
          StatType.matchesLost: 85,
          StatType.winRatio: 80,
          StatType.worldTitles: 10,
          StatType.finisherImpact: 99,
          StatType.brawlRating: 99,
        },
      ),
      WrestlerCard(
        id: '4',
        name: 'El Mystico Fly',
        alias: 'Cruiserweight Legend',
        signatureMove: '619 Kick',
        origin: 'San Diego',
        rarity: CardRarity.icon,
        style: WrestlerStyle.highFlyer,
        icon: Icons.air,
        primaryColor: Color(0xFF00897B),
        secondaryColor: Color(0xFF082623),
        stats: {
          StatType.height: 168,
          StatType.weight: 79,
          StatType.matchesWon: 1120,
          StatType.matchesLost: 650,
          StatType.winRatio: 63,
          StatType.worldTitles: 3,
          StatType.finisherImpact: 90,
          StatType.brawlRating: 78,
        },
      ),
      WrestlerCard(
        id: '5',
        name: 'Stoneheart Jack',
        alias: 'Rattlesnake Rebel',
        signatureMove: 'Lightning Stunner',
        origin: 'Texas',
        rarity: CardRarity.legend,
        style: WrestlerStyle.brawler,
        icon: Icons.electric_bolt,
        primaryColor: Color(0xFF424242),
        secondaryColor: Color(0xFF161616),
        stats: {
          StatType.height: 188,
          StatType.weight: 114,
          StatType.matchesWon: 1320,
          StatType.matchesLost: 310,
          StatType.winRatio: 81,
          StatType.worldTitles: 6,
          StatType.finisherImpact: 97,
          StatType.brawlRating: 97,
        },
      ),
      WrestlerCard(
        id: '6',
        name: 'Viper Fang',
        alias: 'Apex Outlaw',
        signatureMove: 'Shadow Cutter',
        origin: 'St. Louis',
        rarity: CardRarity.icon,
        style: WrestlerStyle.technician,
        icon: Icons.flash_on,
        primaryColor: Color(0xFF2E7D32),
        secondaryColor: Color(0xFF0D2310),
        stats: {
          StatType.height: 196,
          StatType.weight: 113,
          StatType.matchesWon: 1480,
          StatType.matchesLost: 460,
          StatType.winRatio: 76,
          StatType.worldTitles: 14,
          StatType.finisherImpact: 96,
          StatType.brawlRating: 89,
        },
      ),
      WrestlerCard(
        id: '7',
        name: 'Titan Colossus',
        alias: 'The Eighth Wonder',
        signatureMove: 'Mountain Splash',
        origin: 'Grenoble',
        rarity: CardRarity.icon,
        style: WrestlerStyle.powerhouse,
        icon: Icons.shield,
        primaryColor: Color(0xFF5D4037),
        secondaryColor: Color(0xFF201613),
        stats: {
          StatType.height: 224,
          StatType.weight: 172,
          StatType.matchesWon: 890,
          StatType.matchesLost: 112,
          StatType.winRatio: 89,
          StatType.worldTitles: 2,
          StatType.finisherImpact: 94,
          StatType.brawlRating: 93,
        },
      ),
      WrestlerCard(
        id: '8',
        name: 'Nova Kid',
        alias: 'Gravity Breaker',
        signatureMove: 'Shooting Star Press',
        origin: 'Osaka',
        rarity: CardRarity.champion,
        style: WrestlerStyle.highFlyer,
        icon: Icons.rocket_launch,
        primaryColor: Color(0xFF0277BD),
        secondaryColor: Color(0xFF072133),
        stats: {
          StatType.height: 174,
          StatType.weight: 86,
          StatType.matchesWon: 615,
          StatType.matchesLost: 215,
          StatType.winRatio: 74,
          StatType.worldTitles: 4,
          StatType.finisherImpact: 92,
          StatType.brawlRating: 81,
        },
      ),
      WrestlerCard(
        id: '9',
        name: 'Iron Duchess',
        alias: 'Queen of the Canvas',
        signatureMove: 'Crown Lock',
        origin: 'London',
        rarity: CardRarity.icon,
        style: WrestlerStyle.technician,
        icon: Icons.diamond,
        primaryColor: Color(0xFFC2185B),
        secondaryColor: Color(0xFF2D0718),
        stats: {
          StatType.height: 178,
          StatType.weight: 74,
          StatType.matchesWon: 560,
          StatType.matchesLost: 145,
          StatType.winRatio: 79,
          StatType.worldTitles: 12,
          StatType.finisherImpact: 91,
          StatType.brawlRating: 86,
        },
      ),
      WrestlerCard(
        id: '10',
        name: 'Inferno Kane',
        alias: 'Big Red Machine',
        signatureMove: 'Hellfire Chokeslam',
        origin: 'Parts Unknown',
        rarity: CardRarity.champion,
        style: WrestlerStyle.powerhouse,
        icon: Icons.whatshot,
        primaryColor: Color(0xFFD84315),
        secondaryColor: Color(0xFF2D0E05),
        stats: {
          StatType.height: 213,
          StatType.weight: 147,
          StatType.matchesWon: 1245,
          StatType.matchesLost: 690,
          StatType.winRatio: 64,
          StatType.worldTitles: 3,
          StatType.finisherImpact: 93,
          StatType.brawlRating: 95,
        },
      ),
      WrestlerCard(
        id: '11',
        name: 'Golden Blade',
        alias: 'The Showstopper',
        signatureMove: 'Velvet Superkick',
        origin: 'San Antonio',
        rarity: CardRarity.legend,
        style: WrestlerStyle.showstopper,
        icon: Icons.auto_awesome,
        primaryColor: Color(0xFFE65100),
        secondaryColor: Color(0xFF2C1300),
        stats: {
          StatType.height: 185,
          StatType.weight: 102,
          StatType.matchesWon: 1380,
          StatType.matchesLost: 440,
          StatType.winRatio: 76,
          StatType.worldTitles: 4,
          StatType.finisherImpact: 96,
          StatType.brawlRating: 90,
        },
      ),
      WrestlerCard(
        id: '12',
        name: 'Frostbite Sven',
        alias: 'Nordic Wrecking Ball',
        signatureMove: 'Glacier Lariat',
        origin: 'Oslo',
        rarity: CardRarity.contender,
        style: WrestlerStyle.brawler,
        icon: Icons.ac_unit,
        primaryColor: Color(0xFF0097A7),
        secondaryColor: Color(0xFF06252B),
        stats: {
          StatType.height: 198,
          StatType.weight: 134,
          StatType.matchesWon: 420,
          StatType.matchesLost: 165,
          StatType.winRatio: 72,
          StatType.worldTitles: 2,
          StatType.finisherImpact: 89,
          StatType.brawlRating: 92,
        },
      ),
      WrestlerCard(
        id: '13',
        name: 'Maestro Hart',
        alias: 'Master of Submission',
        signatureMove: 'Silver Sharpshooter',
        origin: 'Calgary',
        rarity: CardRarity.icon,
        style: WrestlerStyle.technician,
        icon: Icons.psychology,
        primaryColor: Color(0xFFAD1457),
        secondaryColor: Color(0xFF280617),
        stats: {
          StatType.height: 183,
          StatType.weight: 107,
          StatType.matchesWon: 1185,
          StatType.matchesLost: 295,
          StatType.winRatio: 80,
          StatType.worldTitles: 7,
          StatType.finisherImpact: 88,
          StatType.brawlRating: 87,
        },
      ),
      WrestlerCard(
        id: '14',
        name: 'Stormcaller Maya',
        alias: 'Tempest Champion',
        signatureMove: 'Cyclone Elbow',
        origin: 'Auckland',
        rarity: CardRarity.champion,
        style: WrestlerStyle.showstopper,
        icon: Icons.flare,
        primaryColor: Color(0xFF6A1B9A),
        secondaryColor: Color(0xFF1A0728),
        stats: {
          StatType.height: 176,
          StatType.weight: 72,
          StatType.matchesWon: 495,
          StatType.matchesLost: 130,
          StatType.winRatio: 79,
          StatType.worldTitles: 5,
          StatType.finisherImpact: 91,
          StatType.brawlRating: 84,
        },
      ),
      WrestlerCard(
        id: '15',
        name: 'Ironclad Arjun',
        alias: 'Mumbai Juggernaut',
        signatureMove: 'Thunder Slam',
        origin: 'Mumbai',
        rarity: CardRarity.champion,
        style: WrestlerStyle.powerhouse,
        icon: Icons.gavel,
        primaryColor: Color(0xFFEF6C00),
        secondaryColor: Color(0xFF2D1600),
        stats: {
          StatType.height: 201,
          StatType.weight: 142,
          StatType.matchesWon: 380,
          StatType.matchesLost: 74,
          StatType.winRatio: 84,
          StatType.worldTitles: 4,
          StatType.finisherImpact: 94,
          StatType.brawlRating: 93,
        },
      ),
      WrestlerCard(
        id: '16',
        name: 'Riptide Cole',
        alias: 'Harbor Street Fighter',
        signatureMove: 'Anchor DDT',
        origin: 'Dublin',
        rarity: CardRarity.contender,
        style: WrestlerStyle.brawler,
        icon: Icons.anchor,
        primaryColor: Color(0xFF283593),
        secondaryColor: Color(0xFF0C102E),
        stats: {
          StatType.height: 187,
          StatType.weight: 109,
          StatType.matchesWon: 510,
          StatType.matchesLost: 240,
          StatType.winRatio: 68,
          StatType.worldTitles: 1,
          StatType.finisherImpact: 86,
          StatType.brawlRating: 90,
        },
      ),
    ];
  }

  /// Backward-compatible alias for the original deck method.
  static List<WrestlerCard> getSampleDeck() => getFullDeck();
}

class SessionStats {
  int matchesPlayed = 0;
  int wins = 0;
  int losses = 0;
  int currentStreak = 0;
  int bestStreak = 0;

  void recordWin() {
    matchesPlayed++;
    wins++;
    currentStreak++;
    if (currentStreak > bestStreak) {
      bestStreak = currentStreak;
    }
  }

  void recordLoss() {
    matchesPlayed++;
    losses++;
    currentStreak = 0;
  }
}
