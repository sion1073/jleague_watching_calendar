import 'package:flutter/material.dart';

import '../constants/team_constants.dart';
import '../services/app_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/app_page.dart';
import '../widgets/buttons.dart';
import '../widgets/panels.dart';
import '../widgets/team_emblem_widget.dart';

/// チームの所属リーグ設定画面
///
/// シーズン終了後の昇降格を、コードの修正・デプロイなしでアプリ上から反映します。
/// 各チームの右端の「J1 ▾」から J1 / J2 / J3 を選ぶと、そのチームは
/// 該当リーグのセクションに移動します（予定登録時の対戦相手候補にも反映）。
class TeamDivisionScreen extends StatelessWidget {
  const TeamDivisionScreen({super.key});

  Future<void> _confirmReset(BuildContext context, AppSettings settings) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmDialog(
      context,
      title: '初期状態に戻しますか？',
      message: '変更した所属リーグをすべて初期状態に戻します。',
      confirmLabel: '戻す',
    );
    if (!confirmed) return;
    await settings.resetTeamDivisions();
    messenger.showSnackBar(
      const SnackBar(content: Text('所属リーグを初期状態に戻しました')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final hasOverrides = settings.teamDivisionOverrides.isNotEmpty;

    return AppPage(
      kicker: 'TEAM LEAGUES',
      title: 'チームの所属リーグ',
      titleSize: 19,
      showBack: true,
      maxWidth: 640,
      trailing: SmallButton(
        '初期状態に戻す',
        onPressed:
            hasOverrides ? () => _confirmReset(context, settings) : null,
      ),
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: MetaText(
            'シーズン終了後の昇降格を反映できます。'
            'チーム右側の「J1 ▾」などのボタンで所属リーグを選ぶと、そのリーグの一覧に移動します。\n'
            '※2026/27シーズンの所属状況をアプリ標準の設定として扱います。',
          ),
        ),
        for (final division in selectableDivisions)
          ..._section(context, settings, division),
      ],
    );
  }

  List<Widget> _section(
    BuildContext context,
    AppSettings settings,
    String division,
  ) {
    final teams = settings.teamsInDivision(division);
    return [
      SectionLabel('$divisionリーグ　${teams.length}チーム'),
      Panel(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: DividedColumn(
          children: [
            if (teams.isEmpty)
              const PanelRow(label: Text('所属チームがありません')),
            for (final team in teams) _teamRow(context, settings, team),
          ],
        ),
      ),
    ];
  }

  Widget _teamRow(BuildContext context, AppSettings settings, TeamInfo team) {
    final current = settings.divisionOf(team);
    return PanelRow(
      label: Row(
        children: [
          TeamEmblemWidget(teamName: team.name, size: 36),
          const SizedBox(width: 10),
          Expanded(child: Text(team.name)),
        ],
      ),
      trailing: PopupMenuButton<String>(
        tooltip: '所属リーグを変更',
        initialValue: current,
        onSelected: (next) {
          settings.setTeamDivision(team, next);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text('${team.name} を $next に変更しました')),
            );
        },
        itemBuilder: (context) => [
          for (final d in selectableDivisions)
            CheckedPopupMenuItem<String>(
              value: d,
              checked: d == current,
              child: Text(d),
            ),
        ],
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
          decoration: const ShapeDecoration(
            shape: StadiumBorder(side: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                current,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Icon(Icons.arrow_drop_down, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
