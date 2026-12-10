import 'package:chat_app/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:chat_app/features/chat/data/models/message_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> msg(String content, {Object? rich}) => {
    'id': 'm1',
    'roomId': 'r1',
    'authorName': 'Minh',
    'content': content,
    'createdAt': '2026-12-09T02:00:00.000Z',
    'rich': ?rich,
  };

  test('parses sticker rich payload', () {
    final m = MessageModel.fromJson(
      msg('[Sticker]', rich: {'type': 'sticker', 'id': 'cam-on'}),
    ).toEntity();
    expect(m.isSticker, isTrue);
    expect(m.stickerId, 'cam-on');
  });

  test('ignores other rich types', () {
    final m = MessageModel.fromJson(
      msg('[Vị trí]', rich: {'type': 'location', 'lat': 1, 'lng': 2}),
    ).toEntity();
    expect(m.isSticker, isFalse);
  });

  test('detects emoji-only text as big emoji', () {
    bool big(String s) => MessageModel.fromJson(msg(s)).toEntity().isBigEmoji;
    expect(big('👍'), isTrue);
    expect(big('😵‍💫'), isTrue);
    expect(big('❤️❤️'), isTrue);
    expect(big('ok 👍'), isFalse);
    expect(big('123'), isFalse);
    expect(big('[Sticker]'), isFalse);
  });

  test('parses /gifs response and drops items without url', () {
    final gifs = parseGifs({
      'items': [
        {'id': 'g1', 'url': 'https://x/a.gif', 'preview': 'https://x/a_s.gif'},
        {'id': 'g2', 'url': '', 'preview': 'https://x/b.gif'},
        {'id': 'g3', 'url': 'https://x/c.gif'},
      ],
    });
    expect(gifs.map((g) => g.id), ['g1', 'g3']);
    expect(gifs.last.preview, 'https://x/c.gif');
  });
}
