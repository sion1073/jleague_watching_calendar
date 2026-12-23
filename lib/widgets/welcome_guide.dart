import 'package:flutter/material.dart';

/// 初めてアクセスした時（データが1件もない時）にホーム画面へ表示する案内
///
/// アプリの簡単な使い方と、データがこの端末のブラウザ内にのみ保存される旨を伝えます。
class WelcomeGuide extends StatelessWidget {
  /// 「試合を登録する」ボタンが押された時の処理
  final VoidCallback onRegisterPressed;

  const WelcomeGuide({super.key, required this.onRegisterPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 72,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                'J.LEAGUE観戦カレンダーへようこそ',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                '使い方',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const _GuideStep(
                number: 1,
                text: '下の「試合を登録する」から、観戦した（する）試合を登録します',
              ),
              const _GuideStep(
                number: 2,
                text: 'ホームのカレンダーで観戦日を確認でき、統計も自動で集計されます',
              ),
              const _GuideStep(
                number: 3,
                text: '「シーズン一覧」でシーズンごとの試合を確認、「検索」で試合を探せます',
              ),
              const _GuideStep(
                number: 4,
                text: '左上のメニューから、My Clubなどの設定やデータのバックアップができます',
              ),
              const SizedBox(height: 16),
              Card(
                color: theme.colorScheme.secondaryContainer,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '登録したデータは、お使いのこの端末のブラウザ内にのみ保存されます。'
                          'ログインは不要で、サーバーには送信されません。\n'
                          '別の端末やブラウザでは同じデータは表示されません。'
                          'ブラウザのデータを消去すると記録も消えるため、'
                          'メニューの「データエクスポート」で定期的にバックアップしてください。',
                          style: TextStyle(
                            color: theme.colorScheme.onSecondaryContainer,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRegisterPressed,
                icon: const Icon(Icons.add),
                label: const Text('試合を登録する'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 使い方の1ステップ分の表示
class _GuideStep extends StatelessWidget {
  final int number;
  final String text;

  const _GuideStep({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 11,
            backgroundColor: theme.colorScheme.primary,
            child: Text(
              '$number',
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
