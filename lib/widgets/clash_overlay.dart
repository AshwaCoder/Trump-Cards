import 'dart:math';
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

class ClashOverlay extends StatefulWidget {
  final ClashResult result;
  final VoidCallback onContinue;
  final Duration duration;

  const ClashOverlay({
    super.key,
    required this.result,
    required this.onContinue,
    this.duration = const Duration(seconds: 3),
  });

  @override
  State<ClashOverlay> createState() => _ClashOverlayState();
}

class _ClashOverlayState extends State<ClashOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  bool _dismissed = false;
  bool _isHolding = false;
  int _activePointers = 0;
  DateTime? _downTime;
  Offset? _downPosition;
  double _maxDragDistance = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _dismiss();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _dismiss() {
    if (_dismissed || !mounted) return;
    _dismissed = true;
    _controller.stop();
    widget.onContinue();
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (_dismissed) return;
    _activePointers++;
    if (_activePointers == 1) {
      _downTime = DateTime.now();
      _downPosition = event.position;
      _maxDragDistance = 0;
    }
    _controller.stop();
    if (!_isHolding) {
      setState(() => _isHolding = true);
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (_downPosition == null) return;
    final dist = (event.position - _downPosition!).distance;
    if (dist > _maxDragDistance) {
      _maxDragDistance = dist;
    }
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (_activePointers > 0) _activePointers--;
    if (_activePointers > 0 || _dismissed) return;

    final heldMs = _downTime == null
        ? 999
        : DateTime.now().difference(_downTime!).inMilliseconds;
    final isQuickTap = heldMs < 250 && _maxDragDistance < 18;

    _downTime = null;
    _downPosition = null;
    _maxDragDistance = 0;

    if (isQuickTap) {
      _dismiss();
      return;
    }

    if (mounted) {
      setState(() => _isHolding = false);
      if (_controller.value >= 1.0) {
        _dismiss();
      } else {
        _controller.forward();
      }
    }
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (_activePointers > 0) _activePointers--;
    if (_activePointers > 0 || _dismissed) return;

    _downTime = null;
    _downPosition = null;
    _maxDragDistance = 0;

    if (mounted) {
      setState(() => _isHolding = false);
      if (_controller.value < 1.0) {
        _controller.forward();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final (headline, accent, badgeIcon) = switch (result.outcome) {
      ClashOutcome.playerWin => (
          'YOU WIN THE CLASH!',
          const Color(0xFF00E676),
          Icons.emoji_events,
        ),
      ClashOutcome.cpuWin => (
          'CPU WINS THE CLASH',
          const Color(0xFFFF5252),
          Icons.smart_toy,
        ),
      ClashOutcome.tie => (
          'DEADLOCK! CARDS TO POT',
          const Color(0xFFFFB300),
          Icons.handshake,
        ),
    };

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _handlePointerDown,
      onPointerMove: _handlePointerMove,
      onPointerUp: _handlePointerUp,
      onPointerCancel: _handlePointerCancel,
      child: Material(
        color: Colors.black.withValues(alpha: 0.84),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.92, end: 1.0),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) => Transform.scale(
                  scale: scale,
                  child: child,
                ),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 460),
                  padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141622),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: _isHolding ? Colors.amberAccent : accent,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_isHolding ? Colors.amberAccent : accent)
                            .withValues(alpha: 0.3),
                        blurRadius: 24,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Caller header
                      Text(
                        result.pickedByPlayer
                            ? 'YOU CALLED ${result.stat.label.toUpperCase()}${result.stat.lowerWins ? ' (LOW WINS)' : ''}'
                            : 'CPU CALLED ${result.stat.label.toUpperCase()}${result.stat.lowerWins ? ' (LOW WINS)' : ''}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Outcome banner
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: accent.withValues(alpha: 0.75)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(badgeIcon, color: accent, size: 16),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                headline,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                  color: accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (result.outcome == ClashOutcome.tie) ...[
                        const SizedBox(height: 6),
                        Text(
                          'POT NOW HOLDS ${result.potAfterRound} CARDS',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFFFB300),
                          ),
                        ),
                      ],

                      const SizedBox(height: 12),

                      // Both full cards side-by-side with matched stat highlighted
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _ClashCard(
                                ownerLabel: 'YOU',
                                card: result.playerCard,
                                matchedStat: result.stat,
                                isWinner: result.outcome == ClashOutcome.playerWin,
                                isLoser: result.outcome == ClashOutcome.cpuWin,
                                isTie: result.outcome == ClashOutcome.tie,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0A0B10),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.white24),
                                  ),
                                  child: const Text(
                                    'VS',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.amber,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: _ClashCard(
                                ownerLabel: 'CPU',
                                card: result.cpuCard,
                                matchedStat: result.stat,
                                isWinner: result.outcome == ClashOutcome.cpuWin,
                                isLoser: result.outcome == ClashOutcome.playerWin,
                                isTie: result.outcome == ClashOutcome.tie,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Countdown bar & tap/hold hint
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (context, _) {
                          final remainingFraction = (1.0 - _controller.value).clamp(0.0, 1.0);
                          final remainingSeconds =
                              max(1, (remainingFraction * widget.duration.inSeconds).ceil());
                          final barColor = _isHolding ? Colors.amberAccent : accent;

                          return Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: LinearProgressIndicator(
                                  value: remainingFraction,
                                  minHeight: 5,
                                  backgroundColor: Colors.white12,
                                  valueColor: AlwaysStoppedAnimation<Color>(barColor),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _isHolding ? Icons.pause_circle : Icons.touch_app,
                                    size: 14,
                                    color: _isHolding ? Colors.amberAccent : Colors.white60,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      _isHolding
                                          ? 'HOLDING • RELEASE TO RESUME'
                                          : 'TAP ANYWHERE • HOLD TO PAUSE • ${remainingSeconds}s',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.6,
                                        color: _isHolding ? Colors.amberAccent : Colors.white60,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _dismiss,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.arrow_forward, size: 17),
                          label: const Text(
                            'NEXT',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.9,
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
      ),
    );
  }
}

class _ClashCard extends StatelessWidget {
  final String ownerLabel;
  final WrestlerCard card;
  final StatType matchedStat;
  final bool isWinner;
  final bool isLoser;
  final bool isTie;

  const _ClashCard({
    required this.ownerLabel,
    required this.card,
    required this.matchedStat,
    required this.isWinner,
    required this.isLoser,
    required this.isTie,
  });

  @override
  Widget build(BuildContext context) {
    final cardBorderColor = isWinner
        ? const Color(0xFF00E676)
        : isTie
            ? const Color(0xFFFFB300)
            : Colors.white12;

    final statHighlightColor = isWinner
        ? const Color(0xFF00E676)
        : isTie
            ? const Color(0xFFFFB300)
            : const Color(0xFFFF5252);

    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [card.primaryColor.withValues(alpha: 0.55), const Color(0xFF0D0F16)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: cardBorderColor,
          width: isWinner || isTie ? 2 : 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Owner + OVR row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isWinner
                      ? const Color(0xFF00E676).withValues(alpha: 0.2)
                      : Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isWinner ? const Color(0xFF00E676) : Colors.white12,
                  ),
                ),
                child: Text(
                  ownerLabel,
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    color: isWinner ? const Color(0xFF00E676) : Colors.white70,
                  ),
                ),
              ),
              Text(
                'OVR ${card.overallRating}',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  color: card.rarity.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Emblem portrait
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: 0.45),
              border: Border.all(color: card.rarity.color, width: 1.5),
            ),
            child: Icon(card.icon, color: Colors.white, size: 19),
          ),
          const SizedBox(height: 5),

          // Name & rarity
          Text(
            card.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              height: 1.1,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${card.rarity.label} • #${card.rank}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              color: card.rarity.color,
            ),
          ),
          const SizedBox(height: 7),

          // All 8 stats with matched feature highlighted
          ...StatType.values.map((stat) {
            final isMatched = stat == matchedStat;
            final valueText = stat.formatValue(card.valueFor(stat));

            return Container(
              margin: const EdgeInsets.only(bottom: 3.5),
              padding: EdgeInsets.symmetric(
                horizontal: 5,
                vertical: isMatched ? 5 : 2.8,
              ),
              decoration: BoxDecoration(
                color: isMatched
                    ? statHighlightColor.withValues(alpha: isLoser ? 0.14 : 0.24)
                    : Colors.black.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isMatched
                      ? statHighlightColor
                      : Colors.white.withValues(alpha: 0.05),
                  width: isMatched ? 1.5 : 0.5,
                ),
                boxShadow: isMatched
                    ? [
                        BoxShadow(
                          color: statHighlightColor.withValues(alpha: 0.3),
                          blurRadius: 6,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  if (isMatched) ...[
                    Icon(
                      isWinner
                          ? Icons.check_circle
                          : isTie
                              ? Icons.handshake
                              : Icons.cancel,
                      size: 10,
                      color: statHighlightColor,
                    ),
                    const SizedBox(width: 3),
                  ],
                  Expanded(
                    child: Text(
                      stat == StatType.championships ? 'Titles' : stat.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isMatched ? 9.5 : 8.5,
                        fontWeight: isMatched ? FontWeight.w900 : FontWeight.w600,
                        color: isMatched ? Colors.white : Colors.white54,
                      ),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    valueText,
                    style: TextStyle(
                      fontSize: isMatched ? 10 : 8.8,
                      fontWeight: isMatched ? FontWeight.w900 : FontWeight.w700,
                      color: isMatched ? statHighlightColor : Colors.white60,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
