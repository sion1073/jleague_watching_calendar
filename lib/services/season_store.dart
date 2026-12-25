import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../models/season.dart';
import 'season_service.dart';

/// 保存データの変更を画面へ知らせる
///
/// 登録・編集・削除・インポートのどれでも Box の変更通知が出るので、
/// 画面側で読み直しを呼ぶ必要はない。
class SeasonStore extends ChangeNotifier {
  final SeasonService service;
  late final StreamSubscription<BoxEvent> _subscription;

  SeasonStore(this.service) {
    _subscription = service.box.watch().listen((_) => notifyListeners());
  }

  List<Season> get seasons => service.getAllSeasons();

  Season? seasonByKey(int? key) =>
      key == null ? null : service.box.get(key);

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  static SeasonStore of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<SeasonStoreScope>()!
      .notifier!;
}

class SeasonStoreScope extends InheritedNotifier<SeasonStore> {
  const SeasonStoreScope({
    super.key,
    required SeasonStore store,
    required super.child,
  }) : super(notifier: store);
}
