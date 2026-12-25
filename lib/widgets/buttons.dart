import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum PillStyle { primary, ghost, danger }

/// 主ボタン（白地）・副ボタン（ゴースト）・削除ボタン（赤枠）
class PillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final PillStyle style;

  const PillButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.style = PillStyle.primary,
  });

  @override
  Widget build(BuildContext context) {
    final (background, foreground, side) = switch (style) {
      PillStyle.primary => (Colors.white, AppColors.navy, BorderSide.none),
      PillStyle.ghost => (
          AppColors.chipFill,
          Colors.white,
          const BorderSide(color: AppColors.border),
        ),
      PillStyle.danger => (
          Colors.transparent,
          AppColors.danger,
          const BorderSide(color: AppColors.danger),
        ),
    };
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledForegroundColor: foreground.withValues(alpha: 0.4),
          shape: StadiumBorder(side: side),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
        ),
        child: Text(label),
      ),
    );
  }
}

/// 見出しの右などに置く小さなボタン
class SmallButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color color;

  const SmallButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.color = AppColors.textSub,
  });

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
          minimumSize: const Size(0, 34),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        ),
        child: Text(label),
      );
}

/// 文字だけのリンク
class LinkButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const LinkButton(this.label, {super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.kicker,
          minimumSize: const Size(0, 32),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        child: Text(label),
      );
}

/// 確認ダイアログ。実行を選んだら true
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title, style: const TextStyle(fontSize: 17)),
      content: Text(message, style: const TextStyle(fontSize: 13)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('キャンセル'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(
            foregroundColor: danger ? AppColors.danger : null,
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
