import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'domain/match_queries.dart';
import 'widgets/buttons.dart';

String seasonPath(Object? seasonKey) => '/seasons/$seasonKey';

String teamPath(String teamName) => '/teams/${Uri.encodeComponent(teamName)}';

/// 試合詳細を開く。[basePath] は開いた元の画面のパス（ホームは空文字）で、
/// 戻るとその画面へ戻る。
void openMatch(BuildContext context, String basePath, MatchEntry entry) =>
    context.go('$basePath/matches/${entry.season.key}/${entry.index}');

/// 入力中のフォームから離れる時の破棄確認
class FormGuard {
  final Map<String, bool Function()> _dirtyChecks = {};

  /// タブの切り替えでは入力内容が残るため、確認を出さない
  bool switchingTab = false;

  void register(String path, bool Function() isDirty) =>
      _dirtyChecks[path] = isDirty;

  void unregister(String path) => _dirtyChecks.remove(path);

  Future<bool> confirmExit(BuildContext context, String path) async {
    if (switchingTab || !(_dirtyChecks[path]?.call() ?? false)) return true;
    return confirmDialog(
      context,
      title: '入力内容を破棄しますか？',
      message: '保存していない変更は失われます。',
      confirmLabel: '破棄する',
      danger: true,
    );
  }
}

final formGuard = FormGuard();
