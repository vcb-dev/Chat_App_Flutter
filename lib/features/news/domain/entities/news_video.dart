class NewsVideo {
  const NewsVideo({required this.id, required this.url, this.posterUrl = ''});

  final String id;
  final String url;

  /// Có thể 404 khi Facebook không có ảnh poster.
  final String posterUrl;
}
