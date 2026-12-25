import 'package:flutter/material.dart';

import '../domain/format.dart';
import '../domain/match_queries.dart';
import '../models/match_result.dart';
import '../theme/app_theme.dart';
import 'panels.dart';

/// 勝率の横棒グラフと数値カード（ホーム・シーズン詳細・チーム詳細で共通）
class StatsContent extends StatelessWidget {
  final MatchStats stats;

  /// チーム詳細は勝率をエンブレムの横に出すので false にする
  final bool showRate;

  const StatsContent(this.stats, {super.key, this.showRate = true});

  @override
  Widget build(BuildContext context) {
    final rate = stats.winRate;
    final items = [
      ('総観戦数', stats.total),
      ('勝利数', stats.wins),
      ('引き分け数', stats.draws),
      ('敗戦数', stats.losses),
    ];
    return Column(
      children: [
        if (showRate && rate != null) ...[
          WinRateBar(rate, large: true),
          const SizedBox(height: 12),
        ],
        for (var i = 0; i < items.length; i += 2) ...[
          Row(
            children: [
              Expanded(child: StatBox(items[i].$1, items[i].$2)),
              const SizedBox(width: 9),
              Expanded(child: StatBox(items[i + 1].$1, items[i + 1].$2)),
            ],
          ),
          if (i + 2 < items.length) const SizedBox(height: 9),
        ],
        // 合計が総観戦数と合うように、勝敗を付けない観戦の件数も出す
        if (stats.watches > 0) ...[
          const SizedBox(height: 9),
          StatBox('観戦（勝敗なし）', stats.watches),
        ],
      ],
    );
  }
}

class StatBox extends StatelessWidget {
  final String label;
  final int value;

  const StatBox(this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: AppColors.panel,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$value',
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
            ),
            MetaText(label),
          ],
        ),
      );
}

/// 勝率の横棒グラフ
///
/// [large] は統計パネル用。通常はカード内に収める小さい表示。
class WinRateBar extends StatelessWidget {
  final double rate;
  final bool large;

  const WinRateBar(this.rate, {super.key, this.large = false});

  @override
  Widget build(BuildContext context) {
    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        value: rate,
        minHeight: large ? 12 : 6,
        color: const Color(0xFF4DA3FF),
        backgroundColor: const Color(0x29FFFFFF),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: large
          ? [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Expanded(child: MetaText('勝率')),
                  Text(
                    formatWinRate(rate),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              bar,
            ]
          : [
              const SizedBox(height: 6),
              bar,
              MetaText('勝率 ${formatWinRate(rate)}'),
            ],
    );
  }
}

/// 直近の勝敗の W / D / L
class FormChips extends StatelessWidget {
  final List<MatchOutcome> form;

  const FormChips(this.form, {super.key});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final outcome in form)
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(left: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: switch (outcome) {
                  MatchOutcome.win => const Color(0xFF14804A),
                  MatchOutcome.draw => const Color(0xFFE08A00),
                  _ => const Color(0xFFC0392B),
                },
              ),
              child: Text(
                switch (outcome) {
                  MatchOutcome.win => 'W',
                  MatchOutcome.draw => 'D',
                  _ => 'L',
                },
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
        ],
      );
}
