import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 半透明ネイビー＋薄水色枠の共通パネル
class Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  /// 左端に青赤の帯を付ける（歓迎画面のロゴ）
  final bool brandStripe;
  final VoidCallback? onTap;
  final double radius;
  final double bottomMargin;

  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.brandStripe = false,
    this.onTap,
    this.radius = 18,
    this.bottomMargin = 11,
  });

  @override
  Widget build(BuildContext context) {
    Widget body = Padding(padding: padding, child: child);
    if (brandStripe) {
      body = Stack(
        children: [
          const Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 7,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.tokyoBlue,
                    AppColors.tokyoBlue,
                    AppColors.tokyoRed,
                    AppColors.tokyoRed,
                  ],
                  stops: [0, 0.5, 0.5, 1],
                ),
              ),
            ),
          ),
          body,
        ],
      );
    }
    return Padding(
      padding: EdgeInsets.only(bottom: bottomMargin),
      child: Material(
        color: AppColors.panel,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: const BorderSide(color: AppColors.border),
        ),
        child: SizedBox(
          width: double.infinity,
          child: onTap == null ? body : InkWell(onTap: onTap, child: body),
        ),
      ),
    );
  }
}

/// 区切りの小見出し
class SectionLabel extends StatelessWidget {
  final String text;

  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            color: AppColors.kicker,
          ),
        ),
      );
}

/// 補助文字
class MetaText extends StatelessWidget {
  final String text;
  final TextAlign? textAlign;

  /// 1行目の先頭に文字と並べて置くもの（アイコンなど）
  final Widget? leading;

  const MetaText(this.text, {super.key, this.textAlign, this.leading});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 11,
      height: 1.6,
      color: AppColors.textSub,
    );
    if (leading == null) {
      return Text(text, textAlign: textAlign, style: style);
    }
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.only(right: 5),
              child: leading,
            ),
          ),
          TextSpan(text: text),
        ],
      ),
      textAlign: textAlign,
      style: style,
    );
  }
}

/// 行を薄い線で区切って並べる（パネルの中身に使う）
class DividedColumn extends StatelessWidget {
  final List<Widget> children;

  const DividedColumn({super.key, required this.children});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.divider),
            children[i],
          ],
        ],
      );
}

/// 「項目名 …… 値」の行
class PanelRow extends StatelessWidget {
  final Widget label;
  final Widget? trailing;
  final VoidCallback? onTap;

  const PanelRow({super.key, required this.label, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
      child: Row(
        children: [
          Expanded(
            child: DefaultTextStyle.merge(
              style: const TextStyle(fontSize: 13),
              child: label,
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        ],
      ),
    );
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}
