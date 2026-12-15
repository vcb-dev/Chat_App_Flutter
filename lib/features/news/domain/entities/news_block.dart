class NewsBlock {
  const NewsBlock.paragraph(this.text)
    : type = NewsBlockType.paragraph,
      imageId = null,
      videoId = null,
      caption = '';

  const NewsBlock.heading(this.text)
    : type = NewsBlockType.heading,
      imageId = null,
      videoId = null,
      caption = '';

  const NewsBlock.image({required this.imageId, this.caption = ''})
    : type = NewsBlockType.image,
      videoId = null,
      text = null;

  /// Video kéo từ Facebook; [videoId] trỏ vào `NewsPost.videos`.
  const NewsBlock.video({required this.videoId})
    : type = NewsBlockType.video,
      imageId = null,
      text = null,
      caption = '';

  final NewsBlockType type;
  final String? text;
  final String? imageId;
  final String? videoId;
  final String caption;

  Map<String, dynamic> toJson() {
    return switch (type) {
      NewsBlockType.paragraph => {'type': 'paragraph', 'text': text ?? ''},
      NewsBlockType.heading => {'type': 'heading', 'text': text ?? ''},
      NewsBlockType.image => {
        'type': 'image',
        'imageId': imageId ?? '',
        'caption': caption,
      },
      NewsBlockType.video => {'type': 'video', 'videoId': videoId ?? ''},
    };
  }
}

enum NewsBlockType { paragraph, heading, image, video }
