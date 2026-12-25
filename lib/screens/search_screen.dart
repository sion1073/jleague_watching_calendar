import 'package:flutter/material.dart';

import '../constants/team_constants.dart';
import '../domain/format.dart';
import '../domain/match_queries.dart';
import '../models/match_result.dart';
import '../navigation.dart';
import '../services/season_store.dart';
import '../widgets/app_page.dart';
import '../widgets/buttons.dart';
import '../widgets/form_fields.dart';
import '../widgets/match_card.dart';
import '../widgets/panels.dart';

enum _Condition { season, myClub, homeAway, opponent, outcome, viewing }

/// 検索画面。条件は選ぶとすぐ反映し、タブを切り替えても保持する
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _keyword = TextEditingController();
  final _criteria = SearchCriteria();
  final Set<_Condition> _open = {};

  @override
  void dispose() {
    _keyword.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
        _keyword.clear();
        _criteria
          ..keyword = ''
          ..seasonKey = null
          ..myClub = null
          ..homeAway = null
          ..opponent = null
          ..outcome = null
          ..viewingType = null;
      });

  @override
  Widget build(BuildContext context) {
    final store = SeasonStore.of(context);
    final seasons = [
      ...listedSeasons(store.seasons),
      ...store.seasons.where((s) => s.name == japanSeasonName),
    ];
    // 削除されたシーズンを指定したままにしない
    if (_criteria.seasonKey != null &&
        !seasons.any((s) => s.key == _criteria.seasonKey)) {
      _criteria.seasonKey = null;
    }
    final entries = allEntries(seasons);
    // 選択肢は定義済みのチームだけ（自由入力の名前はキーワードで探す）
    List<String> teams(String Function(MatchResult) of) => ({
          for (final e in entries)
            if (teamInfoByName.containsKey(of(e.match))) of(e.match),
        }.toList()
          ..sort());

    final results = searchMatches(entries, _criteria);

    final conditions = <(_Condition, String, List<(Object?, String)>, Object?,
        void Function(Object?))>[
      (
        _Condition.season,
        'シーズン',
        [for (final s in seasons) (s.key, s.name)],
        _criteria.seasonKey,
        (v) => _criteria.seasonKey = v as int?,
      ),
      (
        _Condition.myClub,
        'My Club',
        [for (final t in teams((m) => m.myClub)) (t, t)],
        _criteria.myClub,
        (v) => _criteria.myClub = v as String?,
      ),
      (
        _Condition.homeAway,
        'HOME/AWAY',
        [(HomeAway.home, 'HOME'), (HomeAway.away, 'AWAY')],
        _criteria.homeAway,
        (v) => _criteria.homeAway = v as HomeAway?,
      ),
      (
        _Condition.opponent,
        '対戦相手',
        [for (final t in teams((m) => m.opponent)) (t, t)],
        _criteria.opponent,
        (v) => _criteria.opponent = v as String?,
      ),
      (
        _Condition.outcome,
        '勝敗',
        [
          for (final o in const [
            MatchOutcome.watch,
            MatchOutcome.win,
            MatchOutcome.draw,
            MatchOutcome.lose,
            MatchOutcome.tbd,
          ])
            (o, outcomeLabel(o)),
        ],
        _criteria.outcome,
        (v) => _criteria.outcome = v as MatchOutcome?,
      ),
      (
        _Condition.viewing,
        '観戦タイプ',
        [
          for (final t in ViewingType.values)
            (t, t == ViewingType.stadium ? 'スタジアム観戦' : '配信'),
        ],
        _criteria.viewingType,
        (v) => _criteria.viewingType = v as ViewingType?,
      ),
    ];

    String valueLabel(List<(Object?, String)> options, Object? value) {
      for (final (v, label) in options) {
        if (v == value) return label;
      }
      return 'すべて';
    }

    return AppPage(
      tabIndex: 3,
      kicker: 'SEARCH',
      title: '検索',
      trailing: const SettingsButton('/search/settings'),
      children: [
        AppTextField(
          controller: _keyword,
          hint: 'キーワード（チーム名・スタジアム・メモ）',
          onChanged: (value) => setState(() => _criteria.keyword = value),
        ),
        const SizedBox(height: 9),
        if (!_criteria.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: ChipWrap(
              children: [
                if (_criteria.keyword.trim().isNotEmpty)
                  SelectChip(
                    '${_criteria.keyword.trim()} ×',
                    selected: true,
                    onTap: () => setState(() {
                      _keyword.clear();
                      _criteria.keyword = '';
                    }),
                  ),
                for (final (_, _, options, value, select) in conditions)
                  if (value != null)
                    SelectChip(
                      '${valueLabel(options, value)} ×',
                      selected: true,
                      onTap: () => setState(() => select(null)),
                    ),
              ],
            ),
          ),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: DividedColumn(
            children: [
              for (final (id, label, options, value, select) in conditions)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PanelRow(
                      onTap: () => setState(() {
                        if (!_open.remove(id)) _open.add(id);
                      }),
                      label: Text(
                        label,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 220),
                        child: MetaText(
                          '${valueLabel(options, value)}　'
                          '${_open.contains(id) ? '⌄' : '›'}',
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ),
                    if (_open.contains(id))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: ChipWrap(
                          children: [
                            SelectChip(
                              'すべて',
                              selected: value == null,
                              onTap: () => setState(() => select(null)),
                            ),
                            for (final (option, optionLabel) in options)
                              SelectChip(
                                optionLabel,
                                selected: value == option,
                                onTap: () => setState(() => select(option)),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const Expanded(child: MetaText('条件は選ぶと即反映')),
                    LinkButton('条件をリセット', onPressed: _reset),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 4, 2, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${results.length}件の結果',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const MetaText('新しい順'),
            ],
          ),
        ),
        if (results.isEmpty) ...[
          const Panel(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 28),
            child: Text('検索結果がありません', textAlign: TextAlign.center),
          ),
          if (!_criteria.isEmpty)
            PillButton('条件をリセット', style: PillStyle.ghost, onPressed: _reset),
        ],
        for (final entry in results)
          MatchCard(
            entry,
            onTap: () => openMatch(context, '/search', entry),
          ),
      ],
    );
  }
}
