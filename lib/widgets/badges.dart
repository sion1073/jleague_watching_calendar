import 'package:flutter/material.dart';

import '../models/match_result.dart';

/// 勝敗バッジ（色だけに頼らず文字を併記する）
class ResultBadge extends StatelessWidget {
  final MatchOutcome outcome;

  const ResultBadge(this.outcome, {super.key});

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = switch (outcome) {
      MatchOutcome.win => (
          'WIN',
          const Color(0xFFDFF5E5),
          const Color(0xFF137333)
        ),
      MatchOutcome.draw => (
          'DRAW',
          const Color(0xFFFDF0D5),
          const Color(0xFF8A5A00)
        ),
      MatchOutcome.lose => (
          'LOSE',
          const Color(0xFFFDE8E9),
          const Color(0xFFB4232D)
        ),
      MatchOutcome.tbd => (
          '予定',
          const Color(0xFFDBEAFE),
          const Color(0xFF174EA6)
        ),
      MatchOutcome.watch => ('観戦', const Color(0x29FFFFFF), Colors.white),
    };
    return TagBadge(label, background: background, foreground: foreground);
  }
}

/// ピル型の小さなラベル
class TagBadge extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const TagBadge(
    this.label, {
    super.key,
    this.background = const Color(0xFFDBEAFE),
    this.foreground = const Color(0xFF174EA6),
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: ShapeDecoration(
          color: background,
          shape: const StadiumBorder(),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w900,
            color: foreground,
          ),
        ),
      );
}
