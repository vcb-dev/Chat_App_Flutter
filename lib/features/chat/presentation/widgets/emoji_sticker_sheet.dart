import 'dart:async';

import 'package:chat_app/core/error/failure.dart';
import 'package:chat_app/features/chat/presentation/providers/chat_controller.dart';
import 'package:chat_app/features/chat/presentation/widgets/sticker_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Cùng danh sách với web (`emojis.ts`, `StickerButton.tsx`).
const _emojis = [
  '😀', '😁', '😂', '🤣', '😊', '😍', '😘', '😜', '🤗', '😎', //
  '🤩', '😇', '🙂', '😉', '😭', '😡', '😱', '😴', '🤔', '🙄',
  '👍', '👎', '👏', '🙏', '💪', '🔥', '✨', '💯', '❤️', '💔',
  '🎉', '🥳', '😅', '😢', '😤', '🤭', '🤫', '😐', '😬', '🤯',
  '👌', '✌️', '🤝', '👋', '🫡', '🌹', '☕', '🍕', '🍺', '✅',
];
const _bigEmojis = [
  '👍', '👎', '❤️', '😂', '😭', '😡', '😍', '🔥', '🎉', '🙏', //
  '👏', '😎', '🤔', '😱', '😴', '💪', '👋', '🤣', '😘', '🤗',
  '🫡', '💯', '✨', '🌹', '🤝', '👌', '🥳', '😤', '😅', '🤩',
];

/// Emoji chèn vào ô nhập (sheet vẫn mở); emoji lớn / sticker / GIF gửi ngay rồi đóng.
Future<void> showEmojiStickerSheet({
  required BuildContext context,
  required void Function(String emoji) onEmoji,
  required void Function(String emoji) onBigEmoji,
  required void Function(String stickerId) onSticker,
  required void Function(String gifUrl) onGif,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) {
      void closeThen(VoidCallback action) {
        Navigator.of(ctx).pop();
        action();
      }

      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: SizedBox(
          height: MediaQuery.sizeOf(ctx).height * 0.55,
          child: DefaultTabController(
            length: 3,
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(text: 'Emoji'),
                    Tab(text: 'Sticker'),
                    Tab(text: 'GIF'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _EmojiGrid(emojis: _emojis, size: 28, onTap: onEmoji),
                      _StickerTab(
                        onSticker: (id) => closeThen(() => onSticker(id)),
                        onBigEmoji: (e) => closeThen(() => onBigEmoji(e)),
                      ),
                      _GifTab(onGif: (url) => closeThen(() => onGif(url))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _EmojiGrid extends StatelessWidget {
  const _EmojiGrid({
    required this.emojis,
    required this.size,
    required this.onTap,
    this.shrinkWrap = false,
  });

  final List<String> emojis;
  final double size;
  final void Function(String emoji) onTap;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return GridView.extent(
      maxCrossAxisExtent: size * 1.8,
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: const EdgeInsets.all(8),
      children: [
        for (final emoji in emojis)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => onTap(emoji),
            child: Center(
              child: Text(emoji, style: TextStyle(fontSize: size)),
            ),
          ),
      ],
    );
  }
}

class _StickerTab extends StatelessWidget {
  const _StickerTab({required this.onSticker, required this.onBigEmoji});

  final void Function(String id) onSticker;
  final void Function(String emoji) onBigEmoji;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        GridView.extent(
          maxCrossAxisExtent: 96,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            for (final item in stickerPack)
              InkWell(
                onTap: () => onSticker(item.id),
                child: Tooltip(
                  message: item.text,
                  child: StickerCard(id: item.id, size: 96),
                ),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
          child: Text(
            'Emoji lớn',
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
        _EmojiGrid(
          emojis: _bigEmojis,
          size: 36,
          onTap: onBigEmoji,
          shrinkWrap: true,
        ),
      ],
    );
  }
}

class _GifTab extends ConsumerStatefulWidget {
  const _GifTab({required this.onGif});

  final void Function(String url) onGif;

  @override
  ConsumerState<_GifTab> createState() => _GifTabState();
}

class _GifTabState extends ConsumerState<_GifTab> {
  String _query = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _query = text.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final gifs = ref.watch(gifSearchProvider(_query));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: TextField(
            onChanged: _onChanged,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              hintText: 'Tìm GIF...',
              prefixIcon: Icon(Icons.search),
              isDense: true,
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: gifs.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                _GifMessage(e is Failure ? e.message : 'Không tải được GIF.'),
            data: (items) => items.isEmpty
                ? const _GifMessage('Không có GIF.')
                : GridView.extent(
                    maxCrossAxisExtent: 140,
                    padding: const EdgeInsets.all(8),
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    children: [
                      for (final gif in items)
                        InkWell(
                          onTap: () => widget.onGif(gif.url),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              gif.preview,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const ColoredBox(
                                color: Color(0xFFF0F2F5),
                                child: Icon(Icons.broken_image_outlined),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _GifMessage extends StatelessWidget {
  const _GifMessage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(text, style: const TextStyle(color: Colors.black54)),
      ),
    );
  }
}
