import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jleague_watching_calendar/constants/team_constants.dart';

void main() {
  test('すべてのチームのエンブレム画像があり、同じ画像を使い回していない', () {
    final paths = <String>{};
    for (final team in allTeamInfoList) {
      final path = team.emblemAssetPath;
      expect(path, isNotNull, reason: team.name);
      expect(File(path!).existsSync(), isTrue, reason: '${team.name}: $path');
      expect(paths.add(path), isTrue, reason: '${team.name}: $path が重複');
    }
  });
}
