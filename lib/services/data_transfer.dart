import 'dart:convert';

import '../models/season.dart';
import 'season_service.dart';

/// インポートモード
enum ImportMode {
  /// 既存データに追加
  append,

  /// 既存データをすべて置き換え
  replace,
}

/// 読み込んだファイルの中身
class ImportData {
  final List<Season> seasons;

  const ImportData(this.seasons);

  int get matchCount =>
      seasons.fold(0, (total, season) => total + season.matches.length);

  /// エクスポートした JSON を読み取る。
  ///
  /// 全件を読み取れた場合だけ成功するので、壊れたファイルで
  /// 既存データが消えることはない。
  factory ImportData.parse(String text) {
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      final seasons = json['seasons'] as List<dynamic>;
      return ImportData([
        for (final season in seasons)
          Season.fromJson(season as Map<String, dynamic>),
      ]);
    } catch (e) {
      throw FormatException('不正なデータ形式です: $e');
    }
  }
}

/// 読み込んだデータを保存する
///
/// 置き換えの場合は、新しいデータを書き込めた後で古いデータを消す。
Future<void> applyImport(
  SeasonService service,
  ImportData data,
  ImportMode mode,
) async {
  final box = service.box;
  final oldKeys = box.keys.toList();
  await box.addAll(data.seasons);
  if (mode == ImportMode.replace) {
    await box.deleteAll(oldKeys);
  }
}

String buildExportJson(SeasonService service) =>
    const JsonEncoder.withIndent('  ').convert(service.exportAllData());

/// jleague_data_YYYYMMDD_HHmmss.json
String exportFileName(DateTime now) {
  String two(int v) => v.toString().padLeft(2, '0');
  return 'jleague_data_${now.year}${two(now.month)}${two(now.day)}_'
      '${two(now.hour)}${two(now.minute)}${two(now.second)}.json';
}
