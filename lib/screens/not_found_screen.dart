import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/app_page.dart';
import '../widgets/buttons.dart';

/// 削除済みのシーズン・試合の URL を開いた場合の表示
class NotFoundScreen extends StatelessWidget {
  final String message;

  const NotFoundScreen(this.message, {super.key});

  @override
  Widget build(BuildContext context) => AppPage(
        kicker: 'NOT FOUND',
        title: message,
        children: [
          PillButton('ホームへ戻る', onPressed: () => context.go('/')),
        ],
      );
}
