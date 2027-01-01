import 'package:flutter/material.dart';
import 'package:trump_cards_clash/models/card_model.dart';

class WrestlerCardView extends StatelessWidget {
  final WrestlerCard card;
  final bool interactive;
  final StatType? highlightedStat;
  final Color? highlightColor;
  final void Function(StatType stat)? onStatTap;
  final bool showFullStats;

  const WrestlerCardView({
    super.key,
    required this.card,
    this.interactive = false,
    this.highlightedStat,
    this.highlightColor,
    this.onStatTap,
    this.showFullStats = true,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = card.rarity.color;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [card.primaryColor.withValues(alpha: 0.45), const Color(0xFF141620)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border.all(color: borderColor.withValues(alpha: 0.85), width: 2),
        boxShadow: [
          BoxShadow(
            color: card.primaryColor.withValues(alpha: 0.3),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          children: [
            _buildHeader(borderColor),
            if (showFullStats)
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                  itemCount: StatType.values.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, index) {
                    final stat = StatType.values[index];
                    return _buildStatRow(stat);
                  },
                ),
              ),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(Color borderColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [card.primaryColor, card.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border(
          bottom: BorderSide(color: borderColor.withValues(alpha: 0.45), width: 1),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Rarity pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: borderColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: borderColor, width: 1),
                ),
                child: Text(
                  card.rarity.label,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: borderColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'RANK #${card.rank}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: Colors.white70,
                  ),
                ),
              ),
              const Spacer(),
              // Overall rating badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'OVR ',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: Colors.white60,
                      ),
                    ),
                    Text(
                      '${card.overallRating}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: borderColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              // Vector emblem portrait
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      borderColor.withValues(alpha: 0.4),
                      Colors.black.withValues(alpha: 0.6),
                    ],
                  ),
                  border: Border.all(color: borderColor.withValues(alpha: 0.8), width: 1.5),
                ),
                child: Icon(card.icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Age ${card.age} • ${card.weightLbs} lbs',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: borderColor.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Loss rate ${card.lossPct.toStringAsFixed(2)}%',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(StatType stat) {
    final value = card.valueFor(stat);
    final strength = card.normalizedFor(stat);
    final isHighlighted = highlightedStat == stat;
    final rowAccent = isHighlighted
        ? (highlightColor ?? Colors.amber)
        : (strength >= 0.78 ? card.rarity.color : Colors.white54);

    return Material(
      color: isHighlighted
          ? rowAccent.withValues(alpha: 0.2)
          : const Color(0xFF0E1017).withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: interactive && onStatTap != null ? () => onStatTap!(stat) : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isHighlighted
                  ? rowAccent
                  : (interactive ? Colors.white12 : Colors.white.withValues(alpha: 0.06)),
              width: isHighlighted ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(stat.icon, size: 15, color: isHighlighted ? rowAccent : Colors.white60),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            stat.label,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isHighlighted ? FontWeight.w800 : FontWeight.w600,
                              color: interactive || isHighlighted ? Colors.white : Colors.white70,
                            ),
                          ),
                        ),
                        if (stat.lowerWins) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: Colors.cyan.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.cyanAccent.withValues(alpha: 0.5)),
                            ),
                            child: const Text(
                              'LOW',
                              style: TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w800,
                                color: Colors.cyanAccent,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    stat.formatValue(value),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: isHighlighted ? rowAccent : Colors.amberAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: strength.clamp(0.06, 1.0),
                  minHeight: 3.5,
                  backgroundColor: Colors.white10,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isHighlighted
                        ? rowAccent
                        : (strength >= 0.78
                            ? const Color(0xFFFFB300)
                            : strength >= 0.48
                                ? const Color(0xFF40C4FF)
                                : Colors.white38),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        border: const Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.bar_chart, size: 14, color: Colors.amber),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'LOSS ${card.lossPct.toStringAsFixed(2)}%  •  ${card.weightLbs} LBS  •  AGE ${card.age}',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.7,
                color: Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
