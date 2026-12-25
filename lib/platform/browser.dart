/// ブラウザ固有の処理の入口。
///
/// 画面から `package:web` を直接使うと VM 上のウィジェットテストが
/// 読み込めなくなるため、Web 以外では代わりの実装に差し替える。
library;

export 'browser_stub.dart' if (dart.library.js_interop) 'browser_web.dart';
