import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../navigation.dart';
import '../theme/app_theme.dart';
import '../widgets/app_page.dart';

/// 4タブのナビゲーション。狭い画面は下、広い画面は上に置き、常に表示する
class ShellScreen extends StatelessWidget {
  final StatefulNavigationShell shell;

  const ShellScreen({super.key, required this.shell});

  static const _tabs = [
    ('ホーム', Icons.home_outlined),
    ('シーズン', Icons.calendar_view_month),
    ('チーム', Icons.shield_outlined),
    ('検索', Icons.search),
  ];
  static const _settingsPaths = [
    '/settings',
    '/seasons/settings',
    '/teams/settings',
    '/search/settings',
  ];

  void _select(int index) {
    final reselected = index == shell.currentIndex;
    formGuard.switchingTab = !reselected;
    // 選択中のタブをもう一度タップしたら、そのタブの最初の画面へ戻る
    shell.goBranch(index, initialLocation: reselected);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      formGuard.switchingTab = false;
      if (reselected) {
        tabReselected.value = (index, tabReselected.value.$2 + 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > wideBreakpoint;
    if (wide) {
      return Material(
        color: AppColors.navyDeep,
        child: Column(
          children: [
            _topBar(context),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: shell,
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      // 背景のグラデーションをナビの後ろまで続ける
      extendBody: true,
      body: shell,
      bottomNavigationBar: _bottomBar(),
    );
  }

  Widget _topBar(BuildContext context) => SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'J.LEAGUE観戦カレンダー',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                  for (var i = 0; i < _tabs.length; i++)
                    _topLink(
                      _tabs[i].$1,
                      selected: i == shell.currentIndex,
                      onPressed: () => _select(i),
                    ),
                  _topLink(
                    '設定',
                    selected: false,
                    onPressed: () =>
                        context.go(_settingsPaths[shell.currentIndex]),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _topLink(
    String label, {
    required bool selected,
    required VoidCallback onPressed,
  }) =>
      TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: selected ? Colors.white : AppColors.textSub,
          textStyle: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w900 : FontWeight.normal,
          ),
        ),
        child: Text(label),
      );

  Widget _bottomBar() => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: Material(
            color: const Color(0xF00B2749),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  Expanded(child: _bottomItem(i)),
              ],
            ),
          ),
        ),
      );

  Widget _bottomItem(int i) {
    final selected = i == shell.currentIndex;
    final color = selected ? AppColors.kicker : AppColors.text;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: () => _select(i),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_tabs[i].$2, size: 20, color: color),
              Text(
                _tabs[i].$1,
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: selected ? FontWeight.w900 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
