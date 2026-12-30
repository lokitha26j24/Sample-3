class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.title,
    required this.content,
    required this.authorName,
    required this.authorRole,
    required this.category,
    required this.postedDate,
    required this.repliesCount,
  });

  final String id;
  final String title;
  final String content;
  final String authorName;
  final String authorRole;
  final String category;
  final String postedDate;
  final int repliesCount;
}
