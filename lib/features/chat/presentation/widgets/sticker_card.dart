import 'package:flutter/material.dart';

typedef StickerItem = ({String id, String emoji, String text, Color bg});

/// Bộ sticker dựng sẵn, giống hệt web (`stickerPack.ts`): chỉ `id` được gửi đi.
const stickerPack = <StickerItem>[
  (id: 'ok-nha', emoji: '👌', text: 'Ok nha', bg: Color(0xFFD6F0FF)),
  (id: 'cam-on', emoji: '🙏', text: 'Cảm ơn', bg: Color(0xFFFFE9C7)),
  (id: 'xin-loi', emoji: '🥺', text: 'Xin lỗi', bg: Color(0xFFFFE0E6)),
  (id: 'tuyet-voi', emoji: '🤩', text: 'Tuyệt vời', bg: Color(0xFFFFF3B8)),
  (id: 'dang-ban', emoji: '😵‍💫', text: 'Đang bận', bg: Color(0xFFE6DCFF)),
  (id: 'dang-hop', emoji: '💼', text: 'Đang họp', bg: Color(0xFFDFE7F2)),
  (id: 'cho-chut', emoji: '⏳', text: 'Chờ chút', bg: Color(0xFFFFECCF)),
  (id: 'da-ro', emoji: '🫡', text: 'Đã rõ', bg: Color(0xFFD9F5DF)),
  (id: 'hoan-ho', emoji: '🎉', text: 'Hoan hô', bg: Color(0xFFFFD9EC)),
  (id: 'chao-sang', emoji: '☀️', text: 'Chào buổi sáng', bg: Color(0xFFFFF0B3)),
  (id: 'ngu-ngon', emoji: '😴', text: 'Ngủ ngon', bg: Color(0xFFDCD9FF)),
  (id: 'haha', emoji: '😂', text: 'Haha', bg: Color(0xFFFFEAB0)),
  (id: 'buon-qua', emoji: '😭', text: 'Buồn quá', bg: Color(0xFFD4E9FF)),
  (id: 'gian-roi', emoji: '😡', text: 'Giận rồi', bg: Color(0xFFFFD5D0)),
  (id: 'yeu-qua', emoji: '😍', text: 'Yêu quá', bg: Color(0xFFFFD6E8)),
  (id: 'dong-y', emoji: '👍', text: 'Đồng ý', bg: Color(0xFFD6F5E0)),
  (id: 'khong-nha', emoji: '🙅', text: 'Không nha', bg: Color(0xFFFFE0CF)),
  (id: 'di-an', emoji: '🍜', text: 'Đi ăn thôi', bg: Color(0xFFFFE7C2)),
  (id: 'co-len', emoji: '💪', text: 'Cố lên', bg: Color(0xFFE1F3C8)),
  (id: 'xong-roi', emoji: '✅', text: 'Xong rồi', bg: Color(0xFFD2F2E3)),
  (id: 'chuc-mung', emoji: '🥳', text: 'Chúc mừng', bg: Color(0xFFF6D9FF)),
  (id: 'lam-on', emoji: '🥹', text: 'Làm ơn', bg: Color(0xFFFFE3E3)),
  (id: 'bat-ngo', emoji: '😱', text: 'Bất ngờ chưa', bg: Color(0xFFD9ECFF)),
  (id: 'tam-biet', emoji: '👋', text: 'Tạm biệt', bg: Color(0xFFE8E3D5)),
];

class StickerCard extends StatelessWidget {
  const StickerCard({super.key, required this.id, this.size = 120});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) {
    final item = stickerPack.where((s) => s.id == id).firstOrNull;
    if (item == null) {
      return const Text('[Sticker]', style: TextStyle(color: Colors.black54));
    }
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.06),
      decoration: BoxDecoration(
        color: item.bg,
        borderRadius: BorderRadius.circular(size * 0.18),
      ),
      // Emoji font cao hơn fontSize tuỳ máy → co cả khối cho vừa ô, không tràn.
      child: FittedBox(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(item.emoji, style: TextStyle(fontSize: size * 0.42)),
            SizedBox(height: size * 0.04),
            Text(
              item.text,
              maxLines: 1,
              style: TextStyle(
                fontSize: size * 0.12,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
