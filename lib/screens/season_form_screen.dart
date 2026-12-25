import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/season.dart';
import '../navigation.dart';
import '../services/season_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_page.dart';
import '../widgets/buttons.dart';
import '../widgets/form_fields.dart';
import 'not_found_screen.dart';

/// シーズンの追加・編集・削除
class SeasonFormScreen extends StatefulWidget {
  /// 編集するシーズン。追加の場合は null
  final int? seasonKey;
  final bool isNew;

  /// 削除した後に表示する画面
  final String afterDeletePath;

  const SeasonFormScreen.create({super.key})
      : seasonKey = null,
        isNew = true,
        afterDeletePath = '/seasons';

  const SeasonFormScreen.edit({
    super.key,
    required this.seasonKey,
    required this.afterDeletePath,
  }) : isNew = false;

  @override
  State<SeasonFormScreen> createState() => _SeasonFormScreenState();
}

class _SeasonFormScreenState extends State<SeasonFormScreen> {
  final _name = TextEditingController();
  final _year = TextEditingController();
  Season? _season;
  String? _path;
  String _initial = '';
  String? _nameError;
  String? _yearError;

  /// 保存・削除が済んだら、離れる時の確認を出さない
  bool _done = false;

  String get _snapshot => '${_name.text}\n${_year.text}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_path != null) return;
    _path = GoRouterState.of(context).matchedLocation;
    _season = SeasonStore.of(context).seasonByKey(widget.seasonKey);
    _name.text = _season?.name ?? '';
    _year.text = '${_season?.year ?? DateTime.now().year}';
    _initial = _snapshot;
    formGuard.register(_path!, () => !_done && _snapshot != _initial);
  }

  @override
  void dispose() {
    if (_path != null) formGuard.unregister(_path!);
    _name.dispose();
    _year.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_done) return;
    final name = _name.text.trim();
    final year = int.tryParse(_year.text.trim());
    setState(() {
      _nameError = name.isEmpty ? 'シーズン名を入力してください' : null;
      _yearError = year == null || year < 1900 || year > 2100
          ? '1900年から2100年の範囲で入力してください'
          : null;
    });
    if (_nameError != null || _yearError != null) return;

    final store = SeasonStore.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final season = _season;
    if (season != null && !season.isInBox) {
      messenger.showSnackBar(
        const SnackBar(content: Text('このシーズンは削除されたため保存できません')),
      );
      return;
    }
    _done = true;
    if (season == null) {
      await store.service.addSeason(Season(name: name, year: year!));
    } else {
      season.name = name;
      season.year = year!;
      await season.save();
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(season == null ? 'シーズンを追加しました' : 'シーズンを更新しました'),
      ),
    );
    router.pop();
  }

  Future<void> _delete() async {
    final season = _season!;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final confirmed = await confirmDialog(
      context,
      title: 'シーズンを削除',
      message: '「${season.name}」を削除します。\n'
          'このシーズンに登録されている${season.matches.length}試合も削除されます。'
          'この操作は取り消せません。',
      confirmLabel: '削除',
      danger: true,
    );
    if (!confirmed || !season.isInBox) return;
    _done = true;
    await season.delete();
    messenger.showSnackBar(const SnackBar(content: Text('シーズンを削除しました')));
    router.go(widget.afterDeletePath);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isNew && _season == null) {
      return const NotFoundScreen('シーズンが見つかりません');
    }
    return AppPage(
      kicker: widget.isNew ? 'NEW SEASON' : 'EDIT SEASON',
      title: widget.isNew ? 'シーズンを追加' : 'シーズンを編集',
      showBack: true,
      maxWidth: 640,
      trailing: widget.isNew
          ? null
          : SmallButton('削除', color: AppColors.danger, onPressed: _delete),
      bottomBar: PillButton(
        widget.isNew ? '登録する' : '更新する',
        onPressed: _save,
      ),
      children: [
        FieldBlock(
          label: 'シーズン名',
          child: AppTextField(
            controller: _name,
            hint: '例: 明治安田J1リーグ 2026/27',
            error: _nameError,
          ),
        ),
        FieldBlock(
          label: '年度',
          helper: 'シーズン名に年号がない場合や、試合がない間の並び順に使います',
          child: AppTextField(
            controller: _year,
            hint: '例: 2027',
            digitsOnly: true,
            error: _yearError,
          ),
        ),
      ],
    );
  }
}
