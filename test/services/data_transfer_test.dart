import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:jleague_watching_calendar/main.dart';
import 'package:jleague_watching_calendar/services/data_transfer.dart';
import 'package:jleague_watching_calendar/services/season_service.dart';

import '../helpers/test_app.dart';

void main() {
  late SeasonService service;

  setUpAll(registerHiveAdapters);

  setUp(() async {
    service = SeasonService();
    await service.initialize(bytes: Uint8List(0));
    await service.box.addAll(sampleSeasons());
  });

  tearDown(Hive.close);

  test('エクスポートした内容を置き換えで取り込める', () async {
    final data = ImportData.parse(buildExportJson(service));
    expect(data.seasons, hasLength(3));
    expect(data.matchCount, 6);

    await applyImport(service, data, ImportMode.replace);
    expect(service.getAllSeasons(), hasLength(3));
  });

  test('追加は既存データを残す', () async {
    final data = ImportData.parse(buildExportJson(service));
    await applyImport(service, data, ImportMode.append);
    expect(service.getAllSeasons(), hasLength(6));
  });

  test('読み取れないファイルは例外になり、データは変わらない', () {
    for (final text in [
      'not json',
      '{}',
      '{"seasons":[{"name":"x","year":2026,"matches":[{"myClub":1}]}]}',
    ]) {
      expect(() => ImportData.parse(text), throwsFormatException);
    }
    expect(service.getAllSeasons(), hasLength(3));
  });
}
