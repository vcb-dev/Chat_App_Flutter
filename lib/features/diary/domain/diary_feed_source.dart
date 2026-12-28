/// Tab Bảng tin Nhật ký — khớp `source` query của BE (`NewsSourceKind`).
enum DiaryFeedSource {
  github('github', 'GitHub'),
  facebook('facebook', 'Facebook');

  const DiaryFeedSource(this.apiValue, this.tabLabel);

  final String apiValue;
  final String tabLabel;
}