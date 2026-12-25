import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../constants/team_constants.dart';
import '../domain/format.dart';
import '../domain/match_queries.dart';
import '../models/goal_scorer.dart';
import '../models/match_highlight.dart';
import '../models/match_result.dart';
import '../models/season.dart';
import '../navigation.dart';
import '../services/app_settings.dart';
import '../services/season_store.dart';
import '../theme/app_theme.dart';
import '../widgets/app_page.dart';
import '../widgets/buttons.dart';
import '../widgets/form_fields.dart';
import '../widgets/panels.dart';
import 'not_found_screen.dart';

const String _other = 'その他';

/// 得点者のチーム。My Club・対戦相手の変更に追従させるため側で持つ
enum _Side { mine, theirs, custom }

class _ScorerRow {
  final TextEditingController name;
  final TextEditingController minute;
  _Side side;

  /// どちらのチーム名とも一致しない登録済みの値
  final String customTeam;

  _ScorerRow({
    String name = '',
    int? minute,
    this.side = _Side.mine,
    this.customTeam = '',
  })  : name = TextEditingController(text: name),
        minute = TextEditingController(text: minute?.toString() ?? '');

  void dispose() {
    name.dispose();
    minute.dispose();
  }
}

/// 試合の追加・編集
class MatchFormScreen extends StatefulWidget {
  /// 編集する試合。追加の場合は null
  final int? editSeasonKey;
  final int? editIndex;

  /// 追加時の初期シーズン（シーズン詳細から開いた場合）
  final int? initialSeasonKey;

  /// 追加時の初期 My Club（チーム詳細から開いた場合）
  final String? initialMyClub;

  /// 開いた元の一覧のパス（ホームは空文字）
  final String listPath;

  const MatchFormScreen({
    super.key,
    required this.listPath,
    this.editSeasonKey,
    this.editIndex,
    this.initialSeasonKey,
    this.initialMyClub,
  });

  bool get isEdit => editSeasonKey != null;

  @override
  State<MatchFormScreen> createState() => _MatchFormScreenState();
}

class _MatchFormScreenState extends State<MatchFormScreen> {
  final _stadium = TextEditingController();
  final _myClubOther = TextEditingController();
  final _opponentOther = TextEditingController();
  final _myScore = TextEditingController();
  final _opponentScore = TextEditingController();
  final _memo = TextEditingController();
  final _highlightUrl = TextEditingController();
  final List<_ScorerRow> _scorers = [];

  String? _path;
  String _initial = '';
  bool _done = false;

  /// 編集前のシーズンと試合（削除後に再構築されても保持する）
  Season? _originalSeason;
  MatchResult? _original;

  /// null は「まだ保存していない新しいシーズン」
  Season? _season;
  List<Season> _seasonOptions = [];

  /// このフォームで作り、まだ保存していないシーズン
  final Set<Season> _newSeasons = {};
  late DateTime _date;
  TimeOfDay? _kickoff;
  HomeAway? _homeAway;
  String? _myClub;
  String? _opponent;
  MatchOutcome _outcome = MatchOutcome.tbd;
  ViewingType _viewing = ViewingType.stadium;
  final Map<String, String> _errors = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_path != null) return;
    _path = GoRouterState.of(context).matchedLocation;
    _initialize(SeasonStore.of(context), AppSettings.of(context));
    _initial = _snapshot();
    formGuard.register(_path!, () => !_done && _snapshot() != _initial);
  }

  void _initialize(SeasonStore store, AppSettings settings) {
    final seasons = store.seasons;
    _seasonOptions = [
      ...listedSeasons(seasons),
      ...seasons.where((s) => s.name == japanSeasonName),
    ];

    if (widget.isEdit) {
      final season = store.seasonByKey(widget.editSeasonKey);
      final index = widget.editIndex ?? -1;
      if (season == null || index < 0 || index >= season.matches.length) return;
      _originalSeason = season;
      _season = season;
      _original = season.matches[index];
      _load(_original!);
      return;
    }

    _myClub = widget.initialMyClub;
    final preset = store.seasonByKey(widget.initialSeasonKey);
    if (preset != null) {
      _season = preset;
      _date = defaultMatchDate(preset, appClock());
      if (settings.myClubs.length == 1) _myClub ??= settings.myClubs.first;
    } else {
      // ホーム・チーム詳細から追加する場合
      _myClub ??= settings.myClubs.first;
      _date = dateOnly(appClock());
      _season = _defaultSeason(seasons, _myClub!);
    }
  }

  /// 日本代表なら日本代表シーズン、それ以外は一番新しいシーズン
  Season _defaultSeason(List<Season> seasons, String myClub) {
    if (myClub == '日本') {
      for (final season in seasons) {
        if (season.name == japanSeasonName) return season;
      }
      final created = Season(name: japanSeasonName, year: 2100);
      _newSeasons.add(created);
      _seasonOptions.add(created);
      return created;
    }
    final listed = listedSeasons(seasons);
    if (listed.isNotEmpty) return listed.first;
    final year = appClock().year;
    final created = Season(name: '$yearシーズン', year: year);
    _newSeasons.add(created);
    _seasonOptions.insert(0, created);
    return created;
  }

  void _load(MatchResult match) {
    _date = match.matchDate;
    final time = match.kickoffTime?.split(':');
    if (time != null && time.length == 2) {
      final hour = int.tryParse(time[0]);
      final minute = int.tryParse(time[1]);
      if (hour != null && minute != null) {
        _kickoff = TimeOfDay(hour: hour, minute: minute);
      }
    }
    _homeAway = match.homeAway;
    _stadium.text = match.stadium ?? '';
    _myClub = match.myClub.isEmpty ? null : match.myClub;
    if (match.opponent.isNotEmpty) {
      if (allOpponentTeams.contains(match.opponent)) {
        _opponent = match.opponent;
      } else {
        _opponent = _other;
        _opponentOther.text = match.opponent;
      }
    }
    final score = match.score.split('-');
    if (score.length == 2) {
      _myScore.text = score[0].trim();
      _opponentScore.text = score[1].trim();
    }
    _outcome = match.outcome;
    _viewing = match.viewingType;
    _memo.text = match.memo;
    _highlightUrl.text = match.highlight?.url ?? '';
    for (final scorer in match.goalScorers) {
      final side = scorer.team == match.myClub
          ? _Side.mine
          : scorer.team == match.opponent
              ? _Side.theirs
              : _Side.custom;
      _scorers.add(
        _ScorerRow(
          name: scorer.name,
          minute: scorer.minuteScored,
          side: side,
          customTeam: scorer.team,
        ),
      );
    }
  }

  String _snapshot() => jsonEncode([
        _season?.name,
        _date.toIso8601String(),
        _kickoff?.hour,
        _kickoff?.minute,
        _homeAway?.index,
        _stadium.text,
        _myClub,
        _myClubOther.text,
        _opponent,
        _opponentOther.text,
        _myScore.text,
        _opponentScore.text,
        _outcome.index,
        _viewing.index,
        _memo.text,
        _highlightUrl.text,
        for (final row in _scorers)
          [row.name.text, row.minute.text, row.side.index],
      ]);

  @override
  void dispose() {
    if (_path != null) formGuard.unregister(_path!);
    for (final controller in [
      _stadium,
      _myClubOther,
      _opponentOther,
      _myScore,
      _opponentScore,
      _memo,
      _highlightUrl,
    ]) {
      controller.dispose();
    }
    for (final row in _scorers) {
      row.dispose();
    }
    super.dispose();
  }

  String get _myClubName => _myClub == _other && _myClubOther.text.trim().isNotEmpty
      ? _myClubOther.text.trim()
      : (_myClub ?? 'My Club');

  String get _opponentName =>
      _opponent == _other && _opponentOther.text.trim().isNotEmpty
          ? _opponentOther.text.trim()
          : (_opponent ?? '対戦相手');

  String _teamOf(_ScorerRow row) => switch (row.side) {
        _Side.mine => _myClubName,
        _Side.theirs => _opponentName,
        _Side.custom => row.customTeam,
      };

  // ------------------------------------------------------------ 操作

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickKickoff() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _kickoff ?? const TimeOfDay(hour: 14, minute: 0),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _kickoff = picked);
  }

  String? _formatKickoff() => _kickoff == null
      ? null
      : '${_kickoff!.hour.toString().padLeft(2, '0')}:'
          '${_kickoff!.minute.toString().padLeft(2, '0')}';

  bool _validate() {
    final url = _highlightUrl.text.trim();
    setState(() {
      _errors.clear();
      if (_season == null) _errors['season'] = 'シーズンを選択してください';
      if (_myClub == null) {
        _errors['myClub'] = 'My Clubを選択してください';
      } else if (_myClub == _other && _myClubOther.text.trim().isEmpty) {
        _errors['myClubOther'] = 'チーム名を入力してください';
      }
      if (_opponent == null) {
        _errors['opponent'] = '対戦相手を選択してください';
      } else if (_opponent == _other && _opponentOther.text.trim().isEmpty) {
        _errors['opponentOther'] = 'チーム名を入力してください';
      }
      if (_myScore.text.isEmpty != _opponentScore.text.isEmpty) {
        _errors['score'] = 'スコアは両方入力するか、両方空にしてください';
      }
      if (_scorers.any(
        (r) => r.name.text.trim().isEmpty && r.minute.text.isNotEmpty,
      )) {
        _errors['scorers'] = '得点者の名前を入力してください';
      }
      if (url.isNotEmpty && !MatchHighlight(url: url).isValidYouTubeUrl()) {
        _errors['highlight'] = '有効なYouTubeリンクを入力してください';
      }
    });
    return _errors.isEmpty;
  }

  /// 編集中の試合が、他の画面で削除されていないか
  bool get _originalExists {
    final season = _originalSeason!;
    return season.isInBox && season.matches.contains(_original);
  }

  void _showGone(ScaffoldMessengerState messenger) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('この試合は削除されたため保存できません')),
      );
  }

  Future<void> _save() async {
    if (_done) return;
    final messenger = ScaffoldMessenger.of(context);
    if (!_validate()) {
      // 下部の保存ボタンを長く覆わないように短くする
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('入力内容を確認してください'),
            duration: Duration(seconds: 2),
          ),
        );
      return;
    }
    final store = SeasonStore.of(context);
    final router = GoRouter.of(context);
    final season = _season!;
    // 削除されたシーズンや試合を、保存で復活させない
    if ((widget.isEdit && !_originalExists) ||
        (!season.isInBox && !_newSeasons.contains(season))) {
      _showGone(messenger);
      return;
    }

    final url = _highlightUrl.text.trim();
    final stadium = _stadium.text.trim();
    final score = _myScore.text.isEmpty
        ? ''
        : '${_myScore.text}-${_opponentScore.text}';
    final match = MatchResult(
      matchDate: _date,
      myClub: _myClub == _other ? _myClubOther.text.trim() : _myClub!,
      opponent: _opponent == _other ? _opponentOther.text.trim() : _opponent!,
      score: score,
      outcomeIndex: _outcome.index,
      viewingTypeIndex: _viewing.index,
      goalScorers: [
        for (final row in _scorers)
          if (row.name.text.trim().isNotEmpty)
            GoalScorer(
              name: row.name.text.trim().replaceAll('　', ' '),
              team: _teamOf(row),
              minuteScored: int.tryParse(row.minute.text),
            ),
      ],
      memo: _memo.text.trim(),
      // タイトルの入力欄は無いので、登録済みのタイトルは引き継ぐ
      highlight: url.isEmpty
          ? null
          : MatchHighlight(
              url: url,
              title: _original?.highlight?.title ?? 'ハイライト',
            ),
      kickoffTime: _formatKickoff(),
      homeAwayIndex: _homeAway?.index,
      stadium: stadium.isEmpty ? null : stadium,
    );

    _done = true;
    if (!season.isInBox) await store.service.addSeason(season);

    var movedTo = false;
    final original = _original;
    if (original == null) {
      season.matches.add(match);
      await season.save();
    } else {
      // 表示中の詳細画面が同じ試合を追えるように、本体を書き換える
      original
        ..matchDate = match.matchDate
        ..myClub = match.myClub
        ..opponent = match.opponent
        ..score = match.score
        ..outcomeIndex = match.outcomeIndex
        ..viewingTypeIndex = match.viewingTypeIndex
        ..goalScorers = match.goalScorers
        ..memo = match.memo
        ..highlight = match.highlight
        ..kickoffTime = match.kickoffTime
        ..homeAwayIndex = match.homeAwayIndex
        ..stadium = match.stadium;
      final from = _originalSeason!;
      if (from.key == season.key) {
        await season.save();
      } else {
        from.matches.remove(original);
        await from.save();
        season.matches.add(original);
        await season.save();
        movedTo = true;
      }
    }

    messenger.showSnackBar(const SnackBar(content: Text('試合を保存しました')));
    if (movedTo) {
      // 移動先の位置で詳細を開き直す
      router.go(
        '${widget.listPath}/matches/${season.key}/${season.matches.length - 1}',
      );
    } else {
      router.pop();
    }
  }

  Future<void> _delete() async {
    if (_done) return;
    final season = _originalSeason!;
    final original = _original!;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final confirmed = await confirmDialog(
      context,
      title: '試合を削除',
      message: '「${original.myClub} vs ${original.opponent}」'
          '（${formatDate(original.matchDate)}）の試合記録を削除します。'
          'この操作は取り消せません。',
      confirmLabel: '削除',
      danger: true,
    );
    if (!confirmed) return;
    if (!_originalExists) {
      _showGone(messenger);
      return;
    }
    _done = true;
    season.matches.remove(original);
    await season.save();
    messenger.showSnackBar(const SnackBar(content: Text('試合記録を削除しました')));
    router.go(widget.listPath.isEmpty ? '/' : widget.listPath);
  }

  // ------------------------------------------------------------ 画面

  @override
  Widget build(BuildContext context) {
    if (widget.isEdit && _original == null) {
      return const NotFoundScreen('試合が見つかりません');
    }
    final settings = AppSettings.of(context);

    // 設定で外したチームでも、登録済みの値は選択肢に残す
    final myClubs = [
      ...settings.myClubs,
      if (_myClub != null && !settings.myClubs.contains(_myClub)) _myClub!,
    ];
    final opponents = <String>{
      for (final team in allTeamInfoList)
        if (settings.selectedLeagues
            .contains(settings.divisionOf(team).toLowerCase()))
          team.name,
      ?_opponent,
      _other,
    }.toList()
      ..sort();

    return AppPage(
      kicker: widget.isEdit ? 'EDIT MATCH' : 'NEW MATCH',
      title: widget.isEdit ? '試合を編集' : '試合を追加',
      showBack: true,
      maxWidth: 640,
      trailing: widget.isEdit
          ? SmallButton('削除', color: AppColors.danger, onPressed: _delete)
          : null,
      bottomBar: PillButton(
        widget.isEdit ? '更新する' : '登録する',
        onPressed: _save,
      ),
      children: [
        FieldBlock(
          label: 'シーズン',
          child: AppDropdown<Season>(
            value: _season,
            error: _errors['season'],
            hint: 'シーズンを選択',
            options: [for (final s in _seasonOptions) (s, s.name)],
            onChanged: (value) => setState(() => _season = value),
          ),
        ),
        const SectionLabel('試合情報'),
        _pair(
          FieldBlock(
            label: '試合日',
            child: _TapField(
              text: DateFormat('yyyy/MM/dd').format(_date),
              onTap: _pickDate,
            ),
          ),
          FieldBlock(
            label: 'キックオフ時刻（任意）',
            child: _TapField(
              text: _formatKickoff() ?? '',
              hint: '未設定',
              onTap: _pickKickoff,
              onClear: _kickoff == null
                  ? null
                  : () => setState(() => _kickoff = null),
            ),
          ),
        ),
        _pair(
          FieldBlock(
            label: 'HOME/AWAY（任意）',
            child: AppDropdown<HomeAway?>(
              value: _homeAway,
              options: const [
                (null, '未選択'),
                (HomeAway.home, 'HOME'),
                (HomeAway.away, 'AWAY'),
              ],
              onChanged: (value) => setState(() => _homeAway = value),
            ),
          ),
          FieldBlock(
            label: 'スタジアム（任意）',
            child: AppTextField(controller: _stadium, hint: 'スタジアム名'),
          ),
        ),
        FieldBlock(
          label: 'My Club',
          helper: '設定画面でMy Clubを選択できます',
          child: AppDropdown<String>(
            value: _myClub,
            error: _errors['myClub'],
            hint: 'My Clubを選択',
            options: [for (final c in myClubs) (c, c)],
            onChanged: (value) => setState(() => _myClub = value),
          ),
        ),
        if (_myClub == _other)
          FieldBlock(
            label: 'My Club名を入力',
            child: AppTextField(
              controller: _myClubOther,
              hint: '例: パリ・サンジェルマンFC、フランス',
              error: _errors['myClubOther'],
              onChanged: (_) => setState(() {}),
            ),
          ),
        FieldBlock(
          label: '対戦相手',
          helper: '設定画面で対戦相手の候補を絞り込めます',
          child: AppDropdown<String>(
            value: _opponent,
            error: _errors['opponent'],
            hint: '対戦相手を選択',
            options: [for (final t in opponents) (t, t)],
            onChanged: (value) => setState(() => _opponent = value),
          ),
        ),
        if (_opponent == _other)
          FieldBlock(
            label: '対戦相手名を入力',
            child: AppTextField(
              controller: _opponentOther,
              hint: '例: パリ・サンジェルマンFC、フランス',
              error: _errors['opponentOther'],
              onChanged: (_) => setState(() {}),
            ),
          ),
        const SectionLabel('結果'),
        _pair(
          FieldBlock(label: 'My Clubスコア', child: _scoreField(_myScore)),
          FieldBlock(label: '対戦相手スコア', child: _scoreField(_opponentScore)),
        ),
        if (_errors['score'] != null) _error(_errors['score']!),
        FieldBlock(
          label: '勝敗',
          child: ChipWrap(
            children: [
              for (final (outcome, label) in const [
                (MatchOutcome.win, '勝ち'),
                (MatchOutcome.lose, '負け'),
                (MatchOutcome.draw, '引き分け'),
                (MatchOutcome.watch, '観戦'),
                (MatchOutcome.tbd, '未定'),
              ])
                SelectChip(
                  label,
                  selected: _outcome == outcome,
                  onTap: () => setState(() => _outcome = outcome),
                ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(bottom: 4),
          child: MetaText('得点者'),
        ),
        for (var i = 0; i < _scorers.length; i++) _scorerRow(i),
        if (_errors['scorers'] != null) _error(_errors['scorers']!),
        PillButton(
          '＋ 得点者を追加',
          style: PillStyle.ghost,
          onPressed: () => setState(() => _scorers.add(_ScorerRow())),
        ),
        const SizedBox(height: 11),
        const SectionLabel('記録'),
        FieldBlock(
          label: '観戦タイプ',
          child: AppDropdown<ViewingType>(
            value: _viewing,
            options: [
              for (final t in ViewingType.values) (t, viewingTypeLabel(t)),
            ],
            onChanged: (value) =>
                setState(() => _viewing = value ?? _viewing),
          ),
        ),
        FieldBlock(
          label: 'メモ（任意）',
          child: AppTextField(
            controller: _memo,
            hint: 'その日の出来事や感想',
            maxLines: 3,
          ),
        ),
        FieldBlock(
          label: 'ハイライトURL（任意）',
          child: AppTextField(
            controller: _highlightUrl,
            hint: 'https://youtu.be/…',
            error: _errors['highlight'],
          ),
        ),
      ],
    );
  }

  Widget _pair(Widget left, Widget right) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: 9),
          Expanded(child: right),
        ],
      );

  Widget _scoreField(TextEditingController controller) => AppTextField(
        controller: controller,
        digitsOnly: true,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
      );

  Widget _error(String message) => Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Text(
          message,
          style: const TextStyle(fontSize: 12, color: AppColors.danger),
        ),
      );

  Widget _scorerRow(int i) {
    final row = _scorers[i];
    return Padding(
      key: ObjectKey(row),
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Expanded(child: AppTextField(controller: row.name, hint: '選手名')),
          const SizedBox(width: 6),
          SizedBox(
            width: 58,
            child: AppTextField(
              controller: row.minute,
              hint: '分',
              digitsOnly: true,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 82,
            child: Tooltip(
              message: 'タップでチームを切り替え',
              child: SmallButton(
                teamShortName(_teamOf(row)),
                onPressed: () => setState(() {
                  row.side = row.side == _Side.mine ? _Side.theirs : _Side.mine;
                }),
              ),
            ),
          ),
          IconButton(
            tooltip: '得点者を削除',
            icon: const Icon(Icons.close, size: 18),
            visualDensity: VisualDensity.compact,
            onPressed: () {
              setState(() => _scorers.remove(row));
              WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
            },
          ),
        ],
      ),
    );
  }
}

/// タップして日付・時刻を選ぶ欄
class _TapField extends StatelessWidget {
  final String text;
  final String? hint;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _TapField({
    required this.text,
    required this.onTap,
    this.hint,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: InputDecorator(
          decoration: appInputDecoration(),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text.isEmpty ? (hint ?? '') : text,
                  style: TextStyle(
                    fontSize: 13,
                    color: text.isEmpty ? AppColors.textHint : Colors.white,
                  ),
                ),
              ),
              if (onClear != null)
                InkWell(
                  onTap: onClear,
                  child: const Tooltip(
                    message: '時刻をクリア',
                    child: Icon(Icons.close, size: 16),
                  ),
                ),
            ],
          ),
        ),
      );
}
