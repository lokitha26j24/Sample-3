import '../models/community_post.dart';
import '../repositories/community_repository.dart';
import '../storage/community_storage.dart';

class CommunityService {
  CommunityService({CommunityStorage? storage})
    : _storage = storage ?? SqliteCommunityStorage();

  static CommunityService instance = CommunityService();

  final CommunityStorage _storage;

  static String? validateTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter a post title.';
    if (trimmed.length < 5) return 'Title must be at least 5 characters.';
    return null;
  }

  static String? validateDescription(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter a description.';
    if (trimmed.length < 15) {
      return 'Description must be at least 15 characters.';
    }
    return null;
  }

  Future<List<CommunityPost>> getAllPosts() async {
    final saved = await _storage.getPosts();
    return [...saved, ...CommunityRepository.posts];
  }

  Future<CommunityPost> createPost({
    required String title,
    required String description,
    required String category,
    required String authorName,
    String authorRole = 'Citizen',
  }) async {
    final now = DateTime.now();
    final date =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    final post = CommunityPost(
      id: 'post_${now.microsecondsSinceEpoch}',
      title: title.trim(),
      content: description.trim(),
      authorName: authorName.trim().isEmpty ? 'Citizen' : authorName.trim(),
      authorRole: authorRole,
      category: category,
      postedDate: date,
      repliesCount: 0,
    );

    await _storage.insertPost(post);
    return post;
  }
}
