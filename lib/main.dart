import 'package:flutter/material.dart';
import 'package:trump_cards_clash/models/card_model.dart';

void main() => runApp(const TrumpCardGameApp());

class TrumpCardGameApp extends StatelessWidget {
  const TrumpCardGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F0F14),
      ),
      home: const GameArenaScreen(),
    );
  }
}

class GameArenaScreen extends StatefulWidget {
  const GameArenaScreen({super.key});

  @override
  State<GameArenaScreen> createState() => _GameArenaScreenState();
}

class _GameArenaScreenState extends State<GameArenaScreen> {
  List<WrestlerCard> playerDeck = [];
  List<WrestlerCard> cpuDeck = [];
  List<WrestlerCard> pot = [];

  bool isPlayerTurn = true;
  bool isResolving = false;
  String message = "Your turn! Tap a stat to attack.";

  @override
  void initState() {
    super.initState();
    _dealCards();
  }

  void _dealCards() {
    List<WrestlerCard> deck = List.from(WrestlerCard.getSampleDeck())..shuffle();
    int half = (deck.length / 2).floor();
    setState(() {
      playerDeck = deck.sublist(0, half);
      cpuDeck = deck.sublist(half);
      pot.clear();
      isPlayerTurn = true;
      isResolving = false;
      message = "Your turn! Pick a trait.";
    });
  }

  void _playRound(StatType stat) async {
    if (isResolving || playerDeck.isEmpty || cpuDeck.isEmpty) return;

    setState(() => isResolving = true);

    WrestlerCard pCard = playerDeck.first;
    WrestlerCard cCard = cpuDeck.first;

    double pVal = pCard.stats[stat]!;
    double cVal = cCard.stats[stat]!;

    bool playerWon;
    bool isTie = (pVal == cVal);

    if (isTie) {
      pot.addAll([pCard, cCard]);
      playerDeck.removeAt(0);
      cpuDeck.removeAt(0);
      setState(() {
        message = "Clash! Both tied on ${stat.label}. Pot has ${pot.length} cards!";
        isResolving = false;
      });
      if (!_checkGameOver() && !isPlayerTurn) {
        _executeCpuTurn();
      }
      return;
    }

    if (stat.lowerWins) {
      playerWon = pVal < cVal;
    } else {
      playerWon = pVal > cVal;
    }

    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;

    setState(() {
      playerDeck.removeAt(0);
      cpuDeck.removeAt(0);

      List<WrestlerCard> winnings = [pCard, cCard, ...pot];
      pot.clear();

      if (playerWon) {
        playerDeck.addAll(winnings);
        isPlayerTurn = true;
        message = "You won! ${pCard.name} beats ${cCard.name} on ${stat.label}.";
      } else {
        cpuDeck.addAll(winnings);
        isPlayerTurn = false;
        message = "CPU won! ${cCard.name} beats ${pCard.name} on ${stat.label}.";
      }
      isResolving = false;
    });

    if (!_checkGameOver() && !isPlayerTurn) {
      _executeCpuTurn();
    }
  }

  void _executeCpuTurn() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted || cpuDeck.isEmpty) return;

    WrestlerCard cpuCard = cpuDeck.first;
    // Simple AI: pick its highest relative stat
    StatType bestStat = StatType.values.first;
    double maxVal = -1;

    for (var entry in cpuCard.stats.entries) {
      double value = entry.value;
      if (entry.key.lowerWins) value = 1000 - value; // weight inverse
      if (value > maxVal) {
        maxVal = value;
        bestStat = entry.key;
      }
    }
    _playRound(bestStat);
  }

  bool _checkGameOver() {
    if (playerDeck.isEmpty) {
      setState(() => message = "Game Over! You were eliminated.");
      return true;
    } else if (cpuDeck.isEmpty) {
      setState(() => message = "Victory! You captured the full deck!");
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (playerDeck.isEmpty || cpuDeck.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, color: Colors.amber),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _dealCards, child: const Text("Rematch")),
            ],
          ),
        ),
      );
    }

    final currentCard = playerDeck.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text("SLAM TRUMPS", style: TextStyle(fontWeight: FontWeight.w900)),
        backgroundColor: const Color(0xFF1E1E26),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                "POT: ${pot.length}",
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent),
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          // Opponent Deck Tracker
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("CPU Deck: ${cpuDeck.length} cards", style: const TextStyle(color: Colors.white70)),
                Text("Your Deck: ${playerDeck.length} cards", style: const TextStyle(color: Colors.greenAccent)),
              ],
            ),
          ),
          
          // Match Status Banner
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: isPlayerTurn
                ? Colors.green.withValues(alpha: 0.2)
                : Colors.red.withValues(alpha: 0.2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Top Player Card Visual
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFF2B2B36), Color(0xFF1A1A22)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                border: Border.all(color: Colors.amber.shade700, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Card Header
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        Text(currentCard.name.toUpperCase(),
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.amber)),
                        Text(currentCard.alias, style: const TextStyle(fontSize: 12, color: Colors.white54)),
                      ],
                    ),
                  ),

                  // Stat Options List
                  Expanded(
                    child: ListView(
                      children: StatType.values.map((stat) {
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF13131A),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListTile(
                            dense: true,
                            enabled: isPlayerTurn && !isResolving,
                            title: Text(
                              stat.label + (stat.lowerWins ? " (LOW)" : ""),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                            trailing: Text(
                              "${currentCard.stats[stat]!.toStringAsFixed(0)} ${stat.unit}",
                              style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold),
                            ),
                            onTap: () => _playRound(stat),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  
                  // Footer Finisher
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text("Finisher: ${currentCard.signatureMove}",
                        style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.white60)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
