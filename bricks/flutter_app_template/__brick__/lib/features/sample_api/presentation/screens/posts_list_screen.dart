import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:{{package_name}}/features/sample_api/domain/entities/post.dart';
import 'package:{{package_name}}/features/sample_api/presentation/providers/sample_api_providers.dart';
import 'package:{{package_name}}/features/sample_api/presentation/widgets/post_item_card.dart';
import 'package:{{package_name}}/features/sample_api/presentation/widgets/create_post_dialog.dart';

class PostsListScreen extends ConsumerWidget {
  const PostsListScreen({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(postsNotifierProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Sample - Posts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(postsNotifierProvider.notifier).refresh();
            },
          ),
        ],
      ),
      body: postsAsync.when(
        data: (posts) => _buildPostsList(context, ref, posts),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildError(context, ref, error),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreatePostDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
  
  Widget _buildPostsList(BuildContext context, WidgetRef ref, List<Post> posts) {
    if (posts.isEmpty) {
      return const Center(
        child: Text('No posts available'),
      );
    }
    
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(postsNotifierProvider.notifier).refresh();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: posts.length,
        itemBuilder: (context, index) {
          final post = posts[index];
          return PostItemCard(
            post: post,
            onTap: () => _navigateToPostDetail(context, post),
            onEdit: () => _showEditPostDialog(context, ref, post),
            onDelete: () => _confirmDelete(context, ref, post),
          );
        },
      ),
    );
  }
  
  Widget _buildError(BuildContext context, WidgetRef ref, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading posts',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(postsNotifierProvider.notifier).refresh();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
  
  void _navigateToPostDetail(BuildContext context, Post post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PostDetailScreen(postId: post.id),
      ),
    );
  }
  
  void _showCreatePostDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => CreatePostDialog(
        onSave: (title, body) async {
          final post = Post(
            id: 0,
            userId: 1,
            title: title,
            body: body,
          );
          await ref.read(postsNotifierProvider.notifier).createPost(post);
        },
      ),
    );
  }
  
  void _showEditPostDialog(BuildContext context, WidgetRef ref, Post post) {
    showDialog(
      context: context,
      builder: (_) => CreatePostDialog(
        title: 'Edit Post',
        initialTitle: post.title,
        initialBody: post.body,
        onSave: (title, body) async {
          final updatedPost = post.copyWith(
            title: title,
            body: body,
          );
          await ref.read(postsNotifierProvider.notifier).updatePost(updatedPost);
        },
      ),
    );
  }
  
  void _confirmDelete(BuildContext context, WidgetRef ref, Post post) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Post'),
        content: Text('Are you sure you want to delete "${post.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(postsNotifierProvider.notifier).deletePost(post.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Post deleted')),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class PostDetailScreen extends ConsumerWidget {
  final int postId;
  
  const PostDetailScreen({
    super.key,
    required this.postId,
  });
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postAsync = ref.watch(postProvider(postId));
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Detail'),
      ),
      body: postAsync.when(
        data: (post) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                post.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'User ID: ${post.userId}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              Text(
                post.body,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text('Error: $error'),
        ),
      ),
    );
  }
}