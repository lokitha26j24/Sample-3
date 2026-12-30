import 'package:flutter_test/flutter_test.dart';
import 'package:servora/services/community_service.dart';
import 'package:servora/storage/community_storage.dart';

void main() {
  late InMemoryCommunityStorage storage;
  late CommunityService service;

  setUp(() {
    storage = InMemoryCommunityStorage();
    service = CommunityService(storage: storage);
  });

  test('validates post title and description', () {
    expect(CommunityService.validateTitle(''), isNotNull);
    expect(CommunityService.validateTitle('Hi'), isNotNull);
    expect(CommunityService.validateTitle('Valid Post Title'), isNull);

    expect(CommunityService.validateDescription(''), isNotNull);
    expect(CommunityService.validateDescription('Too short'), isNotNull);
    expect(
      CommunityService.validateDescription(
        'This is a helpful and sufficiently detailed description.',
      ),
      isNull,
    );
  });

  test('creates and persists a new post ahead of seeded posts', () async {
    final created = await service.createPost(
      title: 'PAN Card correction experience',
      description: 'Sharing tips to avoid rejection during PAN correction.',
      category: 'Identity Services',
      authorName: 'Asha Rao',
    );

    final all = await service.getAllPosts();
    expect(all.first.id, created.id);
    expect(all.first.title, 'PAN Card correction experience');
    expect(all.length, greaterThan(1));
  });
}
