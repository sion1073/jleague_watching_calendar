import 'package:flutter/material.dart';

/// アプリ全体の操作を画面へ渡す
class AppController extends InheritedWidget {
  /// 全タブの画面を破棄してホームへ戻る（インポート後に古い画面を残さない）
  final VoidCallback resetToHome;

  const AppController({
    super.key,
    required this.resetToHome,
    required super.child,
  });

  static AppController of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppController>()!;

  @override
  bool updateShouldNotify(AppController oldWidget) => false;
}
