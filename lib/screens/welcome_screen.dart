import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/app_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/app_page.dart';
import '../widgets/buttons.dart';
import '../widgets/panels.dart';
import 'data_actions.dart';

/// データが1件もない時の歓迎画面
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: _Logo()),
                      const SizedBox(height: 16),
                      const Text(
                        'J.LEAGUE WATCHING CALENDAR',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.2,
                          color: AppColors.kicker,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '観戦カレンダーへようこそ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const MetaText(
                        '応援するチームの試合を、観た記録として残す場所です。',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      const Panel(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        child: DividedColumn(
                          children: [
                            _Step(1, 'データをインポートするか、シーズンを作って試合を登録します'),
                            _Step(2, '試合後にスコア・得点者・ハイライトを記録します'),
                            _Step(3, 'ホームとシーズン統計で振り返ります'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      PillButton(
                        'データをインポート',
                        onPressed: () => importData(context),
                      ),
                      const SizedBox(height: 9),
                      PillButton(
                        '空の状態で始める',
                        style: PillStyle.ghost,
                        onPressed: () async {
                          final router = GoRouter.of(context);
                          await AppSettings.of(context).setStartedEmpty(true);
                          router.go('/');
                        },
                      ),
                      const SizedBox(height: 12),
                      const MetaText(
                        'データはこのブラウザの中だけに保存されます。\n定期的なエクスポートがおすすめです。',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
        dimension: 84,
        child: Panel(
          brandStripe: true,
          radius: 26,
          bottomMargin: 0,
          padding: EdgeInsets.zero,
          child: SizedBox.square(
            dimension: 82,
            child: Center(
              child: Text(
                'J',
                style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ),
      );
}

class _Step extends StatelessWidget {
  final int number;
  final String text;

  const _Step(this.number, this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: Colors.white,
              child: Text(
                '$number',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: AppColors.navy,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
          ],
        ),
      );
}
