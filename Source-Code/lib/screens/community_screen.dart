import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../repositories/community_repository.dart';
import '../widgets/community_post_card.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final posts = CommunityRepository.posts;

    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: posts.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 4),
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
        ),
      ),
    );
  }
}
