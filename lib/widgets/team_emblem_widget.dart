import 'package:flutter/material.dart';

import '../constants/team_constants.dart';
import '../theme/app_theme.dart';

/// チームエンブレム
///
/// 画像が無いチームと読み込み中は、短いチーム名を入れた円を表示する。
/// 画像を追加する場合は `assets/emblems/` に置いて
/// [allTeamInfoList] の `emblemAssetPath` を指定する。
class TeamEmblemWidget extends StatelessWidget {
  final String teamName;

  /// 円の直径
  final double size;

  const TeamEmblemWidget({super.key, required this.teamName, this.size = 52});

  @override
  Widget build(BuildContext context) {
    final path = teamInfoByName[teamName]?.emblemAssetPath;
    final placeholder = _circle(
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          teamShortName(teamName),
          maxLines: 1,
          style: TextStyle(
            fontSize: size * 0.22,
            fontWeight: FontWeight.w900,
            color: AppColors.navy,
          ),
        ),
      ),
    );
    if (path == null) return placeholder;

    return Image.asset(
      path,
      // 円に内接する正方形へ切り出すと、余白の多い横長画像も大きく表示できる
      width: size * 0.72,
      height: size * 0.72,
      fit: BoxFit.cover,
      cacheWidth:
          (size * 0.72 * MediaQuery.devicePixelRatioOf(context)).ceil(),
      filterQuality: FilterQuality.medium,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
          frame == null && !wasSynchronouslyLoaded
              ? placeholder
              : _circle(child),
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }

  Widget _circle(Widget child) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border, width: size * 0.06),
        ),
        child: child,
      );
}
