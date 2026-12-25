import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/team_constants.dart';
import '../services/app_settings.dart';
import '../services/season_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_page.dart';
import '../widgets/form_fields.dart';
import '../widgets/panels.dart';
import '../widgets/team_emblem_widget.dart';
import 'data_actions.dart';

/// 設定：表示設定 → チーム設定 → データ管理
class SettingsScreen extends StatefulWidget {
  /// この画面のパス
  final String path;

  const SettingsScreen({super.key, required this.path});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// My Club の開いているグループ（初期状態はすべて閉じる）
  final Set<String> _open = {};

  void _toggleClub(AppSettings settings, String club) {
    final clubs = List<String>.from(settings.myClubs);
    if (!clubs.remove(club)) clubs.add(club);
    if (clubs.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('My Clubは1つ以上必要です')),
        );
      return;
    }
    settings.setMyClubs(clubs);
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final seasons = SeasonStore.of(context).seasons;
    final matches = seasons.fold(0, (total, s) => total + s.matches.length);
    final overrides = settings.teamDivisionOverrides.length;

    return AppPage(
      kicker: 'SETTINGS',
      title: '設定',
      showBack: true,
      maxWidth: 640,
      children: [
        const SectionLabel('表示設定'),
        _panel([
          _switchRow(
            '配信観戦を表示',
            settings.includeStreaming,
            settings.setIncludeStreaming,
          ),
          _switchRow(
            '観戦履歴を昇順で表示',
            settings.matchSortAscending,
            settings.setMatchSortAscending,
          ),
        ]),
        const SectionLabel('チーム設定'),
        _myClubPanel(settings),
        Panel(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '対戦相手のリーグ',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const MetaText('試合登録の対戦相手の選択肢に表示するリーグ（「その他」は常に表示）'),
              for (final key in const ['j1', 'j2', 'j3'])
                _checkRow(
                  Text('${key.toUpperCase()}リーグ'),
                  settings.selectedLeagues.contains(key),
                  () {
                    final leagues = List<String>.from(settings.selectedLeagues);
                    if (!leagues.remove(key)) leagues.add(key);
                    settings.setSelectedLeagues(leagues);
                  },
                ),
            ],
          ),
        ),
        _panel([
          _linkRow(
            'チームの所属リーグ',
            overrides == 0 ? '昇降格を反映できます' : '$overridesチームを変更中',
            () => context.go('${widget.path}/team-divisions'),
          ),
        ]),
        const SectionLabel('データ管理'),
        _panel([
          _linkRow(
            'データをエクスポート',
            'JSONファイルをダウンロード',
            () => exportData(context),
          ),
          _linkRow(
            'データをインポート',
            '追加 / 全置き換えを選べます',
            () => importData(context),
          ),
          _linkRow(
            '保存状況',
            '${seasons.length}シーズン ・ $matches試合 ・ このブラウザ内のみ',
            null,
          ),
        ]),
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: MetaText(
            'J.LEAGUE観戦カレンダー ・ データ形式 v1.0.0',
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _myClubPanel(AppSettings settings) {
    final selected = settings.myClubs;
    final groups = <(String, List<String>)>[
      for (final division in selectableDivisions)
        (
          division,
          [for (final t in settings.teamsInDivision(division)) t.name],
        ),
      (
        'その他',
        [for (final t in settings.teamsInDivision('national')) t.name, 'その他'],
      ),
    ];
    return Panel(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MetaText(
            'My Club（複数選択可。選択中 ${selected.length}クラブ、'
            'チップをタップで解除。並び順がチーム一覧の順序になります）',
          ),
          const SizedBox(height: 8),
          ChipWrap(
            children: [
              for (final club in selected)
                SelectChip(
                  '${club == '日本' ? '日本代表' : club} ×',
                  selected: true,
                  onTap: () => _toggleClub(settings, club),
                ),
            ],
          ),
          const SizedBox(height: 4),
          DividedColumn(
            children: [
              for (final (group, teams) in groups) ...[
                PanelRow(
                  onTap: () => setState(() {
                    if (!_open.remove(group)) _open.add(group);
                  }),
                  label: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: group,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text: '  ${teams.length}'
                              '${group == 'その他' ? '件' : 'クラブ'}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSub,
                          ),
                        ),
                      ],
                    ),
                  ),
                  trailing: MetaText(
                    [
                      if (teams.any(selected.contains))
                        '${teams.where(selected.contains).length}件選択中',
                      _open.contains(group) ? '⌄' : '›',
                    ].join('　'),
                  ),
                ),
                if (_open.contains(group))
                  for (final team in teams)
                    _checkRow(
                      Row(
                        children: [
                          TeamEmblemWidget(teamName: team, size: 36),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(team == '日本' ? '日本代表' : team),
                          ),
                        ],
                      ),
                      selected.contains(team),
                      () => _toggleClub(settings, team),
                    ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _panel(List<Widget> rows) => Panel(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: DividedColumn(children: rows),
      );

  Widget _switchRow(String label, bool value, ValueChanged<bool> onChanged) =>
      MergeSemantics(
        child: PanelRow(
          onTap: () => onChanged(!value),
          label: Text(label),
          trailing: Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.tokyoBlue,
            activeThumbColor: Colors.white,
          ),
        ),
      );

  Widget _checkRow(Widget label, bool value, VoidCallback onTap) =>
      MergeSemantics(
        child: PanelRow(
          onTap: onTap,
          label: label,
          trailing: Checkbox(
            value: value,
            onChanged: (_) => onTap(),
            activeColor: Colors.white,
            checkColor: AppColors.navy,
          ),
        ),
      );

  Widget _linkRow(String label, String description, VoidCallback? onTap) =>
      PanelRow(
        onTap: onTap,
        label: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            MetaText(description),
          ],
        ),
        trailing: onTap == null ? null : const Text('›'),
      );
}
