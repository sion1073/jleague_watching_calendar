// Jリーグチーム情報の定数
//
// My Clubと対戦相手の選択肢を提供します。

/// チーム情報を保持するクラス
class TeamInfo {
  final String name;
  final String division; // 'J1', 'J2', 'J3', 'national'
  final String? emblemAssetPath;

  const TeamInfo({
    required this.name,
    required this.division,
    this.emblemAssetPath,
  });
}

/// 全チームの TeamInfo リスト（単一の定義元）
///
/// エンブレム画像を追加する際は emblemAssetPath に
/// Jリーグクラブは 'assets/emblems/jleague/[filename].png'、
/// 日本代表は 'assets/emblems/national/[filename].png' 形式で指定してください。
const List<TeamInfo> allTeamInfoList = [
  // 日本
  TeamInfo(
    name: '日本',
    division: 'national',
    emblemAssetPath: 'assets/emblems/national/japan.png',
  ),
  // J1
  TeamInfo(name: '鹿島アントラーズ', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/kashima.png'),
  TeamInfo(name: '水戸ホーリーホック', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/mito.png'),
  TeamInfo(name: '浦和レッズ', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/urawa.png'),
  TeamInfo(name: 'ジェフユナイテッド千葉', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/chiba.png'),
  TeamInfo(name: '柏レイソル', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/kashiwa.png'),
  TeamInfo(name: 'FC東京', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/ftokyo.png'),
  TeamInfo(name: '東京ヴェルディ', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/tokyov.png'),
  TeamInfo(name: 'FC町田ゼルビア', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/machida.png'),
  TeamInfo(name: '川崎フロンターレ', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/kawasakif.png'),
  TeamInfo(name: '横浜F・マリノス', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/yokohamafm.png'),
  TeamInfo(name: '清水エスパルス', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/shimizu.png'),
  TeamInfo(name: '名古屋グランパス', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/nagoya.png'),
  TeamInfo(name: '京都サンガF.C.', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/kyoto.png'),
  TeamInfo(name: 'ガンバ大阪', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/gosaka.png'),
  TeamInfo(name: 'セレッソ大阪', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/cosaka.png'),
  TeamInfo(name: 'ヴィッセル神戸', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/kobe.png'),
  TeamInfo(name: 'ファジアーノ岡山', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/okayama.png'),
  TeamInfo(name: 'サンフレッチェ広島', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/hiroshima.png'),
  TeamInfo(name: 'アビスパ福岡', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/fukuoka.png'),
  TeamInfo(name: 'V・ファーレン長崎', division: 'J1', emblemAssetPath: 'assets/emblems/jleague/nagasaki.png'),
  // J2
  TeamInfo(name: '北海道コンサドーレ札幌', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/sapporo.png'),
  TeamInfo(name: 'ヴァンラーレ八戸', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/hachinohe.png'),
  TeamInfo(name: 'ベガルタ仙台', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/sendai.png'),
  TeamInfo(name: 'ブラウブリッツ秋田', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/akita.png'),
  TeamInfo(name: 'モンテディオ山形', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/yamagata.png'),
  TeamInfo(name: 'いわきFC', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/iwaki.png'),
  TeamInfo(name: '栃木シティ', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/tochigic.png'),
  TeamInfo(name: 'RB大宮アルディージャ', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/omiya.png'),
  TeamInfo(name: '横浜FC', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/yokohamafc.png'),
  TeamInfo(name: '湘南ベルマーレ', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/shonan.png'),
  TeamInfo(name: 'ヴァンフォーレ甲府', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/kofu.png'),
  TeamInfo(name: 'アルビレックス新潟', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/niigata.png'),
  TeamInfo(name: 'カターレ富山', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/toyama.png'),
  TeamInfo(name: 'ジュビロ磐田', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/iwata.png'),
  TeamInfo(name: '藤枝MYFC', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/fujieda.png'),
  TeamInfo(name: '徳島ヴォルティス', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/tokushima.png'),
  TeamInfo(name: 'FC今治', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/imabari.png'),
  TeamInfo(name: 'サガン鳥栖', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/tosu.png'),
  TeamInfo(name: '大分トリニータ', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/oita.png'),
  TeamInfo(name: 'テゲバジャーロ宮崎', division: 'J2', emblemAssetPath: 'assets/emblems/jleague/miyazaki.png'),
  // J3
  TeamInfo(name: '福島ユナイテッドFC', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/fukushima.png'),
  TeamInfo(name: '栃木SC', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/tochigi.png'),
  TeamInfo(name: 'ザスパ群馬', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/gunma.png'),
  TeamInfo(name: 'SC相模原', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/sagamihara.png'),
  TeamInfo(name: '松本山雅FC', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/matsumoto.png'),
  TeamInfo(name: 'AC長野パルセイロ', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/nagano.png'),
  TeamInfo(name: 'ツエーゲン金沢', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/kanazawa.png'),
  TeamInfo(name: 'FC岐阜', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/gifu.png'),
  TeamInfo(name: 'レイラック滋賀FC', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/shiga.png'),
  TeamInfo(name: 'FC大阪', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/fosaka.png'),
  TeamInfo(name: '奈良クラブ', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/nara.png'),
  TeamInfo(name: 'ガイナーレ鳥取', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/tottori.png'),
  TeamInfo(name: 'レノファ山口FC', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/yamaguchi.png'),
  TeamInfo(name: 'カマタマーレ讃岐', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/sanuki.png'),
  TeamInfo(name: '愛媛FC', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/ehime.png'),
  TeamInfo(name: '高知ユナイテッドSC', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/kochi.png'),
  TeamInfo(name: 'ギラヴァンツ北九州', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/kitakyushu.png'),
  TeamInfo(name: 'ロアッソ熊本', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/kumamoto.png'),
  TeamInfo(name: '鹿児島ユナイテッドFC', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/kagoshima.png'),
  TeamInfo(name: 'FC琉球', division: 'J3', emblemAssetPath: 'assets/emblems/jleague/ryukyu.png'),
];

/// 本拠地の北から南の順（所属リーグが変わっても地理順に並べるため）
const List<String> _northToSouth = [
  '北海道コンサドーレ札幌', 'ヴァンラーレ八戸', 'ベガルタ仙台', 'ブラウブリッツ秋田',
  'モンテディオ山形', '福島ユナイテッドFC', 'いわきFC', '鹿島アントラーズ',
  '水戸ホーリーホック', '栃木シティ', '栃木SC', 'ザスパ群馬', '浦和レッズ',
  'RB大宮アルディージャ', 'ジェフユナイテッド千葉', '柏レイソル', 'FC東京', '東京ヴェルディ',
  'FC町田ゼルビア', '川崎フロンターレ', '横浜F・マリノス', '横浜FC', 'SC相模原',
  '湘南ベルマーレ', 'ヴァンフォーレ甲府', '松本山雅FC', 'AC長野パルセイロ',
  'アルビレックス新潟', 'カターレ富山', 'ツエーゲン金沢', '清水エスパルス', 'ジュビロ磐田',
  '藤枝MYFC', '名古屋グランパス', 'FC岐阜', 'レイラック滋賀FC', '京都サンガF.C.',
  'ガンバ大阪', 'セレッソ大阪', 'FC大阪', '奈良クラブ', 'ヴィッセル神戸', 'ガイナーレ鳥取',
  'ファジアーノ岡山', 'サンフレッチェ広島', 'レノファ山口FC', 'カマタマーレ讃岐',
  '徳島ヴォルティス', '愛媛FC', 'FC今治', '高知ユナイテッドSC', 'アビスパ福岡',
  'ギラヴァンツ北九州', 'サガン鳥栖', 'V・ファーレン長崎', 'ロアッソ熊本', '大分トリニータ',
  'テゲバジャーロ宮崎', '鹿児島ユナイテッドFC', 'FC琉球',
];

int compareNorthToSouth(TeamInfo a, TeamInfo b) =>
    _northToSouth.indexOf(a.name).compareTo(_northToSouth.indexOf(b.name));

/// エンブレム未登録のチームを示す円に入れる短い名前
const Map<String, String> _shortNames = {
  '日本': '日本', 'その他': '他',
  '鹿島アントラーズ': '鹿島', '水戸ホーリーホック': '水戸', '浦和レッズ': '浦和',
  'ジェフユナイテッド千葉': '千葉', '柏レイソル': '柏', 'FC東京': 'FC東京',
  '東京ヴェルディ': '東京V', 'FC町田ゼルビア': '町田', '川崎フロンターレ': '川崎',
  '横浜F・マリノス': '横浜FM', '清水エスパルス': '清水', '名古屋グランパス': '名古屋',
  '京都サンガF.C.': '京都', 'ガンバ大阪': 'G大阪', 'セレッソ大阪': 'C大阪',
  'ヴィッセル神戸': '神戸', 'ファジアーノ岡山': '岡山', 'サンフレッチェ広島': '広島',
  'アビスパ福岡': '福岡', 'V・ファーレン長崎': '長崎', '北海道コンサドーレ札幌': '札幌',
  'ヴァンラーレ八戸': '八戸', 'ベガルタ仙台': '仙台', 'ブラウブリッツ秋田': '秋田',
  'モンテディオ山形': '山形', 'いわきFC': 'いわき', '栃木シティ': '栃木C',
  'RB大宮アルディージャ': '大宮', '横浜FC': '横浜FC', '湘南ベルマーレ': '湘南',
  'ヴァンフォーレ甲府': '甲府', 'アルビレックス新潟': '新潟', 'カターレ富山': '富山',
  'ジュビロ磐田': '磐田', '藤枝MYFC': '藤枝', '徳島ヴォルティス': '徳島', 'FC今治': '今治',
  'サガン鳥栖': '鳥栖', '大分トリニータ': '大分', 'テゲバジャーロ宮崎': '宮崎',
  '福島ユナイテッドFC': '福島', '栃木SC': '栃木SC', 'ザスパ群馬': '群馬',
  'SC相模原': '相模原', '松本山雅FC': '松本', 'AC長野パルセイロ': '長野',
  'ツエーゲン金沢': '金沢', 'FC岐阜': '岐阜', 'レイラック滋賀FC': '滋賀', 'FC大阪': 'FC大阪',
  '奈良クラブ': '奈良', 'ガイナーレ鳥取': '鳥取', 'レノファ山口FC': '山口',
  'カマタマーレ讃岐': '讃岐', '愛媛FC': '愛媛', '高知ユナイテッドSC': '高知',
  'ギラヴァンツ北九州': '北九州', 'ロアッソ熊本': '熊本', '鹿児島ユナイテッドFC': '鹿児島',
  'FC琉球': '琉球',
};

/// チームの短い名前（定義にないチームは先頭2文字）
String teamShortName(String name) =>
    _shortNames[name] ?? String.fromCharCodes(name.runes.take(2));

/// 所属リーグとして選択できる division（昇降格の対象）
const List<String> selectableDivisions = ['J1', 'J2', 'J3'];

/// 上書き設定を考慮した、チームの現在の所属 division を返す
///
/// [overrides] はチーム名 → division の上書きマップ（アプリ上での昇降格の反映）。
/// 日本代表（national）や不正な値は上書きされず、デフォルトの division を返す。
String effectiveDivision(TeamInfo team, Map<String, String> overrides) {
  final overridden = overrides[team.name];
  if (overridden != null &&
      team.division != 'national' &&
      selectableDivisions.contains(overridden)) {
    return overridden;
  }
  return team.division;
}

/// チーム名 → TeamInfo の検索マップ（高速ルックアップ用）
final Map<String, TeamInfo> teamInfoByName = {
  for (final team in allTeamInfoList) team.name: team,
};

/// division でチーム名リストを取得するヘルパー
List<String> _teamNamesByDivision(String division) =>
    allTeamInfoList
        .where((t) => t.division == division)
        .map((t) => t.name)
        .toList();

/// J1リーグのチーム名リスト
List<String> get j1Teams => _teamNamesByDivision('J1');

/// J2リーグのチーム名リスト
List<String> get j2Teams => _teamNamesByDivision('J2');

/// J3リーグのチーム名リスト
List<String> get j3Teams => _teamNamesByDivision('J3');

/// My Clubのデフォルト選択肢（日本代表）
List<String> get defaultMyClubs =>
    allTeamInfoList
        .where((t) => t.division == 'national')
        .map((t) => t.name)
        .toList();

/// 全対戦相手チームのリスト（J1 + J2 + J3の全60チーム + その他）
/// アルファベット順にソート
List<String> get allOpponentTeams {
  final teams = allTeamInfoList
      .where((t) => t.division != 'national')
      .map((t) => t.name)
      .toSet()
    ..add('その他');
  return teams.toList()..sort();
}
