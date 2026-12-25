/// Web 以外（テスト）用の代わりの実装
library;

void openExternalUrl(String url) =>
    throw UnsupportedError('ブラウザでのみ利用できます');

Future<String?> pickTextFile({required String accept}) =>
    throw UnsupportedError('ブラウザでのみ利用できます');

void downloadTextFile(String fileName, String content) =>
    throw UnsupportedError('ブラウザでのみ利用できます');
