import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum StatType {
  rank('Rank', '', true, Icons.military_tech, 1, 50),
  height('Height', 'cm', false, Icons.height, 165, 225),
  weight('Weight', 'kg', false, Icons.fitness_center, 60, 270),
  fights('Fights', '', false, Icons.sports_mma, 350, 3500),
  wins('Wins', '', false, Icons.emoji_events, 250, 2150),
  losses('Losses', '', true, Icons.trending_down, 40, 1300),
  winPct('Win %', '%', false, Icons.percent, 50, 90),
  championships('World Titles', '', false, Icons.workspace_premium, 1, 21);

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
    if (this == StatType.rank) return '#${value.toStringAsFixed(0)}';
    if (this == StatType.winPct) return '${value.toStringAsFixed(2)}%';
    final formatted = value.toStringAsFixed(0);
    if (unit.isEmpty) return formatted;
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

enum Difficulty {
  rookie('Rookie', 'CPU often overlooks its best stat'),
  pro('Pro', 'CPU picks its strongest normalized stat'),
  legend('Legend', 'CPU always picks its top stat');

  final String label;
  final String description;

  const Difficulty(this.label, this.description);
}

enum DeckSize {
  quick('Quick', 10),
  standard('Standard', 24),
  full('Full Roster', 50);

  final String label;
  final int count;

  const DeckSize(this.label, this.count);
}

class WrestlerCard {
  final String id;
  final int rank;
  final String name;
  final int age;
  final int weightLbs;
  final double lossPct;
  final CardRarity rarity;
  final IconData icon;
  final Color primaryColor;
  final Color secondaryColor;
  final Map<StatType, double> stats;

  const WrestlerCard({
    required this.id,
    required this.rank,
    required this.name,
    required this.age,
    required this.weightLbs,
    required this.lossPct,
    required this.rarity,
    required this.icon,
    required this.primaryColor,
    required this.secondaryColor,
    required this.stats,
  });

  double valueFor(StatType stat) => stats[stat] ?? 0;

  double normalizedFor(StatType stat) => stat.normalizedScore(valueFor(stat));

  /// Overall power score (60–99) derived from normalized stats.
  int get overallRating {
    double sum = 0;
    for (final stat in StatType.values) {
      sum += normalizedFor(stat);
    }
    return ((sum / StatType.values.length) * 39 + 60).round().clamp(60, 99);
  }

  static List<WrestlerCard> getFullDeck() {
    return const [
      WrestlerCard(
        id: '1',
        rank: 1,
        name: 'The Undertaker',
        age: 61,
        weightLbs: 309,
        lossPct: 24.17,
        rarity: CardRarity.legend,
        icon: Icons.nights_stay,
        primaryColor: Color(0xFF4A148C),
        secondaryColor: Color(0xFF1A0E2E),
        stats: {
          StatType.rank: 1,
          StatType.height: 208,
          StatType.weight: 140,
          StatType.fights: 2400,
          StatType.wins: 1785,
          StatType.losses: 580,
          StatType.winPct: 74.38,
          StatType.championships: 7,
        },
      ),
      WrestlerCard(
        id: '2',
        rank: 2,
        name: 'John Cena',
        age: 49,
        weightLbs: 251,
        lossPct: 20.04,
        rarity: CardRarity.legend,
        icon: Icons.workspace_premium,
        primaryColor: Color(0xFF1565C0),
        secondaryColor: Color(0xFF0B1F3A),
        stats: {
          StatType.rank: 2,
          StatType.height: 185,
          StatType.weight: 114,
          StatType.fights: 2245,
          StatType.wins: 1765,
          StatType.losses: 450,
          StatType.winPct: 78.62,
          StatType.championships: 17,
        },
      ),
      WrestlerCard(
        id: '3',
        rank: 3,
        name: 'Ric Flair',
        age: 77,
        weightLbs: 243,
        lossPct: 36.57,
        rarity: CardRarity.legend,
        icon: Icons.diamond,
        primaryColor: Color(0xFFB71C1C),
        secondaryColor: Color(0xFF2A0C0C),
        stats: {
          StatType.rank: 3,
          StatType.height: 185,
          StatType.weight: 110,
          StatType.fights: 3500,
          StatType.wins: 2050,
          StatType.losses: 1280,
          StatType.winPct: 58.57,
          StatType.championships: 21,
        },
      ),
      WrestlerCard(
        id: '4',
        rank: 4,
        name: 'Stone Cold Steve Austin',
        age: 62,
        weightLbs: 252,
        lossPct: 30.0,
        rarity: CardRarity.legend,
        icon: Icons.electric_bolt,
        primaryColor: Color(0xFF00695C),
        secondaryColor: Color(0xFF06231F),
        stats: {
          StatType.rank: 4,
          StatType.height: 188,
          StatType.weight: 114,
          StatType.fights: 1150,
          StatType.wins: 775,
          StatType.losses: 345,
          StatType.winPct: 67.39,
          StatType.championships: 6,
        },
      ),
      WrestlerCard(
        id: '5',
        rank: 5,
        name: 'The Rock',
        age: 54,
        weightLbs: 260,
        lossPct: 33.52,
        rarity: CardRarity.legend,
        icon: Icons.whatshot,
        primaryColor: Color(0xFF424242),
        secondaryColor: Color(0xFF161616),
        stats: {
          StatType.rank: 5,
          StatType.height: 196,
          StatType.weight: 118,
          StatType.fights: 880,
          StatType.wins: 560,
          StatType.losses: 295,
          StatType.winPct: 63.64,
          StatType.championships: 10,
        },
      ),
      WrestlerCard(
        id: '6',
        rank: 6,
        name: 'Hulk Hogan',
        age: 73,
        weightLbs: 302,
        lossPct: 18.54,
        rarity: CardRarity.legend,
        icon: Icons.stars,
        primaryColor: Color(0xFF2E7D32),
        secondaryColor: Color(0xFF0D2310),
        stats: {
          StatType.rank: 6,
          StatType.height: 201,
          StatType.weight: 137,
          StatType.fights: 2050,
          StatType.wins: 1620,
          StatType.losses: 380,
          StatType.winPct: 79.02,
          StatType.championships: 13,
        },
      ),
      WrestlerCard(
        id: '7',
        rank: 7,
        name: 'Triple H',
        age: 57,
        weightLbs: 255,
        lossPct: 35.79,
        rarity: CardRarity.legend,
        icon: Icons.gavel,
        primaryColor: Color(0xFF5D4037),
        secondaryColor: Color(0xFF201613),
        stats: {
          StatType.rank: 7,
          StatType.height: 193,
          StatType.weight: 116,
          StatType.fights: 1900,
          StatType.wins: 1180,
          StatType.losses: 680,
          StatType.winPct: 62.11,
          StatType.championships: 14,
        },
      ),
      WrestlerCard(
        id: '8',
        rank: 8,
        name: 'Shawn Michaels',
        age: 61,
        weightLbs: 227,
        lossPct: 33.85,
        rarity: CardRarity.legend,
        icon: Icons.auto_awesome,
        primaryColor: Color(0xFF0277BD),
        secondaryColor: Color(0xFF072133),
        stats: {
          StatType.rank: 8,
          StatType.height: 185,
          StatType.weight: 103,
          StatType.fights: 1950,
          StatType.wins: 1245,
          StatType.losses: 660,
          StatType.winPct: 63.85,
          StatType.championships: 4,
        },
      ),
      WrestlerCard(
        id: '9',
        rank: 9,
        name: 'Bret Hart',
        age: 69,
        weightLbs: 235,
        lossPct: 26.19,
        rarity: CardRarity.legend,
        icon: Icons.psychology,
        primaryColor: Color(0xFFC2185B),
        secondaryColor: Color(0xFF2D0718),
        stats: {
          StatType.rank: 9,
          StatType.height: 183,
          StatType.weight: 107,
          StatType.fights: 2100,
          StatType.wins: 1480,
          StatType.losses: 550,
          StatType.winPct: 70.48,
          StatType.championships: 7,
        },
      ),
      WrestlerCard(
        id: '10',
        rank: 10,
        name: 'Randy Orton',
        age: 46,
        weightLbs: 250,
        lossPct: 37.87,
        rarity: CardRarity.legend,
        icon: Icons.flash_on,
        primaryColor: Color(0xFFD84315),
        secondaryColor: Color(0xFF2D0E05),
        stats: {
          StatType.rank: 10,
          StatType.height: 196,
          StatType.weight: 113,
          StatType.fights: 2350,
          StatType.wins: 1420,
          StatType.losses: 890,
          StatType.winPct: 60.43,
          StatType.championships: 14,
        },
      ),
      WrestlerCard(
        id: '11',
        rank: 11,
        name: 'Brock Lesnar',
        age: 49,
        weightLbs: 286,
        lossPct: 26.04,
        rarity: CardRarity.icon,
        icon: Icons.pets,
        primaryColor: Color(0xFF6A1B9A),
        secondaryColor: Color(0xFF1A0728),
        stats: {
          StatType.rank: 11,
          StatType.height: 191,
          StatType.weight: 130,
          StatType.fights: 480,
          StatType.wins: 345,
          StatType.losses: 125,
          StatType.winPct: 71.88,
          StatType.championships: 12,
        },
      ),
      WrestlerCard(
        id: '12',
        rank: 12,
        name: 'Roman Reigns',
        age: 41,
        weightLbs: 265,
        lossPct: 27.21,
        rarity: CardRarity.icon,
        icon: Icons.shield,
        primaryColor: Color(0xFF00838F),
        secondaryColor: Color(0xFF06252B),
        stats: {
          StatType.rank: 12,
          StatType.height: 191,
          StatType.weight: 120,
          StatType.fights: 1360,
          StatType.wins: 965,
          StatType.losses: 370,
          StatType.winPct: 70.96,
          StatType.championships: 7,
        },
      ),
      WrestlerCard(
        id: '13',
        rank: 13,
        name: 'CM Punk',
        age: 48,
        weightLbs: 218,
        lossPct: 30.86,
        rarity: CardRarity.icon,
        icon: Icons.bolt,
        primaryColor: Color(0xFFAD1457),
        secondaryColor: Color(0xFF280617),
        stats: {
          StatType.rank: 13,
          StatType.height: 188,
          StatType.weight: 99,
          StatType.fights: 1620,
          StatType.wins: 1090,
          StatType.losses: 500,
          StatType.winPct: 67.28,
          StatType.championships: 12,
        },
      ),
      WrestlerCard(
        id: '14',
        rank: 14,
        name: 'Cody Rhodes',
        age: 41,
        weightLbs: 220,
        lossPct: 35.96,
        rarity: CardRarity.icon,
        icon: Icons.star,
        primaryColor: Color(0xFFEF6C00),
        secondaryColor: Color(0xFF2D1600),
        stats: {
          StatType.rank: 14,
          StatType.height: 188,
          StatType.weight: 100,
          StatType.fights: 1780,
          StatType.wins: 1110,
          StatType.losses: 640,
          StatType.winPct: 62.36,
          StatType.championships: 5,
        },
      ),
      WrestlerCard(
        id: '15',
        rank: 15,
        name: 'Seth Rollins',
        age: 40,
        weightLbs: 217,
        lossPct: 35.68,
        rarity: CardRarity.icon,
        icon: Icons.flare,
        primaryColor: Color(0xFF283593),
        secondaryColor: Color(0xFF0C102E),
        stats: {
          StatType.rank: 15,
          StatType.height: 185,
          StatType.weight: 98,
          StatType.fights: 1850,
          StatType.wins: 1160,
          StatType.losses: 660,
          StatType.winPct: 62.7,
          StatType.championships: 7,
        },
      ),
      WrestlerCard(
        id: '16',
        rank: 16,
        name: 'AJ Styles',
        age: 49,
        weightLbs: 218,
        lossPct: 36.43,
        rarity: CardRarity.icon,
        icon: Icons.air,
        primaryColor: Color(0xFF4A148C),
        secondaryColor: Color(0xFF1A0E2E),
        stats: {
          StatType.rank: 16,
          StatType.height: 180,
          StatType.weight: 99,
          StatType.fights: 2580,
          StatType.wins: 1590,
          StatType.losses: 940,
          StatType.winPct: 61.63,
          StatType.championships: 9,
        },
      ),
      WrestlerCard(
        id: '17',
        rank: 17,
        name: 'Kurt Angle',
        age: 58,
        weightLbs: 237,
        lossPct: 33.8,
        rarity: CardRarity.icon,
        icon: Icons.military_tech,
        primaryColor: Color(0xFF1565C0),
        secondaryColor: Color(0xFF0B1F3A),
        stats: {
          StatType.rank: 17,
          StatType.height: 183,
          StatType.weight: 108,
          StatType.fights: 1420,
          StatType.wins: 920,
          StatType.losses: 480,
          StatType.winPct: 64.79,
          StatType.championships: 13,
        },
      ),
      WrestlerCard(
        id: '18',
        rank: 18,
        name: 'Sting',
        age: 67,
        weightLbs: 250,
        lossPct: 31.25,
        rarity: CardRarity.icon,
        icon: Icons.nights_stay,
        primaryColor: Color(0xFFB71C1C),
        secondaryColor: Color(0xFF2A0C0C),
        stats: {
          StatType.rank: 18,
          StatType.height: 188,
          StatType.weight: 113,
          StatType.fights: 2400,
          StatType.wins: 1580,
          StatType.losses: 750,
          StatType.winPct: 65.83,
          StatType.championships: 14,
        },
      ),
      WrestlerCard(
        id: '19',
        rank: 19,
        name: 'Edge',
        age: 53,
        weightLbs: 241,
        lossPct: 39.15,
        rarity: CardRarity.icon,
        icon: Icons.electric_bolt,
        primaryColor: Color(0xFF00695C),
        secondaryColor: Color(0xFF06231F),
        stats: {
          StatType.rank: 19,
          StatType.height: 196,
          StatType.weight: 109,
          StatType.fights: 1890,
          StatType.wins: 1120,
          StatType.losses: 740,
          StatType.winPct: 59.26,
          StatType.championships: 11,
        },
      ),
      WrestlerCard(
        id: '20',
        rank: 20,
        name: 'Batista',
        age: 57,
        weightLbs: 290,
        lossPct: 31.52,
        rarity: CardRarity.icon,
        icon: Icons.fitness_center,
        primaryColor: Color(0xFF424242),
        secondaryColor: Color(0xFF161616),
        stats: {
          StatType.rank: 20,
          StatType.height: 198,
          StatType.weight: 132,
          StatType.fights: 920,
          StatType.wins: 610,
          StatType.losses: 290,
          StatType.winPct: 66.3,
          StatType.championships: 6,
        },
      ),
      WrestlerCard(
        id: '21',
        rank: 21,
        name: 'Chris Jericho',
        age: 56,
        weightLbs: 227,
        lossPct: 41.02,
        rarity: CardRarity.icon,
        icon: Icons.auto_awesome,
        primaryColor: Color(0xFF2E7D32),
        secondaryColor: Color(0xFF0D2310),
        stats: {
          StatType.rank: 21,
          StatType.height: 183,
          StatType.weight: 103,
          StatType.fights: 2950,
          StatType.wins: 1680,
          StatType.losses: 1210,
          StatType.winPct: 56.95,
          StatType.championships: 9,
        },
      ),
      WrestlerCard(
        id: '22',
        rank: 22,
        name: 'Rey Mysterio',
        age: 52,
        weightLbs: 175,
        lossPct: 35.11,
        rarity: CardRarity.icon,
        icon: Icons.air,
        primaryColor: Color(0xFF5D4037),
        secondaryColor: Color(0xFF201613),
        stats: {
          StatType.rank: 22,
          StatType.height: 168,
          StatType.weight: 79,
          StatType.fights: 2250,
          StatType.wins: 1420,
          StatType.losses: 790,
          StatType.winPct: 63.11,
          StatType.championships: 4,
        },
      ),
      WrestlerCard(
        id: '23',
        rank: 23,
        name: 'Eddie Guerrero',
        age: 38,
        weightLbs: 220,
        lossPct: 39.29,
        rarity: CardRarity.icon,
        icon: Icons.local_fire_department,
        primaryColor: Color(0xFF0277BD),
        secondaryColor: Color(0xFF072133),
        stats: {
          StatType.rank: 23,
          StatType.height: 173,
          StatType.weight: 100,
          StatType.fights: 1680,
          StatType.wins: 980,
          StatType.losses: 660,
          StatType.winPct: 58.33,
          StatType.championships: 1,
        },
      ),
      WrestlerCard(
        id: '24',
        rank: 24,
        name: 'Randy Savage',
        age: 58,
        weightLbs: 237,
        lossPct: 28.11,
        rarity: CardRarity.icon,
        icon: Icons.stars,
        primaryColor: Color(0xFFC2185B),
        secondaryColor: Color(0xFF2D0718),
        stats: {
          StatType.rank: 24,
          StatType.height: 188,
          StatType.weight: 108,
          StatType.fights: 1850,
          StatType.wins: 1280,
          StatType.losses: 520,
          StatType.winPct: 69.19,
          StatType.championships: 6,
        },
      ),
      WrestlerCard(
        id: '25',
        rank: 25,
        name: 'Bruno Sammartino',
        age: 82,
        weightLbs: 265,
        lossPct: 11.92,
        rarity: CardRarity.icon,
        icon: Icons.emoji_events,
        primaryColor: Color(0xFFD84315),
        secondaryColor: Color(0xFF2D0E05),
        stats: {
          StatType.rank: 25,
          StatType.height: 178,
          StatType.weight: 120,
          StatType.fights: 2600,
          StatType.wins: 2150,
          StatType.losses: 310,
          StatType.winPct: 82.69,
          StatType.championships: 2,
        },
      ),
      WrestlerCard(
        id: '26',
        rank: 26,
        name: 'Andre the Giant',
        age: 46,
        weightLbs: 520,
        lossPct: 15.24,
        rarity: CardRarity.champion,
        icon: Icons.shield,
        primaryColor: Color(0xFF6A1B9A),
        secondaryColor: Color(0xFF1A0728),
        stats: {
          StatType.rank: 26,
          StatType.height: 224,
          StatType.weight: 236,
          StatType.fights: 2100,
          StatType.wins: 1650,
          StatType.losses: 320,
          StatType.winPct: 78.57,
          StatType.championships: 1,
        },
      ),
      WrestlerCard(
        id: '27',
        rank: 27,
        name: 'Ultimate Warrior',
        age: 54,
        weightLbs: 280,
        lossPct: 12.5,
        rarity: CardRarity.champion,
        icon: Icons.whatshot,
        primaryColor: Color(0xFF00838F),
        secondaryColor: Color(0xFF06252B),
        stats: {
          StatType.rank: 27,
          StatType.height: 188,
          StatType.weight: 127,
          StatType.fights: 720,
          StatType.wins: 615,
          StatType.losses: 90,
          StatType.winPct: 85.42,
          StatType.championships: 1,
        },
      ),
      WrestlerCard(
        id: '28',
        rank: 28,
        name: 'Goldberg',
        age: 60,
        weightLbs: 285,
        lossPct: 11.84,
        rarity: CardRarity.champion,
        icon: Icons.flash_on,
        primaryColor: Color(0xFFAD1457),
        secondaryColor: Color(0xFF280617),
        stats: {
          StatType.rank: 28,
          StatType.height: 193,
          StatType.weight: 129,
          StatType.fights: 380,
          StatType.wins: 330,
          StatType.losses: 45,
          StatType.winPct: 86.84,
          StatType.championships: 4,
        },
      ),
      WrestlerCard(
        id: '29',
        rank: 29,
        name: 'Mick Foley',
        age: 61,
        weightLbs: 287,
        lossPct: 44.74,
        rarity: CardRarity.champion,
        icon: Icons.sports_mma,
        primaryColor: Color(0xFFEF6C00),
        secondaryColor: Color(0xFF2D1600),
        stats: {
          StatType.rank: 29,
          StatType.height: 188,
          StatType.weight: 130,
          StatType.fights: 1520,
          StatType.wins: 810,
          StatType.losses: 680,
          StatType.winPct: 53.29,
          StatType.championships: 3,
        },
      ),
      WrestlerCard(
        id: '30',
        rank: 30,
        name: 'Kane',
        age: 59,
        weightLbs: 323,
        lossPct: 41.4,
        rarity: CardRarity.champion,
        icon: Icons.local_fire_department,
        primaryColor: Color(0xFF283593),
        secondaryColor: Color(0xFF0C102E),
        stats: {
          StatType.rank: 30,
          StatType.height: 213,
          StatType.weight: 147,
          StatType.fights: 2850,
          StatType.wins: 1620,
          StatType.losses: 1180,
          StatType.winPct: 56.84,
          StatType.championships: 3,
        },
      ),
      WrestlerCard(
        id: '31',
        rank: 31,
        name: 'Big Show',
        age: 54,
        weightLbs: 383,
        lossPct: 40.0,
        rarity: CardRarity.champion,
        icon: Icons.shield,
        primaryColor: Color(0xFF4A148C),
        secondaryColor: Color(0xFF1A0E2E),
        stats: {
          StatType.rank: 31,
          StatType.height: 213,
          StatType.weight: 174,
          StatType.fights: 2150,
          StatType.wins: 1240,
          StatType.losses: 860,
          StatType.winPct: 57.67,
          StatType.championships: 7,
        },
      ),
      WrestlerCard(
        id: '32',
        rank: 32,
        name: 'Daniel Bryan',
        age: 45,
        weightLbs: 210,
        lossPct: 33.84,
        rarity: CardRarity.champion,
        icon: Icons.psychology,
        primaryColor: Color(0xFF1565C0),
        secondaryColor: Color(0xFF0B1F3A),
        stats: {
          StatType.rank: 32,
          StatType.height: 178,
          StatType.weight: 95,
          StatType.fights: 1980,
          StatType.wins: 1280,
          StatType.losses: 670,
          StatType.winPct: 64.65,
          StatType.championships: 7,
        },
      ),
      WrestlerCard(
        id: '33',
        rank: 33,
        name: 'Kenny Omega',
        age: 43,
        weightLbs: 222,
        lossPct: 29.05,
        rarity: CardRarity.champion,
        icon: Icons.flare,
        primaryColor: Color(0xFFB71C1C),
        secondaryColor: Color(0xFF2A0C0C),
        stats: {
          StatType.rank: 33,
          StatType.height: 183,
          StatType.weight: 101,
          StatType.fights: 1480,
          StatType.wins: 1020,
          StatType.losses: 430,
          StatType.winPct: 68.92,
          StatType.championships: 5,
        },
      ),
      WrestlerCard(
        id: '34',
        rank: 34,
        name: 'Kazuchika Okada',
        age: 39,
        weightLbs: 236,
        lossPct: 26.29,
        rarity: CardRarity.champion,
        icon: Icons.diamond,
        primaryColor: Color(0xFF00695C),
        secondaryColor: Color(0xFF06231F),
        stats: {
          StatType.rank: 34,
          StatType.height: 191,
          StatType.weight: 107,
          StatType.fights: 1750,
          StatType.wins: 1260,
          StatType.losses: 460,
          StatType.winPct: 72.0,
          StatType.championships: 7,
        },
      ),
      WrestlerCard(
        id: '35',
        rank: 35,
        name: 'Will Ospreay',
        age: 33,
        weightLbs: 212,
        lossPct: 28.79,
        rarity: CardRarity.champion,
        icon: Icons.rocket_launch,
        primaryColor: Color(0xFF424242),
        secondaryColor: Color(0xFF161616),
        stats: {
          StatType.rank: 35,
          StatType.height: 185,
          StatType.weight: 96,
          StatType.fights: 1320,
          StatType.wins: 910,
          StatType.losses: 380,
          StatType.winPct: 68.94,
          StatType.championships: 4,
        },
      ),
      WrestlerCard(
        id: '36',
        rank: 36,
        name: 'Gunther',
        age: 39,
        weightLbs: 297,
        lossPct: 22.27,
        rarity: CardRarity.champion,
        icon: Icons.gavel,
        primaryColor: Color(0xFF2E7D32),
        secondaryColor: Color(0xFF0D2310),
        stats: {
          StatType.rank: 36,
          StatType.height: 193,
          StatType.weight: 135,
          StatType.fights: 1280,
          StatType.wins: 980,
          StatType.losses: 285,
          StatType.winPct: 76.56,
          StatType.championships: 3,
        },
      ),
      WrestlerCard(
        id: '37',
        rank: 37,
        name: 'Drew McIntyre',
        age: 41,
        weightLbs: 275,
        lossPct: 37.79,
        rarity: CardRarity.champion,
        icon: Icons.flash_on,
        primaryColor: Color(0xFF5D4037),
        secondaryColor: Color(0xFF201613),
        stats: {
          StatType.rank: 37,
          StatType.height: 196,
          StatType.weight: 125,
          StatType.fights: 1720,
          StatType.wins: 1040,
          StatType.losses: 650,
          StatType.winPct: 60.47,
          StatType.championships: 3,
        },
      ),
      WrestlerCard(
        id: '38',
        rank: 38,
        name: 'Sheamus',
        age: 48,
        weightLbs: 267,
        lossPct: 36.28,
        rarity: CardRarity.champion,
        icon: Icons.anchor,
        primaryColor: Color(0xFF0277BD),
        secondaryColor: Color(0xFF072133),
        stats: {
          StatType.rank: 38,
          StatType.height: 193,
          StatType.weight: 121,
          StatType.fights: 2150,
          StatType.wins: 1340,
          StatType.losses: 780,
          StatType.winPct: 62.33,
          StatType.championships: 4,
        },
      ),
      WrestlerCard(
        id: '39',
        rank: 39,
        name: 'Bobby Lashley',
        age: 50,
        weightLbs: 273,
        lossPct: 30.37,
        rarity: CardRarity.champion,
        icon: Icons.fitness_center,
        primaryColor: Color(0xFFC2185B),
        secondaryColor: Color(0xFF2D0718),
        stats: {
          StatType.rank: 39,
          StatType.height: 191,
          StatType.weight: 124,
          StatType.fights: 1350,
          StatType.wins: 920,
          StatType.losses: 410,
          StatType.winPct: 68.15,
          StatType.championships: 8,
        },
      ),
      WrestlerCard(
        id: '40',
        rank: 40,
        name: 'Jon Moxley',
        age: 41,
        weightLbs: 234,
        lossPct: 34.39,
        rarity: CardRarity.champion,
        icon: Icons.sports_mma,
        primaryColor: Color(0xFFD84315),
        secondaryColor: Color(0xFF2D0E05),
        stats: {
          StatType.rank: 40,
          StatType.height: 193,
          StatType.weight: 106,
          StatType.fights: 1890,
          StatType.wins: 1210,
          StatType.losses: 650,
          StatType.winPct: 64.02,
          StatType.championships: 6,
        },
      ),
      WrestlerCard(
        id: '41',
        rank: 41,
        name: 'MJF',
        age: 30,
        weightLbs: 216,
        lossPct: 28.1,
        rarity: CardRarity.contender,
        icon: Icons.diamond,
        primaryColor: Color(0xFF6A1B9A),
        secondaryColor: Color(0xFF1A0728),
        stats: {
          StatType.rank: 41,
          StatType.height: 180,
          StatType.weight: 98,
          StatType.fights: 420,
          StatType.wins: 295,
          StatType.losses: 118,
          StatType.winPct: 70.24,
          StatType.championships: 4,
        },
      ),
      WrestlerCard(
        id: '42',
        rank: 42,
        name: 'Jeff Hardy',
        age: 49,
        weightLbs: 225,
        lossPct: 39.51,
        rarity: CardRarity.contender,
        icon: Icons.rocket_launch,
        primaryColor: Color(0xFF00838F),
        secondaryColor: Color(0xFF06252B),
        stats: {
          StatType.rank: 42,
          StatType.height: 185,
          StatType.weight: 102,
          StatType.fights: 2050,
          StatType.wins: 1210,
          StatType.losses: 810,
          StatType.winPct: 59.02,
          StatType.championships: 6,
        },
      ),
      WrestlerCard(
        id: '43',
        rank: 43,
        name: 'Christian Cage',
        age: 53,
        weightLbs: 227,
        lossPct: 38.68,
        rarity: CardRarity.contender,
        icon: Icons.star,
        primaryColor: Color(0xFFAD1457),
        secondaryColor: Color(0xFF280617),
        stats: {
          StatType.rank: 43,
          StatType.height: 188,
          StatType.weight: 103,
          StatType.fights: 2120,
          StatType.wins: 1260,
          StatType.losses: 820,
          StatType.winPct: 59.43,
          StatType.championships: 7,
        },
      ),
      WrestlerCard(
        id: '44',
        rank: 44,
        name: 'Booker T',
        age: 61,
        weightLbs: 256,
        lossPct: 39.56,
        rarity: CardRarity.contender,
        icon: Icons.workspace_premium,
        primaryColor: Color(0xFFEF6C00),
        secondaryColor: Color(0xFF2D1600),
        stats: {
          StatType.rank: 44,
          StatType.height: 191,
          StatType.weight: 116,
          StatType.fights: 2250,
          StatType.wins: 1320,
          StatType.losses: 890,
          StatType.winPct: 58.67,
          StatType.championships: 6,
        },
      ),
      WrestlerCard(
        id: '45',
        rank: 45,
        name: 'Kevin Nash',
        age: 67,
        weightLbs: 328,
        lossPct: 36.16,
        rarity: CardRarity.contender,
        icon: Icons.height,
        primaryColor: Color(0xFF283593),
        secondaryColor: Color(0xFF0C102E),
        stats: {
          StatType.rank: 45,
          StatType.height: 208,
          StatType.weight: 149,
          StatType.fights: 1120,
          StatType.wins: 690,
          StatType.losses: 405,
          StatType.winPct: 61.61,
          StatType.championships: 6,
        },
      ),
      WrestlerCard(
        id: '46',
        rank: 46,
        name: 'Yokozuna',
        age: 34,
        weightLbs: 589,
        lossPct: 30.81,
        rarity: CardRarity.contender,
        icon: Icons.shield,
        primaryColor: Color(0xFF4A148C),
        secondaryColor: Color(0xFF1A0E2E),
        stats: {
          StatType.rank: 46,
          StatType.height: 193,
          StatType.weight: 267,
          StatType.fights: 860,
          StatType.wins: 580,
          StatType.losses: 265,
          StatType.winPct: 67.44,
          StatType.championships: 2,
        },
      ),
      WrestlerCard(
        id: '47',
        rank: 47,
        name: 'Rob Van Dam',
        age: 56,
        weightLbs: 237,
        lossPct: 33.42,
        rarity: CardRarity.contender,
        icon: Icons.air,
        primaryColor: Color(0xFF1565C0),
        secondaryColor: Color(0xFF0B1F3A),
        stats: {
          StatType.rank: 47,
          StatType.height: 183,
          StatType.weight: 107,
          StatType.fights: 2020,
          StatType.wins: 1310,
          StatType.losses: 675,
          StatType.winPct: 64.85,
          StatType.championships: 3,
        },
      ),
      WrestlerCard(
        id: '48',
        rank: 48,
        name: 'Charlotte Flair',
        age: 40,
        weightLbs: 143,
        lossPct: 32.63,
        rarity: CardRarity.contender,
        icon: Icons.diamond,
        primaryColor: Color(0xFFB71C1C),
        secondaryColor: Color(0xFF2A0C0C),
        stats: {
          StatType.rank: 48,
          StatType.height: 178,
          StatType.weight: 65,
          StatType.fights: 1180,
          StatType.wins: 780,
          StatType.losses: 385,
          StatType.winPct: 66.1,
          StatType.championships: 14,
        },
      ),
      WrestlerCard(
        id: '49',
        rank: 49,
        name: 'Becky Lynch',
        age: 39,
        weightLbs: 135,
        lossPct: 37.6,
        rarity: CardRarity.contender,
        icon: Icons.local_fire_department,
        primaryColor: Color(0xFF00695C),
        secondaryColor: Color(0xFF06231F),
        stats: {
          StatType.rank: 49,
          StatType.height: 168,
          StatType.weight: 61,
          StatType.fights: 1250,
          StatType.wins: 760,
          StatType.losses: 470,
          StatType.winPct: 60.8,
          StatType.championships: 7,
        },
      ),
      WrestlerCard(
        id: '50',
        rank: 50,
        name: 'Rhea Ripley',
        age: 30,
        weightLbs: 170,
        lossPct: 32.05,
        rarity: CardRarity.contender,
        icon: Icons.nights_stay,
        primaryColor: Color(0xFF424242),
        secondaryColor: Color(0xFF161616),
        stats: {
          StatType.rank: 50,
          StatType.height: 170,
          StatType.weight: 77,
          StatType.fights: 780,
          StatType.wins: 520,
          StatType.losses: 250,
          StatType.winPct: 66.67,
          StatType.championships: 4,
        },
      ),
    ];
  }

  /// Backward-compatible alias for the original deck method.
  static List<WrestlerCard> getSampleDeck() => getFullDeck();
}

class SessionStats extends ChangeNotifier {
  static const _kWins = 'stats_wins';
  static const _kLosses = 'stats_losses';
  static const _kDraws = 'stats_draws';
  static const _kCurrentStreak = 'stats_current_streak';
  static const _kBestStreak = 'stats_best_streak';
  static const _kRoundsWon = 'stats_rounds_won';
  static const _kRoundsLost = 'stats_rounds_lost';
  static const _kRoundsTied = 'stats_rounds_tied';
  static const _kCurrentRoundStreak = 'stats_current_round_streak';
  static const _kBestRoundStreak = 'stats_best_round_streak';

  int wins = 0;
  int losses = 0;
  int draws = 0;
  int currentStreak = 0;
  int bestStreak = 0;

  int roundsWon = 0;
  int roundsLost = 0;
  int roundsTied = 0;
  int currentRoundStreak = 0;
  int bestRoundStreak = 0;

  bool isLoaded = false;

  int get matchesPlayed => wins + losses + draws;
  int get roundsPlayed => roundsWon + roundsLost + roundsTied;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      wins = prefs.getInt(_kWins) ?? 0;
      losses = prefs.getInt(_kLosses) ?? 0;
      draws = prefs.getInt(_kDraws) ?? 0;
      currentStreak = prefs.getInt(_kCurrentStreak) ?? 0;
      bestStreak = prefs.getInt(_kBestStreak) ?? 0;

      roundsWon = prefs.getInt(_kRoundsWon) ?? 0;
      roundsLost = prefs.getInt(_kRoundsLost) ?? 0;
      roundsTied = prefs.getInt(_kRoundsTied) ?? 0;
      currentRoundStreak = prefs.getInt(_kCurrentRoundStreak) ?? 0;
      bestRoundStreak = prefs.getInt(_kBestRoundStreak) ?? 0;
    } catch (_) {
      // Keep in-memory defaults if device storage is unavailable.
    } finally {
      isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kWins, wins);
      await prefs.setInt(_kLosses, losses);
      await prefs.setInt(_kDraws, draws);
      await prefs.setInt(_kCurrentStreak, currentStreak);
      await prefs.setInt(_kBestStreak, bestStreak);

      await prefs.setInt(_kRoundsWon, roundsWon);
      await prefs.setInt(_kRoundsLost, roundsLost);
      await prefs.setInt(_kRoundsTied, roundsTied);
      await prefs.setInt(_kCurrentRoundStreak, currentRoundStreak);
      await prefs.setInt(_kBestRoundStreak, bestRoundStreak);
    } catch (_) {
      // Keep stats active in memory if persistence fails.
    }
  }

  void recordRoundWin() {
    roundsWon++;
    currentRoundStreak++;
    if (currentRoundStreak > bestRoundStreak) {
      bestRoundStreak = currentRoundStreak;
    }
    notifyListeners();
    _save();
  }

  void recordRoundLoss() {
    roundsLost++;
    currentRoundStreak = 0;
    notifyListeners();
    _save();
  }

  void recordRoundTie() {
    roundsTied++;
    notifyListeners();
    _save();
  }

  void recordWin() {
    wins++;
    currentStreak++;
    if (currentStreak > bestStreak) {
      bestStreak = currentStreak;
    }
    notifyListeners();
    _save();
  }

  void recordLoss() {
    losses++;
    currentStreak = 0;
    notifyListeners();
    _save();
  }

  void recordDraw() {
    draws++;
    notifyListeners();
    _save();
  }

  Future<void> reset() async {
    wins = 0;
    losses = 0;
    draws = 0;
    currentStreak = 0;
    bestStreak = 0;
    roundsWon = 0;
    roundsLost = 0;
    roundsTied = 0;
    currentRoundStreak = 0;
    bestRoundStreak = 0;
    notifyListeners();
    await _save();
  }
}
