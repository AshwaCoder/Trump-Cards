import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:trump_cards_clash/models/card_model.dart';
import 'package:trump_cards_clash/widgets/clash_overlay.dart';
import 'package:trump_cards_clash/widgets/wrestler_card_view.dart';

class GameArenaScreen extends StatefulWidget {
  final DeckSize deckSize;
  final Difficulty difficulty;
  final SessionStats sessionStats;

  const GameArenaScreen({
    super.key,
    required this.deckSize,
    required this.difficulty,
    required this.sessionStats,
  });

  @override
  State<GameArenaScreen> createState() => _GameArenaScreenState();
}

class _GameArenaScreenState extends State<GameArenaScreen> {
  final Random _random = Random();

  List<WrestlerCard> playerDeck = [];
  List<WrestlerCard> cpuDeck = [];
  List<WrestlerCard> pot = [];

  bool isPlayerTurn = true;
  bool isResolving = false;
  bool isGameOver = false;
  bool isDraw = false;
  ClashResult? pendingClash;

  int roundCount = 0;
  int roundsWon = 0;
  int roundsLost = 0;
  int currentStreak = 0;
  int longestStreak = 0;
  bool _matchRecorded = false;
  String message = 'Your turn! Tap a stat to challenge.';

  @override
  void initState() {
    super.initState();
    _dealCards();
  }

  void _dealCards() {
    final fullDeck = List<WrestlerCard>.from(WrestlerCard.getFullDeck())..shuffle(_random);
    final selected = fullDeck.take(widget.deckSize.count).toList();
    final half = selected.length ~/ 2;

    setState(() {
      playerDeck = selected.sublist(0, half);
      cpuDeck = selected.sublist(half);
      pot.clear();
      isPlayerTurn = true;
      isResolving = false;
      isGameOver = false;
      isDraw = false;
      pendingClash = null;
      roundCount = 0;
      roundsWon = 0;
      roundsLost = 0;
      currentStreak = 0;
      longestStreak = 0;
      _matchRecorded = false;
      message = 'Your turn! Tap a stat to challenge.';
    });
  }

  void _onPlayerPickStat(StatType stat) {
    if (!isPlayerTurn || isResolving || isGameOver || pendingClash != null) return;
    if (playerDeck.isEmpty || cpuDeck.isEmpty) return;

    HapticFeedback.lightImpact();
    _resolveRound(stat, pickedByPlayer: true);
  }

  void _resolveRound(StatType stat, {required bool pickedByPlayer}) {
    final pCard = playerDeck.first;
    final cCard = cpuDeck.first;

    final pVal = pCard.valueFor(stat);
    final cVal = cCard.valueFor(stat);

    final ClashOutcome outcome;
    if (pVal == cVal) {
      outcome = ClashOutcome.tie;
    } else if (stat.lowerWins ? pVal < cVal : pVal > cVal) {
      outcome = ClashOutcome.playerWin;
    } else {
      outcome = ClashOutcome.cpuWin;
    }

    if (outcome == ClashOutcome.playerWin) {
      HapticFeedback.mediumImpact();
    }

    setState(() {
      isResolving = true;
      pendingClash = ClashResult(
        playerCard: pCard,
        cpuCard: cCard,
        stat: stat,
        outcome: outcome,
        pickedByPlayer: pickedByPlayer,
        potAfterRound: outcome == ClashOutcome.tie ? pot.length + 2 : 0,
      );
    });
  }

  void _advanceAfterClash() {
    final clash = pendingClash;
    if (clash == null) return;

    setState(() {
      pendingClash = null;
      playerDeck.removeAt(0);
      cpuDeck.removeAt(0);
      roundCount++;

      switch (clash.outcome) {
        case ClashOutcome.tie:
          pot.addAll([clash.playerCard, clash.cpuCard]);
          widget.sessionStats.recordRoundTie();
          message = isPlayerTurn
              ? 'Tie on ${clash.stat.label}! Pot: ${pot.length} — pick a stat.'
              : 'Tie on ${clash.stat.label}! Pot: ${pot.length} — tap Next Clash.';
          break;
        case ClashOutcome.playerWin:
          playerDeck.addAll([clash.playerCard, clash.cpuCard, ...pot]);
          pot.clear();
          isPlayerTurn = true;
          roundsWon++;
          currentStreak++;
          if (currentStreak > longestStreak) longestStreak = currentStreak;
          widget.sessionStats.recordRoundWin();
          message = 'You won! Your turn — pick a stat.';
          break;
        case ClashOutcome.cpuWin:
          cpuDeck.addAll([clash.playerCard, clash.cpuCard, ...pot]);
          pot.clear();
          isPlayerTurn = false;
          roundsLost++;
          currentStreak = 0;
          widget.sessionStats.recordRoundLoss();
          message = 'CPU\'s turn — tap Next Clash when ready.';
          break;
      }

      isResolving = false;
    });

    _checkGameOver();
  }

  StatType _chooseCpuStat(WrestlerCard cpuCard) {
    final stats = List<StatType>.from(StatType.values);
    stats.sort((a, b) => cpuCard.normalizedFor(b).compareTo(cpuCard.normalizedFor(a)));

    switch (widget.difficulty) {
      case Difficulty.rookie:
        // Often makes a random pick instead of its strongest stat
        if (_random.nextDouble() < 0.5) {
          return stats[_random.nextInt(stats.length)];
        }
        return stats[_random.nextInt(min(3, stats.length))];
      case Difficulty.pro:
        // Picks best or second-best normalized stat
        if (_random.nextDouble() < 0.25 && stats.length > 1) {
          return stats[1];
        }
        return stats.first;
      case Difficulty.legend:
        // Always chooses its highest normalized stat
        return stats.first;
    }
  }

  void _onTriggerCpuTurn() {
    if (isPlayerTurn || isResolving || isGameOver || pendingClash != null) return;
    if (cpuDeck.isEmpty || playerDeck.isEmpty) return;

    HapticFeedback.lightImpact();
    final bestStat = _chooseCpuStat(cpuDeck.first);
    _resolveRound(bestStat, pickedByPlayer: false);
  }

  bool _checkGameOver() {
    if (_matchRecorded) return true;
    if (playerDeck.isEmpty && cpuDeck.isEmpty) {
      _matchRecorded = true;
      widget.sessionStats.recordDraw();
      setState(() {
        isGameOver = true;
        isDraw = true;
        message = 'Unbelievable draw! Both decks emptied on a tie.';
      });
      return true;
    } else if (playerDeck.isEmpty) {
      _matchRecorded = true;
      widget.sessionStats.recordLoss();
      setState(() {
        isGameOver = true;
        isDraw = false;
        message = 'Defeat! The CPU captured the entire deck.';
      });
      return true;
    } else if (cpuDeck.isEmpty) {
      _matchRecorded = true;
      widget.sessionStats.recordWin();
      setState(() {
        isGameOver = true;
        isDraw = false;
        message = 'Champion! You captured the entire deck!';
      });
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (isGameOver) {
      return _buildGameOverScreen();
    }

    final currentCard = playerDeck.first;
    final totalCards = max(1, playerDeck.length + cpuDeck.length + pot.length);
    final playerShare = playerDeck.length / totalCards;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'WWF TRUMP CARDS',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 0.8),
            ),
            Text(
              '${widget.deckSize.label} • ${widget.difficulty.label} • Round ${roundCount + 1}',
              style: const TextStyle(fontSize: 10.5, color: Colors.white60),
            ),
          ],
        ),
        actions: [
          if (pot.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.amber),
              ),
              child: Text(
                'POT ${pot.length}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  color: Colors.amber,
                ),
              ),
            ),
          IconButton(
            onPressed: _dealCards,
            icon: const Icon(Icons.refresh, color: Colors.white70),
            tooltip: 'Restart Match',
          ),
        ],
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Deck balance bar & counts
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _DeckBadge(
                            icon: Icons.person,
                            label: 'YOU',
                            count: playerDeck.length,
                            color: const Color(0xFF00E676),
                          ),
                          if (currentStreak >= 2)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.orange.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: Colors.orangeAccent),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.local_fire_department,
                                      size: 13, color: Colors.orangeAccent),
                                  const SizedBox(width: 3),
                                  Text(
                                    '$currentStreak STREAK',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.orangeAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          _DeckBadge(
                            icon: Icons.smart_toy,
                            label: 'CPU',
                            count: cpuDeck.length,
                            color: const Color(0xFFFF5252),
                            alignEnd: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: playerShare.clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: const Color(0xFFFF5252).withValues(alpha: 0.5),
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00E676)),
                        ),
                      ),
                    ],
                  ),
                ),

                // Turn status banner
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                  decoration: BoxDecoration(
                    color: isPlayerTurn
                        ? const Color(0xFF00E676).withValues(alpha: 0.14)
                        : const Color(0xFFFF5252).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isPlayerTurn
                          ? const Color(0xFF00E676).withValues(alpha: 0.5)
                          : const Color(0xFFFF5252).withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!isPlayerTurn && pendingClash == null) ...[
                        const Icon(
                          Icons.smart_toy,
                          size: 16,
                          color: Color(0xFFFF8A80),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          message,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: isPlayerTurn
                                ? const Color(0xFF69F0AE)
                                : const Color(0xFFFF8A80),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Active player card
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      6,
                      16,
                      !isPlayerTurn && pendingClash == null ? 6 : 12,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      child: WrestlerCardView(
                        key: ValueKey('${currentCard.id}-$roundCount'),
                        card: currentCard,
                        interactive: isPlayerTurn && !isResolving && pendingClash == null,
                        onStatTap: _onPlayerPickStat,
                      ),
                    ),
                  ),
                ),

                // Manual trigger for CPU turn
                if (!isPlayerTurn && pendingClash == null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _onTriggerCpuTurn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF5252),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 4,
                        ),
                        icon: const Icon(Icons.arrow_forward, size: 20),
                        label: const Text(
                          'NEXT CLASH',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Head-to-head clash reveal overlay
          if (pendingClash != null)
            ClashOverlay(
              key: ValueKey(
                '${pendingClash!.playerCard.id}-${pendingClash!.cpuCard.id}-$roundCount',
              ),
              result: pendingClash!,
              onContinue: _advanceAfterClash,
            ),
        ],
      ),
    );
  }

  Widget _buildGameOverScreen() {
    final playerWon = !isDraw && cpuDeck.isEmpty;
    final accent = isDraw
        ? Colors.amber
        : (playerWon ? const Color(0xFF00E676) : const Color(0xFFFF5252));
    final title = isDraw ? 'DRAW MATCH' : (playerWon ? 'VICTORY!' : 'DEFEAT');
    final icon = isDraw
        ? Icons.handshake
        : (playerWon ? Icons.emoji_events : Icons.smart_toy);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF141622),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: accent, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.28),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withValues(alpha: 0.16),
                      border: Border.all(color: accent, width: 2),
                    ),
                    child: Icon(icon, size: 42, color: accent),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D0F16),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _ResultStat(label: 'ROUNDS', value: '$roundCount'),
                            _ResultStat(label: 'WON', value: '$roundsWon'),
                            _ResultStat(label: 'LOST', value: '$roundsLost'),
                            _ResultStat(label: 'STREAK', value: '$longestStreak'),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(height: 1, color: Colors.white10),
                        ),
                        Text(
                          'Overall: ${widget.sessionStats.wins}W • ${widget.sessionStats.losses}L • Match Streak ${widget.sessionStats.currentStreak} (Best ${widget.sessionStats.bestStreak})',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _dealCards,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFB300),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.replay),
                      label: const Text(
                        'REMATCH',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white70,
                        side: const BorderSide(color: Colors.white24),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.home),
                      label: const Text(
                        'BACK TO MENU',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeckBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color color;
  final bool alignEnd;

  const _DeckBadge({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    final children = [
      Icon(icon, size: 15, color: color),
      const SizedBox(width: 5),
      Text(
        '$label: $count',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    ];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: alignEnd ? children.reversed.toList() : children,
    );
  }
}

class _ResultStat extends StatelessWidget {
  final String label;
  final String value;

  const _ResultStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Colors.amber,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: Colors.white54,
            letterSpacing: 0.7,
          ),
        ),
      ],
    );
  }
}
