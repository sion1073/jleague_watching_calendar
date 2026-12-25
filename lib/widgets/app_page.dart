import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';

/// 選択中のタブをもう一度タップしたことを、そのタブのルート画面へ知らせる
final ValueNotifier<(int, int)> tabReselected = ValueNotifier((-1, 0));

/// 濃紺のグラデーションと、ピッチのセンターラインを思わせる円弧
class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.navyDeep, AppColors.navy, AppColors.navyLight],
            stops: [0, 0.58, 1],
          ),
        ),
        child: CustomPaint(painter: const _ArcPainter(), child: child),
      );
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      Rect.fromLTWH(-40, size.height - 220, size.width + 80, 150),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0x2E96CDFF),
    );
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) => false;
}

/// 全画面の土台。キッカー＋タイトルの見出しを本文の先頭に置く
class AppPage extends StatefulWidget {
  final String kicker;

  /// 省略すると、戻るボタンとキッカーだけの見出しになる
  final String? title;
  final double titleSize;
  final bool showBack;
  final Widget? trailing;

  /// 本文。[secondary] がある場合、広い画面では左の列になる
  final List<Widget> children;

  /// 広い画面では右の列、狭い画面では [children] の下に続ける
  final List<Widget>? secondary;

  /// 画面下部に固定するボタン
  final Widget? bottomBar;
  final Widget? floatingButton;

  /// タブのルート画面なら、そのタブの番号
  final int? tabIndex;

  /// 1列の画面の最大幅
  final double maxWidth;

  const AppPage({
    super.key,
    required this.kicker,
    required this.children,
    this.title,
    this.secondary,
    this.titleSize = 22,
    this.showBack = false,
    this.trailing,
    this.bottomBar,
    this.floatingButton,
    this.tabIndex,
    this.maxWidth = 720,
  });

  @override
  State<AppPage> createState() => _AppPageState();
}

class _AppPageState extends State<AppPage> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    tabReselected.addListener(_onTabReselected);
    if (widget.bottomBar != null) {
      // 直前の通知が下部の固定ボタンを覆わないように消す
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ScaffoldMessenger.of(context).removeCurrentSnackBar();
      });
    }
  }

  @override
  void dispose() {
    tabReselected.removeListener(_onTabReselected);
    _scroll.dispose();
    super.dispose();
  }

  void _onTabReselected() {
    if (tabReselected.value.$1 != widget.tabIndex || !_scroll.hasClients) {
      return;
    }
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > wideBreakpoint;
    final twoColumns = wide && widget.secondary != null;
    final maxWidth = twoColumns ? 1120.0 : widget.maxWidth;

    final header = Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          if (widget.showBack)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: IconButton(
                tooltip: '戻る',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => GoRouter.of(context).pop(),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.kicker,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.2,
                    color: AppColors.kicker,
                  ),
                ),
                if (widget.title != null)
                  Text(
                    widget.title!,
                    style: TextStyle(
                      fontSize: widget.titleSize,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
              ],
            ),
          ),
          if (widget.trailing != null) widget.trailing!,
        ],
      ),
    );

    final padding = EdgeInsets.fromLTRB(
      16,
      14,
      16,
      widget.floatingButton == null ? 24 : 92,
    );

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: widget.floatingButton == null
            ? null
            : Padding(
                // FAB の位置は下部ナビの高さを考慮しないので、その分を持ち上げる
                padding: EdgeInsets.only(
                  bottom: math.max(
                    0,
                    MediaQuery.paddingOf(context).bottom -
                        MediaQuery.viewPaddingOf(context).bottom,
                  ),
                ),
                child: widget.floatingButton,
              ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: padding,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          header,
                          if (twoColumns)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _column(widget.children)),
                                const SizedBox(width: 14),
                                Expanded(child: _column(widget.secondary!)),
                              ],
                            )
                          else ...[
                            ...widget.children,
                            ...?widget.secondary,
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.bottomBar != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: widget.bottomBar,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _column(List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
}

/// タブのルート画面の右上に置く設定ボタン
class SettingsButton extends StatelessWidget {
  /// このタブの中の設定画面のパス
  final String path;

  const SettingsButton(this.path, {super.key});

  @override
  Widget build(BuildContext context) =>
      // 広い画面では上部ナビに設定があるので出さない
      MediaQuery.sizeOf(context).width > wideBreakpoint
          ? const SizedBox.shrink()
          : IconButton(
              tooltip: '設定',
              icon: const Icon(Icons.settings, color: AppColors.textSub),
              onPressed: () => context.go(path),
            );
}
