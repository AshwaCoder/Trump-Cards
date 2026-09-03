enum StatType {
  height('Height', 'cm', false),
  weight('Weight', 'kg', false),
  matchesWon('Matches Won', 'wins', false),
  matchesLost('Matches Lost', 'losses', true), // Lower is better
  winRatio('Win Ratio', '%', false),
  worldTitles('World Titles', '', false),
  finisherImpact('Impact Rating', '/100', false),
  brawlRating('Brawl Rating', '/100', false);

  final String label;
  final String unit;
  final bool lowerWins;
  const StatType(this.label, this.unit, this.lowerWins);
}

class WrestlerCard {
  final String id;
  final String name;
  final String alias;
  final String signatureMove;
  final String imagePath;
  final Map<StatType, double> stats;

  WrestlerCard({
    required this.id,
    required this.name,
    required this.alias,
    required this.signatureMove,
    required this.imagePath,
    required this.stats,
  });

  static List<WrestlerCard> getSampleDeck() {
    return [
      WrestlerCard(
        id: '1',
        name: 'The Gravedigger',
        alias: 'Phenom of the Ring',
        signatureMove: 'Tombstone Slam',
        imagePath: 'assets/characters/gravedigger.png',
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
        imagePath: 'assets/characters/franchise.png',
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
        imagePath: 'assets/characters/beast.png',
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
        imagePath: 'assets/characters/mystic.png',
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
    ];
  }
}
