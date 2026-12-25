import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// 別タブで URL を開く
void openExternalUrl(String url) {
  web.window.open(url, '_blank', 'noopener,noreferrer');
}

/// ファイル選択ダイアログを開いて中身を文字列で返す（キャンセル時は null）
///
/// ブラウザの制約で、ボタンのタップから直接（await を挟まずに）呼ぶこと。
Future<String?> pickTextFile({required String accept}) {
  final completer = Completer<String?>();
  final input = web.document.createElement('input') as web.HTMLInputElement
    ..type = 'file'
    ..accept = accept
    ..style.display = 'none';
  web.document.body!.append(input);

  void finish(String? text, [Object? error]) {
    input.remove();
    if (completer.isCompleted) return;
    // JS のコールバックから Dart のイベントループへ戻してから完了させる
    scheduleMicrotask(() {
      if (error != null) {
        completer.completeError(error);
      } else {
        completer.complete(text);
      }
    });
  }

  input.addEventListener('cancel', (web.Event _) {
    finish(null);
  }.toJS);
  input.addEventListener('change', (web.Event _) {
    final files = input.files;
    if (files == null || files.length == 0) {
      finish(null);
      return;
    }
    final reader = web.FileReader();
    reader.addEventListener('load', (web.Event _) {
      finish((reader.result as JSString).toDart);
    }.toJS);
    reader.addEventListener('error', (web.Event _) {
      finish(null, Exception('ファイルの読み込みに失敗しました'));
    }.toJS);
    reader.readAsText(files.item(0)!);
  }.toJS);

  input.click();
  return completer.future;
}

/// 文字列をファイルとしてダウンロードする
void downloadTextFile(String fileName, String content) {
  final blob = web.Blob(
    [content.toJS].toJS,
    web.BlobPropertyBag(type: 'application/json'),
  );
  final url = web.URL.createObjectURL(blob);
  web.document.createElement('a') as web.HTMLAnchorElement
    ..href = url
    ..setAttribute('download', fileName)
    ..click();
  web.URL.revokeObjectURL(url);
}
