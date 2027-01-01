import 'package:flutter/material.dart';
import 'package:trump_cards_clash/models/card_model.dart';
import 'package:trump_cards_clash/screens/game_screen.dart';
import 'package:trump_cards_clash/screens/roster_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SessionStats _sessionStats = SessionStats();
  DeckSize _selectedDeckSize = DeckSize.standard;
  Difficulty _selectedDifficulty = Difficulty.pro;

  @override
  void initState() {
    super.initState();
    _sessionStats.load();
  }

  @override
  void dispose() {
    _sessionStats.dispose();
    super.dispose();
  }

  void _startGame() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameArenaScreen(
          deckSize: _selectedDeckSize,
          difficulty: _selectedDifficulty,
          sessionStats: _sessionStats,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _confirmResetStats() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF141622),
        title: const Text('Reset Stats?'),
        content: const Text(
          'This will clear your saved match and round wins, losses, and streaks.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset', style: TextStyle(color: Color(0xFFFF5252))),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _sessionStats.reset();
    }
  }

  void _openRoster() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RosterScreen()),
    );
  }

  void _showRules() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141622),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.help_outline, color: Colors.amber),
                  const SizedBox(width: 8),
                  const Text(
                    'HOW TO PLAY',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      color: Colors.amber,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white60),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const _RuleLine(
                number: '1',
                text: 'Each player receives half of the shuffled wrestler deck.',
              ),
              const _RuleLine(
                number: '2',
                text: 'On your turn, tap your strongest stat to challenge the CPU.',
              ),
              const _RuleLine(
                number: '3',
                text: 'Higher value wins every stat — except Rank and Losses (marked LOW), where the lower value wins.',
              ),
              const _RuleLine(
                number: '4',
                text: 'If both stats tie, both cards move to the POT and the next winner takes it all.',
              ),
              const _RuleLine(
                number: '5',
                text: 'Capture the opponent\'s entire deck to become champion!',
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A1230), Color(0xFF0A0B10), Color(0xFF0A0B10)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      onPressed: _showRules,
                      icon: const Icon(Icons.help_outline, color: Colors.white70),
                      tooltip: 'How to Play',
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Hero emblem & title
                Center(
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        colors: [Color(0xFFFFB300), Color(0xFF5D2A00)],
                      ),
                      border: Border.all(color: Colors.amberAccent, width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.amber.withValues(alpha: 0.35),
                          blurRadius: 28,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.sports_mma, size: 44, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'WWF TRUMP CARDS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                    color: Colors.amber,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${WrestlerCard.getFullDeck().length} SUPERSTARS • CHAMPIONSHIP EDITION',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: Colors.white60,
                  ),
                ),
                const SizedBox(height: 22),

                // Saved stats card (always visible & updated live)
                ListenableBuilder(
                  listenable: _sessionStats,
                  builder: (context, _) {
                    return Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151824),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.emoji_events, size: 15, color: Colors.amber),
                              const SizedBox(width: 6),
                              const Text(
                                'YOUR RECORD',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                  color: Colors.white70,
                                ),
                              ),
                              const Spacer(),
                              if (_sessionStats.matchesPlayed > 0 || _sessionStats.roundsPlayed > 0)
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: _confirmResetStats,
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    child: Text(
                                      'RESET',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white54,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'MATCHES',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                              color: Colors.white38,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _MiniStat(
                                label: 'WINS',
                                value: '${_sessionStats.wins}',
                                color: const Color(0xFF00E676),
                              ),
                              _MiniStat(
                                label: 'LOSSES',
                                value: '${_sessionStats.losses}',
                                color: const Color(0xFFFF5252),
                              ),
                              _MiniStat(
                                label: 'STREAK',
                                value: '${_sessionStats.currentStreak}',
                                color: Colors.orangeAccent,
                              ),
                              _MiniStat(
                                label: 'BEST',
                                value: '${_sessionStats.bestStreak}',
                                color: Colors.amber,
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(height: 1, color: Colors.white10),
                          ),
                          const Text(
                            'ROUND CLASHES',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                              color: Colors.white38,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _MiniStat(
                                label: 'WON',
                                value: '${_sessionStats.roundsWon}',
                                color: const Color(0xFF69F0AE),
                              ),
                              _MiniStat(
                                label: 'LOST',
                                value: '${_sessionStats.roundsLost}',
                                color: const Color(0xFFFF8A80),
                              ),
                              _MiniStat(
                                label: 'STREAK',
                                value: '${_sessionStats.currentRoundStreak}',
                                color: Colors.orangeAccent,
                              ),
                              _MiniStat(
                                label: 'BEST',
                                value: '${_sessionStats.bestRoundStreak}',
                                color: Colors.amber,
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 18),

                // Setup card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141622),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.layers, size: 16, color: Colors.amber),
                          SizedBox(width: 8),
                          Text(
                            'DECK SIZE',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: DeckSize.values.map((size) {
                          final selected = _selectedDeckSize == size;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: _OptionPill(
                                label: size.label,
                                sublabel: '${size.count} cards',
                                selected: selected,
                                onTap: () => setState(() => _selectedDeckSize = size),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      const Row(
                        children: [
                          Icon(Icons.tune, size: 16, color: Colors.amber),
                          SizedBox(width: 8),
                          Text(
                            'DIFFICULTY',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: Difficulty.values.map((diff) {
                          final selected = _selectedDifficulty == diff;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: _OptionPill(
                                label: diff.label,
                                selected: selected,
                                onTap: () => setState(() => _selectedDifficulty = diff),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _selectedDifficulty.description,
                        style: const TextStyle(fontSize: 11, color: Colors.white54),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Primary Play button
                SizedBox(
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _startGame,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFB300),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 6,
                    ),
                    icon: const Icon(Icons.play_arrow, size: 26),
                    label: const Text(
                      'ENTER THE RING',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Secondary Roster button
                SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _openRoster,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.amberAccent,
                      side: BorderSide(color: Colors.amber.withValues(alpha: 0.5), width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.style, size: 20),
                    label: Text(
                      'BROWSE ROSTER (${WrestlerCard.getFullDeck().length})',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionPill extends StatelessWidget {
  final String label;
  final String? sublabel;
  final bool selected;
  final VoidCallback onTap;

  const _OptionPill({
    required this.label,
    this.sublabel,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFFFB300).withValues(alpha: 0.18) : const Color(0xFF0D0F16),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? const Color(0xFFFFB300) : Colors.white12,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.amber : Colors.white70,
                ),
              ),
              if (sublabel != null) ...[
                const SizedBox(height: 2),
                Text(
                  sublabel!,
                  style: TextStyle(
                    fontSize: 10,
                    color: selected ? Colors.amberAccent.withValues(alpha: 0.85) : Colors.white54,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: Colors.white54,
          ),
        ),
      ],
    );
  }
}

class _RuleLine extends StatelessWidget {
  final String number;
  final String text;

  const _RuleLine({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.amber.withValues(alpha: 0.2),
              border: Border.all(color: Colors.amber),
            ),
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: Colors.amber,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: Colors.white70, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
