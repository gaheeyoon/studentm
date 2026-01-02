import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:studentm/data/repositories/post_repository.dart';

final postRepositoryProvider = Provider((ref) => PostRepository());

final postListProvider = FutureProvider.family<List<Map<String, dynamic>>, String?>((ref, category) async {
  return ref.read(postRepositoryProvider).getPosts(category: category);
});

class PostListPage extends ConsumerWidget {
  final bool isAdmin;
  const PostListPage({super.key, required this.isAdmin});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(postListProvider(null));

    return Scaffold(
      appBar: AppBar(
        title: const Text('게시판'),
      ),
      body: posts.when(
        data: (list) => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final post = list[index];
            final bool isPinned = post['is_pinned'] ?? false;

            return Card(
              elevation: isPinned ? 4 : 1,
              shadowColor: isPinned ? Colors.deepPurple.withOpacity(0.5) : null,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: isPinned ? const BorderSide(color: Color(0xFF6750A4), width: 1) : BorderSide.none,
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Row(
                  children: [
                    if (isPinned)
                      const Padding(
                        padding: EdgeInsets.only(right: 8.0),
                        child: Icon(Icons.push_pin, size: 18, color: Color(0xFF6750A4)),
                      ),
                    Expanded(
                      child: Text(
                        post['title'],
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6750A4).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          post['category'],
                          style: const TextStyle(color: Color(0xFF6750A4), fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        post['created_at'].toString().substring(0, 10),
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      const Spacer(),
                      if (post['attachments'] != null && (post['attachments'] as List).isNotEmpty)
                        const Icon(Icons.attach_file, size: 16, color: Colors.grey),
                    ],
                  ),
                ),
                onTap: () {
                  // Navigate to STU-POST-002 Post Detail
                },
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('에러: $e')),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () {
                // Navigate to ADM-POST-002 Post Write
              },
              child: const Icon(Icons.edit),
            )
          : null,
    );
  }
}
