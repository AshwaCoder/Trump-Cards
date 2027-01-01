import 'package:flutter/material.dart';
import 'package:trump_cards_clash/models/card_model.dart';
import 'package:trump_cards_clash/widgets/wrestler_card_view.dart';

class RosterScreen extends StatefulWidget {
  const RosterScreen({super.key});

  @override
  State<RosterScreen> createState() => _RosterScreenState();
}

class _RosterScreenState extends State<RosterScreen> {
  CardRarity? _filter;

  List<WrestlerCard> get _cards {
    final all = WrestlerCard.getFullDeck();
    final filtered = _filter == null
        ? List<WrestlerCard>.from(all)
        : all.where((c) => c.rarity == _filter).toList();
    filtered.sort((a, b) {
      final cmp = b.overallRating.compareTo(a.overallRating);
      return cmp != 0 ? cmp : a.rank.compareTo(b.rank);
    });
    return filtered;
  }

  void _showCardDetail(WrestlerCard card) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380, maxHeight: 590),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ),
              Expanded(child: WrestlerCardView(card: card)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = _cards;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SUPERSTAR ROSTER',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.0),
        ),
      ),
      body: Column(
        children: [
          // Rarity filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                _FilterChip(
                  label: 'ALL (${WrestlerCard.getFullDeck().length})',
                  selected: _filter == null,
                  color: Colors.amber,
                  onTap: () => setState(() => _filter = null),
                ),
                ...CardRarity.values.map((rarity) {
                  final count = WrestlerCard.getFullDeck()
                      .where((c) => c.rarity == rarity)
                      .length;
                  return _FilterChip(
                    label: '${rarity.label} ($count)',
                    selected: _filter == rarity,
                    color: rarity.color,
                    onTap: () => setState(() => _filter = rarity),
                  );
                }),
              ],
            ),
          ),

          // Roster grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.78,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: cards.length,
              itemBuilder: (context, index) {
                final card = cards[index];
                return _RosterTile(card: card, onTap: () => _showCardDetail(card));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: selected ? color.withValues(alpha: 0.22) : const Color(0xFF141622),
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? color : Colors.white12,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: selected ? color : Colors.white70,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RosterTile extends StatelessWidget {
  final WrestlerCard card;
  final VoidCallback onTap;

  const _RosterTile({required this.card, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final borderColor = card.rarity.color;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: [card.primaryColor.withValues(alpha: 0.65), const Color(0xFF12141E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: borderColor.withValues(alpha: 0.8), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    card.rarity.label,
                    style: TextStyle(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w900,
                      color: borderColor,
                      letterSpacing: 0.8,
                    ),
                  ),
                  Text(
                    'OVR ${card.overallRating}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: borderColor,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      borderColor.withValues(alpha: 0.4),
                      Colors.black.withValues(alpha: 0.55),
                    ],
                  ),
                  border: Border.all(color: borderColor.withValues(alpha: 0.8), width: 1.5),
                ),
                child: Icon(card.icon, color: Colors.white, size: 30),
              ),
              const Spacer(),
              Text(
                card.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Rank #${card.rank} • Age ${card.age}',
                style: const TextStyle(fontSize: 10, color: Colors.white60),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.workspace_premium, size: 12, color: Colors.amber),
                  const SizedBox(width: 3),
                  Flexible(
                    child: Text(
                      '${card.valueFor(StatType.championships).toStringAsFixed(0)} World Titles',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.amberAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
