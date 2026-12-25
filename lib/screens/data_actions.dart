import 'package:flutter/material.dart';

import '../app_controller.dart';
import '../platform/browser.dart';
import '../services/data_transfer.dart';
import '../services/season_store.dart';
import '../widgets/buttons.dart';

/// 全データを JSON ファイルとしてダウンロードする
void exportData(BuildContext context) {
  final store = SeasonStore.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    downloadTextFile(
      exportFileName(DateTime.now()),
      buildExportJson(store.service),
    );
    messenger.showSnackBar(
      const SnackBar(content: Text('データをエクスポートしました')),
    );
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('エクスポートに失敗しました: $e')),
    );
  }
}

/// ファイルを選んでインポートする
Future<void> importData(BuildContext context) async {
  // ファイル選択はタップ直後に開く必要があるため、最初に呼ぶ
  final picking = pickTextFile(accept: '.json,application/json');
  final store = SeasonStore.of(context);
  final app = AppController.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);

  try {
    final text = await picking;
    if (text == null) return;
    final data = ImportData.parse(text);

    var mode = ImportMode.append;
    final current = store.seasons;
    if (current.isNotEmpty) {
      if (!navigator.mounted) return;
      final selected = await showImportDialog(
        navigator.context,
        currentSeasons: current.length,
        currentMatches:
            current.fold(0, (total, s) => total + s.matches.length),
        data: data,
      );
      if (selected == null) return;
      mode = selected;
    }

    await applyImport(store.service, data, mode);
    app.resetToHome();
    messenger.showSnackBar(
      SnackBar(content: Text('${data.seasons.length} シーズンをインポートしました')),
    );
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text('インポートに失敗しました: $e')),
    );
  }
}

/// 「追加」か「置き換え」かを選ぶ。キャンセルは null
Future<ImportMode?> showImportDialog(
  BuildContext context, {
  required int currentSeasons,
  required int currentMatches,
  required ImportData data,
}) =>
    showDialog<ImportMode>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('データインポート', style: TextStyle(fontSize: 17)),
        content: Text(
          '既存のデータをどうしますか？\n'
          '現在：$currentSeasonsシーズン ・ $currentMatches試合\n'
          'ファイル：${data.seasons.length}シーズン ・ ${data.matchCount}試合',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          Column(
            children: [
              PillButton(
                '既存データに追加',
                onPressed: () => Navigator.of(context).pop(ImportMode.append),
              ),
              const SizedBox(height: 8),
              PillButton(
                '全データを置き換え',
                style: PillStyle.danger,
                onPressed: () => Navigator.of(context).pop(ImportMode.replace),
              ),
              const SizedBox(height: 8),
              PillButton(
                'キャンセル',
                style: PillStyle.ghost,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ],
      ),
    );
