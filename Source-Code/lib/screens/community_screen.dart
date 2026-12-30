import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../models/community_post.dart';
import '../services/community_service.dart';
import '../widgets/community_post_card.dart';
import 'create_post_screen.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  late Future<List<CommunityPost>> _postsFuture;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  void _loadPosts() {
    _postsFuture = CommunityService.instance.getAllPosts();
  }

  Future<void> _openCreatePost() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const CreatePostScreen()),
    );
    if (created == true && mounted) {
      setState(_loadPosts);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreatePost,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Post'),
      ),
      body: SafeArea(
        child: FutureBuilder<List<CommunityPost>>(
          future: _postsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final posts = snapshot.data ?? const [];
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                88,
              ),
              itemCount: posts.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.sm + 4),
              itemBuilder: (context, index) {
                final post = posts[index];
                return CommunityPostCard(
                  post: post,
                  onTap: () {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text('Opened: ${post.title}')),
                      );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
