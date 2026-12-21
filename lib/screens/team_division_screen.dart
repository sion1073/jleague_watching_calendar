import 'package:flutter/material.dart';
import '../constants/team_constants.dart';
import '../services/app_settings.dart';
import '../widgets/team_emblem_widget.dart';

/// チームの所属リーグ設定画面
///
/// シーズン終了後の昇降格を、コードの修正・デプロイなしでアプリ上から反映します。
/// 各チームの右端の「J1 ▾」から J1 / J2 / J3 を選ぶと、そのチームは
/// 該当リーグのセクションに移動します（予定登録時のアウェイチーム候補にも反映）。
///
/// 右上のメニューから、全チームをデフォルト（[allTeamInfoList] の定義）に戻せます。
class TeamDivisionScreen extends StatelessWidget {
  const TeamDivisionScreen({super.key});

  Future<void> _confirmReset(BuildContext context, AppSettings settings) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('初期状態に戻す'),
        content: const Text('すべてのチームの所属リーグを、アプリ標準の設定に戻します。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('戻す'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await settings.resetTeamDivisions();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('所属リーグを初期状態に戻しました')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final hasOverrides = settings.teamDivisionOverrides.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('チームの所属リーグ'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'reset') _confirmReset(context, settings);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'reset',
                enabled: hasOverrides,
                child: const Text('初期状態に戻す'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'シーズン終了後の昇降格を反映できます。'
              'チーム右側の「J1 ▾」などのボタンで所属リーグを選ぶと、そのリーグの一覧に移動します。\n'
              '※2026/27シーズンの所属状況をアプリ標準の設定として扱います。',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
          ),
          for (final division in selectableDivisions)
            ..._buildDivisionSection(context, settings, division),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  List<Widget> _buildDivisionSection(
    BuildContext context,
    AppSettings settings,
    String division,
  ) {
    final teams = settings.teamsInDivision(division);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(
          '$division（${teams.length}チーム）',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).primaryColor,
          ),
        ),
      ),
      Card(
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
        child: Column(
          children: [
            if (teams.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('所属チームがありません'),
              ),
            for (var i = 0; i < teams.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              _buildTeamTile(context, settings, teams[i]),
            ],
          ],
        ),
      ),
    ];
  }

  Widget _buildTeamTile(
    BuildContext context,
    AppSettings settings,
    TeamInfo team,
  ) {
    final current = settings.divisionOf(team);

    return ListTile(
      leading: TeamEmblemWidget(teamName: team.name, size: 36),
      title: Text(team.name),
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                current,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const Icon(Icons.arrow_drop_down, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
