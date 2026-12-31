import 'package:flutter/material.dart';
import 'package:trump_cards_clash/models/card_model.dart';

enum ClashOutcome { playerWin, cpuWin, tie }

class ClashResult {
  final WrestlerCard playerCard;
  final WrestlerCard cpuCard;
  final StatType stat;
  final ClashOutcome outcome;
  final bool pickedByPlayer;
  final int potAfterRound;

  const ClashResult({
    required this.playerCard,
    required this.cpuCard,
    required this.stat,
    required this.outcome,
    required this.pickedByPlayer,
    required this.potAfterRound,
  });
}

class ClashOverlay extends StatelessWidget {
  final ClashResult result;
  final VoidCallback onContinue;

  const ClashOverlay({
    super.key,
    required this.result,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final (headline, accent, badgeIcon) = switch (result.outcome) {
      ClashOutcome.playerWin => ('YOU WIN THE CLASH!', const Color(0xFF00E676), Icons.emoji_events),
      ClashOutcome.cpuWin => ('CPU WINS THE CLASH', const Color(0xFFFF5252), Icons.smart_toy),
      ClashOutcome.tie => ('DEADLOCK! CARDS TO POT', const Color(0xFFFFB300), Icons.handshake),
    };

    final pVal = result.playerCard.valueFor(result.stat);
    final cVal = result.cpuCard.valueFor(result.stat);

    return Material(
      color: Colors.black.withValues(alpha: 0.78),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.9, end: 1.0),
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) => Transform.scale(
                scale: scale,
                child: child,
              ),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF141622),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: accent, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.35),
                      blurRadius: 28,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Caller pill
                    Text(
                      result.pickedByPlayer
                          ? 'YOU CALLED ${result.stat.label.toUpperCase()}'
                          : 'CPU CALLED ${result.stat.label.toUpperCase()}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: Colors.white60,
                      ),
                    ),
                    if (result.stat.lowerWins) ...[
                      const SizedBox(height: 4),
                      const Text(
                        'Lower value wins this stat',
                        style: TextStyle(fontSize: 11, color: Colors.cyanAccent),
                      ),
                    ],
                    const SizedBox(height: 12),

                    // Outcome banner
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: accent.withValues(alpha: 0.7)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(badgeIcon, color: accent, size: 18),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              headline,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.6,
                                color: accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Side-by-side comparison cards
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _FighterColumn(
                              ownerLabel: 'YOU',
                              card: result.playerCard,
                              stat: result.stat,
                              statValue: pVal,
                              isWinner: result.outcome == ClashOutcome.playerWin,
                              isTie: result.outcome == ClashOutcome.tie,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Center(
                              child: Text(
                                'VS',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white54,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: _FighterColumn(
                              ownerLabel: 'CPU',
                              card: result.cpuCard,
                              stat: result.stat,
                              statValue: cVal,
                              isWinner: result.outcome == ClashOutcome.cpuWin,
                              isTie: result.outcome == ClashOutcome.tie,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (result.outcome == ClashOutcome.tie) ...[
                      const SizedBox(height: 14),
                      Text(
                        'POT NOW HOLDS ${result.potAfterRound} CARDS',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFFFB300),
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: onContinue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: const Text(
                          'NEXT ROUND',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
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
        ),
      ),
    );
  }
}

class _FighterColumn extends StatelessWidget {
  final String ownerLabel;
  final WrestlerCard card;
  final StatType stat;
  final double statValue;
  final bool isWinner;
  final bool isTie;

  const _FighterColumn({
    required this.ownerLabel,
    required this.card,
    required this.stat,
    required this.statValue,
    required this.isWinner,
    required this.isTie,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isWinner
        ? const Color(0xFF00E676)
        : isTie
            ? const Color(0xFFFFB300)
            : Colors.white12;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [card.primaryColor.withValues(alpha: 0.55), const Color(0xFF0D0F16)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: isWinner || isTie ? 2 : 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            ownerLabel,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
              color: isWinner ? const Color(0xFF00E676) : Colors.white60,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: 0.45),
              border: Border.all(color: card.rarity.color, width: 1.5),
            ),
            child: Icon(card.icon, color: Colors.white, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            card.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            card.rarity.label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: card.rarity.color,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor.withValues(alpha: 0.6)),
            ),
            child: Column(
              children: [
                Text(
                  stat.label.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white60,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  stat.formatValue(statValue),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: isWinner
                        ? const Color(0xFF00E676)
                        : isTie
                            ? const Color(0xFFFFB300)
                            : Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
