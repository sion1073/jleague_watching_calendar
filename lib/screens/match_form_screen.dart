import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../models/season.dart';
import '../models/match_result.dart';
import '../models/goal_scorer.dart';
import '../models/match_highlight.dart';
import '../services/season_service.dart';
import '../services/preferences_service.dart';
import '../services/app_settings.dart';
import '../constants/team_constants.dart';

/// 予定登録・編集画面
///
/// 試合の新規登録または既存試合の編集を行います。
class MatchFormScreen extends StatefulWidget {
  final Season season;
  final MatchResult? match;

  const MatchFormScreen({
    super.key,
    required this.season,
    this.match,
  });

  @override
  State<MatchFormScreen> createState() => _MatchFormScreenState();
}

class _MatchFormScreenState extends State<MatchFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _seasonService = SeasonService();
  final _preferencesService = PreferencesService();

  // コントローラー
  late TextEditingController _dateController;
  late TextEditingController _kickoffTimeController;
  late TextEditingController _stadiumController;
  late TextEditingController _myClubScoreController;
  late TextEditingController _opponentScoreController;
  late TextEditingController _opponentOtherController;
  late TextEditingController _myClubOtherController;
  late TextEditingController _memoController;
  late TextEditingController _highlightUrlController;
  late TextEditingController _highlightTitleController;

  // 状態
  late Season _selectedSeason;
  late DateTime _selectedDate;
  TimeOfDay? _selectedKickoffTime; // 非必須
  HomeAway? _selectedHomeAway; // 非必須
  late MatchOutcome _selectedOutcome;
  late ViewingType _selectedViewingType;
  late List<GoalScorer> _goalScorers;
  List<Season> _availableSeasons = [];
  List<String> _availableMyClubs = [];

  // チーム選択
  String? _selectedMyClub;
  String? _selectedOpponent;

  bool get _isMyClubOther => _selectedMyClub == 'その他';
  bool get _isOpponentOther => _selectedOpponent == 'その他';

  bool _isLoading = false;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.match != null;

    // 初期値を設定
    _selectedSeason = widget.season;
    _selectedDate = widget.match?.matchDate ?? DateTime.now();
    _selectedOutcome = widget.match?.outcome ?? MatchOutcome.tbd;
    _selectedViewingType = widget.match?.viewingType ?? ViewingType.stadium;
    _goalScorers = widget.match?.goalScorers.toList() ?? [];

    // コントローラーの初期化
    final dateFormatter = DateFormat('yyyy/MM/dd');
    _dateController = TextEditingController(text: dateFormatter.format(_selectedDate));

    // キックオフ時刻（"HH:mm" 形式で保存されている。未入力はnull）
    _selectedKickoffTime = _parseKickoffTime(widget.match?.kickoffTime);
    _kickoffTimeController = TextEditingController(
      text: _selectedKickoffTime != null
          ? _formatKickoffTime(_selectedKickoffTime!)
          : '',
    );

    // HOME/AWAY・スタジアム（いずれも未入力はnull）
    _selectedHomeAway = widget.match?.homeAway;
    _stadiumController = TextEditingController(text: widget.match?.stadium ?? '');

    // スコアを分解
    final scoreParts = _parseScore(widget.match?.score ?? '');
    _myClubScoreController = TextEditingController(text: scoreParts[0]);
    _opponentScoreController = TextEditingController(text: scoreParts[1]);

    _memoController = TextEditingController(text: widget.match?.memo ?? '');
    _opponentOtherController = TextEditingController();
    _myClubOtherController = TextEditingController();

    // ハイライトの初期化
    final highlight = widget.match?.highlight;
    _highlightUrlController = TextEditingController(text: highlight?.url ?? '');
    _highlightTitleController = TextEditingController(text: highlight?.title ?? 'ハイライト');

    // 利用可能なシーズンとMy Clubを取得
    _loadSettings();
  }

  @override
  void dispose() {
    _dateController.dispose();
    _kickoffTimeController.dispose();
    _stadiumController.dispose();
    _myClubScoreController.dispose();
    _opponentScoreController.dispose();
    _opponentOtherController.dispose();
    _myClubOtherController.dispose();
    _memoController.dispose();
    _highlightUrlController.dispose();
    _highlightTitleController.dispose();
    super.dispose();
  }

  /// シーズンとMy Club設定を読み込む
  Future<void> _loadSettings() async {
    try {
      final seasons = _seasonService.getSeasonsOrderedByYear(ascending: false);
      final myClubs = await _preferencesService.getMyClubs();

      // チーム選択の初期値
      final myClub = widget.match?.myClub;
      final opponent = widget.match?.opponent;

      // My Clubの初期値（リストに存在する場合のみ設定）
      String? selectedMyClub;
      String myClubOtherText = '';
      if (myClub != null) {
        if (myClubs.contains(myClub)) {
          selectedMyClub = myClub;
        } else if (myClub.isNotEmpty && myClubs.contains('その他')) {
          selectedMyClub = 'その他';
          myClubOtherText = myClub;
        }
      }

      // 対戦相手の初期値
      String? selectedOpponent;
      String opponentOtherText = '';
      if (opponent != null) {
        if (allOpponentTeams.contains(opponent)) {
          selectedOpponent = opponent;
        } else if (opponent.isNotEmpty) {
          // 定義済みリストにない場合は「その他」として扱い、実際の名前をテキストフィールドに設定
          selectedOpponent = 'その他';
          opponentOtherText = opponent;
        }
      }

      setState(() {
        _availableSeasons = seasons;
        _availableMyClubs = myClubs;
        _selectedMyClub = selectedMyClub;
        _myClubOtherController.text = myClubOtherText;
        _selectedOpponent = selectedOpponent;
        _opponentOtherController.text = opponentOtherText;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('設定の読み込みに失敗しました: $e')),
        );
      }
    }
  }

  /// スコアを分解（"3-2" -> ["3", "2"]）
  List<String> _parseScore(String score) {
    if (score.isEmpty) return ['', ''];
    final parts = score.split('-');
    if (parts.length == 2) {
      return [parts[0].trim(), parts[1].trim()];
    }
    return ['', ''];
  }

  /// 日付ピッカーを表示
  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        final dateFormatter = DateFormat('yyyy/MM/dd');
        _dateController.text = dateFormatter.format(picked);
      });
    }
  }

  /// "HH:mm" 形式の文字列をTimeOfDayに変換（不正値・空はnull）
  TimeOfDay? _parseKickoffTime(String? value) {
    if (value == null) return null;
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  /// TimeOfDayを "HH:mm" 形式の文字列に変換
  String _formatKickoffTime(TimeOfDay time) {
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// キックオフ時刻ピッカーを表示
  Future<void> _selectKickoffTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedKickoffTime ?? const TimeOfDay(hour: 14, minute: 0),
      builder: (context, child) {
        // 24時間表記で表示
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedKickoffTime = picked;
        _kickoffTimeController.text = _formatKickoffTime(picked);
      });
    }
  }

  /// キックオフ時刻をクリア
  void _clearKickoffTime() {
    setState(() {
      _selectedKickoffTime = null;
      _kickoffTimeController.clear();
    });
  }

  /// 選択リーグに基づいて対戦相手チームリストを生成
  ///
  /// 所属リーグは設定画面で変更した昇降格（[AppSettings.divisionOf]）を反映する。
  List<String> _getAvailableOpponents(AppSettings settings) {
    final teams = <String>{};
    for (final team in allTeamInfoList) {
      if (settings.selectedLeagues.contains(settings.divisionOf(team).toLowerCase())) {
        teams.add(team.name);
      }
    }
    // その他は常に含める
    teams.add('その他');
    final sorted = teams.toList()..sort();
    return sorted;
  }

  /// 得点者のチーム選択肢を取得
  /// My Clubと対戦相手が両方選択されている場合はその2つのみ、
  /// そうでない場合は引数のチームリストから選択できるようにする
  List<String> _getGoalScorerTeamOptions(List<String> availableTeams) {
    if (_selectedMyClub != null && _selectedOpponent != null) {
      final myClubDisplay = _isMyClubOther
          ? (_myClubOtherController.text.trim().isNotEmpty
              ? _myClubOtherController.text.trim()
              : 'その他')
          : _selectedMyClub!;
      final opponentDisplay = _isOpponentOther
          ? (_opponentOtherController.text.trim().isNotEmpty
              ? _opponentOtherController.text.trim()
              : 'その他')
          : _selectedOpponent!;
      return [myClubDisplay, opponentDisplay];
    }
    return availableTeams;
  }

  /// 得点者を追加するダイアログを表示
  Future<void> _showAddGoalScorerDialog(List<String> availableOpponents) async {
    final nameController = TextEditingController();
    final minuteController = TextEditingController();
    String? selectedTeam;

    // 得点者のチーム選択肢を取得
    final teamOptions = _getGoalScorerTeamOptions(availableOpponents);

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('得点者を追加'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: '得点者名',
                    hintText: '例: 田中',
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'チーム名',
                    border: OutlineInputBorder(),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedTeam,
                      isExpanded: true,
                      hint: const Text('チーム名を選択'),
                      items: teamOptions.map((team) {
                        return DropdownMenuItem(
                          value: team,
                          child: Text(team),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedTeam = value;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: minuteController,
                  decoration: const InputDecoration(
                    labelText: '得点時間（分）',
                    hintText: '例: 45（未入力も可）',
                    suffixText: '分',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('キャンセル'),
            ),
            TextButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty ||
                    selectedTeam == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('名前とチーム名を入力してください')),
                  );
                  return;
                }
                Navigator.pop(context, true);
              },
              child: const Text('追加'),
            ),
          ],
        ),
      ),
    );

    if (result == true && selectedTeam != null) {
      final minuteText = minuteController.text.trim();
      final minute = minuteText.isEmpty ? null : int.tryParse(minuteText);

      setState(() {
        _goalScorers.add(GoalScorer(
          name: nameController.text.trim().replaceAll('　', ' '),
          team: selectedTeam!,
          minuteScored: minute,
        ));
      });
    }

    nameController.dispose();
    minuteController.dispose();
  }

  /// 得点者を削除
  void _removeGoalScorer(int index) {
    setState(() {
      _goalScorers.removeAt(index);
    });
  }

  /// 勝敗の日本語表記を取得
  String _getOutcomeLabel(MatchOutcome outcome) {
    switch (outcome) {
      case MatchOutcome.win:
        return '勝利';
      case MatchOutcome.lose:
        return '敗北';
      case MatchOutcome.draw:
        return '引き分け';
      case MatchOutcome.watch:
        return '観戦';
      case MatchOutcome.tbd:
        return '未定';
    }
  }

  /// 観戦タイプの日本語表記を取得
  String _getViewingTypeLabel(ViewingType viewingType) {
    switch (viewingType) {
      case ViewingType.stadium:
        return 'スタジアム';
      case ViewingType.streaming:
        return '配信';
    }
  }

  /// 保存処理
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // スコアを組み立て
      final myClubScore = _myClubScoreController.text.trim();
      final opponentScore = _opponentScoreController.text.trim();
      final score = (myClubScore.isNotEmpty && opponentScore.isNotEmpty)
          ? '$myClubScore-$opponentScore'
          : '';

      // ハイライト情報を作成
      MatchHighlight? highlight;
      final highlightUrl = _highlightUrlController.text.trim();
      if (highlightUrl.isNotEmpty) {
        final highlightTitle = _highlightTitleController.text.trim();
        highlight = MatchHighlight(
          url: highlightUrl,
          title: highlightTitle.isNotEmpty ? highlightTitle : 'ハイライト',
        );
      }

      // キックオフ時刻（未入力はnull）
      final kickoffTime = _selectedKickoffTime != null
          ? _formatKickoffTime(_selectedKickoffTime!)
          : null;

      // スタジアム（未入力はnull）
      final stadiumText = _stadiumController.text.trim();
      final stadium = stadiumText.isEmpty ? null : stadiumText;

      if (_isEditMode) {
        // 編集モード: 既存の試合を更新
        widget.match!.matchDate = _selectedDate;
        widget.match!.myClub = _isMyClubOther
            ? _myClubOtherController.text.trim()
            : (_selectedMyClub ?? '');
        widget.match!.opponent = _isOpponentOther
            ? _opponentOtherController.text.trim()
            : (_selectedOpponent ?? '');
        widget.match!.score = score;
        widget.match!.outcome = _selectedOutcome;
        widget.match!.viewingType = _selectedViewingType;
        widget.match!.goalScorers.clear();
        widget.match!.goalScorers.addAll(_goalScorers);
        widget.match!.memo = _memoController.text.trim();
        widget.match!.highlight = highlight;
        widget.match!.kickoffTime = kickoffTime;
        widget.match!.homeAway = _selectedHomeAway;
        widget.match!.stadium = stadium;

        // シーズンが変更された場合の処理
        if (_selectedSeason.key != widget.season.key) {
          // 元のシーズンから削除
          widget.season.removeMatch(widget.match!);
          // 新しいシーズンに追加
          _selectedSeason.addMatch(widget.match!);
        } else {
          // 同じシーズンの場合は保存のみ
          await widget.season.save();
        }
      } else {
        // 新規登録モード
        final newMatch = MatchResult(
          matchDate: _selectedDate,
          myClub: _isMyClubOther
              ? _myClubOtherController.text.trim()
              : (_selectedMyClub ?? ''),
          opponent: _isOpponentOther
              ? _opponentOtherController.text.trim()
              : (_selectedOpponent ?? ''),
          score: score,
          outcomeIndex: _selectedOutcome.index,
          viewingTypeIndex: _selectedViewingType.index,
          goalScorers: _goalScorers,
          memo: _memoController.text.trim(),
          highlight: highlight,
          kickoffTime: kickoffTime,
          homeAwayIndex: _selectedHomeAway?.index,
          stadium: stadium,
        );

        _selectedSeason.addMatch(newMatch);
      }

      // 保存成功時のみ画面遷移
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        Navigator.pop(context, true);
      }
    } catch (e, stackTrace) {
      print('Save error: $e');
      print('Stacktrace: $stackTrace');

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存に失敗しました: $e')),
        );
      }
    }
  }

  /// キャンセル処理
  void _cancel() {
    Navigator.pop(context, false);
  }

  /// 試合を削除
  Future<void> _deleteMatch() async {
    if (!_isEditMode || widget.match == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('試合記録を削除'),
        content: Text(
          '「${widget.match!.myClub} vs ${widget.match!.opponent}」の試合記録を削除しますか？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('削除'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // シーズンから試合を削除
        widget.season.removeMatch(widget.match!);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('試合記録を削除しました')),
        );
        Navigator.of(context).pop(true); // 削除成功を通知
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('削除に失敗しました: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.of(context);
    final availableOpponents = _getAvailableOpponents(settings);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? '試合を編集' : '予定を登録'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: _isEditMode
            ? [
                IconButton(
                  icon: const Icon(Icons.delete),
                  tooltip: '削除',
                  onPressed: _deleteMatch,
                ),
              ]
            : null,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // シーズン選択
            DropdownButtonFormField<Season>(
              initialValue: _selectedSeason,
              decoration: const InputDecoration(
                labelText: 'シーズン',
                border: OutlineInputBorder(),
              ),
              items: _availableSeasons.map((season) {
                return DropdownMenuItem(
                  value: season,
                  child: Text(season.name),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedSeason = value;
                  });
                }
              },
              validator: (value) {
                if (value == null) {
                  return 'シーズンを選択してください';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // 試合日（画面半分）＋キックオフ時刻（任意）
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _dateController,
                    decoration: const InputDecoration(
                      labelText: '試合日',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    readOnly: true,
                    onTap: _selectDate,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '試合日を選択してください';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _kickoffTimeController,
                    decoration: InputDecoration(
                      labelText: 'キックオフ時刻（任意）',
                      border: const OutlineInputBorder(),
                      suffixIcon: _selectedKickoffTime != null
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              tooltip: '時刻をクリア',
                              onPressed: _clearKickoffTime,
                            )
                          : const Icon(Icons.access_time),
                    ),
                    readOnly: true,
                    onTap: _selectKickoffTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // HOME or AWAY（画面半分）＋スタジアム（画面半分）。いずれも任意
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DropdownButtonFormField<HomeAway?>(
                    initialValue: _selectedHomeAway,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'HOME/AWAY（任意）',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem<HomeAway?>(
                        value: null,
                        child: Text('未選択'),
                      ),
                      DropdownMenuItem<HomeAway?>(
                        value: HomeAway.home,
                        child: Text('HOME'),
                      ),
                      DropdownMenuItem<HomeAway?>(
                        value: HomeAway.away,
                        child: Text('AWAY'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedHomeAway = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _stadiumController,
                    decoration: const InputDecoration(
                      labelText: 'スタジアム（任意）',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // My Club
            DropdownButtonFormField<String>(
              value: _selectedMyClub,
              decoration: const InputDecoration(
                labelText: 'My Club',
                border: OutlineInputBorder(),
                helperText: '設定画面でMy Clubを選択できます',
              ),
              items: _availableMyClubs.isEmpty
                  ? [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('My Clubが設定されていません'),
                      ),
                    ]
                  : _availableMyClubs.map((team) {
                      return DropdownMenuItem(
                        value: team,
                        child: Text(team),
                      );
                    }).toList(),
              onChanged: _availableMyClubs.isEmpty
                  ? null
                  : (value) {
                      setState(() {
                        _selectedMyClub = value;
                        if (value != 'その他') {
                          _myClubOtherController.clear();
                        }
                      });
                    },
              validator: (value) {
                if (_availableMyClubs.isEmpty) {
                  return '設定画面でMy Clubを選択してください';
                }
                if (value == null || value.isEmpty) {
                  return 'My Clubを選択してください';
                }
                return null;
              },
            ),
            if (_isMyClubOther) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _myClubOtherController,
                decoration: const InputDecoration(
                  labelText: 'My Club名を入力',
                  border: OutlineInputBorder(),
                  hintText: '例: パリ・サンジェルマンFC、フランス',
                ),
                validator: (value) {
                  if (_isMyClubOther && (value == null || value.trim().isEmpty)) {
                    return 'チーム名を入力してください';
                  }
                  return null;
                },
              ),
            ],
            const SizedBox(height: 16),

            // 対戦相手
            DropdownButtonFormField<String>(
              initialValue: _selectedOpponent,
              decoration: const InputDecoration(
                labelText: '対戦相手',
                border: OutlineInputBorder(),
                helperText: '設定画面でリーグを絞り込めます',
              ),
              items: availableOpponents.map((team) {
                return DropdownMenuItem(
                  value: team,
                  child: Text(team),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedOpponent = value;
                  if (value != 'その他') {
                    _opponentOtherController.clear();
                  }
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '対戦相手を選択してください';
                }
                return null;
              },
            ),
            if (_isOpponentOther) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _opponentOtherController,
                decoration: const InputDecoration(
                  labelText: '対戦相手名を入力',
                  border: OutlineInputBorder(),
                  hintText: '例: パリ・サンジェルマンFC、フランス',
                ),
                autofocus: true,
                validator: (value) {
                  if (_isOpponentOther && (value == null || value.trim().isEmpty)) {
                    return 'チーム名を入力してください';
                  }
                  return null;
                },
              ),
            ],
            const SizedBox(height: 16),

            // スコア
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _myClubScoreController,
                    decoration: const InputDecoration(
                      labelText: 'My Clubスコア',
                      border: OutlineInputBorder(),
                      hintText: '0',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    '-',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: TextFormField(
                    controller: _opponentScoreController,
                    decoration: const InputDecoration(
                      labelText: '対戦相手スコア',
                      border: OutlineInputBorder(),
                      hintText: '0',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 勝敗
            DropdownButtonFormField<MatchOutcome>(
              initialValue: _selectedOutcome,
              decoration: const InputDecoration(
                labelText: '勝敗',
                border: OutlineInputBorder(),
              ),
              items: const [
                MatchOutcome.watch,
                MatchOutcome.win,
                MatchOutcome.draw,
                MatchOutcome.lose,
                MatchOutcome.tbd,
              ].map((outcome) {
                return DropdownMenuItem(
                  value: outcome,
                  child: Text(_getOutcomeLabel(outcome)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedOutcome = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // 観戦タイプ
            DropdownButtonFormField<ViewingType>(
              initialValue: _selectedViewingType,
              decoration: const InputDecoration(
                labelText: '観戦タイプ',
                border: OutlineInputBorder(),
              ),
              items: ViewingType.values.map((viewingType) {
                return DropdownMenuItem(
                  value: viewingType,
                  child: Text(_getViewingTypeLabel(viewingType)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedViewingType = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // 得点者
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '得点者',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_goalScorers.isEmpty)
                      const Text(
                        '得点者が登録されていません',
                        style: TextStyle(color: Colors.grey),
                      )
                    else
                      ..._goalScorers.asMap().entries.map((entry) {
                        final index = entry.key;
                        final scorer = entry.value;
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.sports_soccer, size: 20),
                          title: Text(scorer.toDisplayString()),
                          subtitle: Text(scorer.team),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, size: 20),
                            onPressed: () => _removeGoalScorer(index),
                          ),
                        );
                      }),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _showAddGoalScorerDialog(availableOpponents),
                      icon: const Icon(Icons.add),
                      label: const Text('得点者を追加'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 40),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // メモ
            TextFormField(
              controller: _memoController,
              decoration: const InputDecoration(
                labelText: 'メモ',
                border: OutlineInputBorder(),
                hintText: '試合の感想やメモを入力',
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // ハイライトURL
            TextFormField(
              controller: _highlightUrlController,
              decoration: const InputDecoration(
                labelText: 'ハイライト動画URL（任意）',
                border: OutlineInputBorder(),
                hintText: 'https://www.youtube.com/watch?v=xxx',
                helperText: 'YouTubeのリンクを入力してください',
              ),
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  final highlight = MatchHighlight(url: value.trim());
                  if (!highlight.isValidYouTubeUrl()) {
                    return '有効なYouTubeリンクを入力してください';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // ハイライトタイトル
            TextFormField(
              controller: _highlightTitleController,
              decoration: const InputDecoration(
                labelText: 'ハイライトのタイトル（任意）',
                border: OutlineInputBorder(),
                hintText: 'ハイライト',
              ),
            ),
            const SizedBox(height: 24),

            // 保存・キャンセルボタン
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoading ? null : _cancel,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('キャンセル'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _save,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('保存'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
