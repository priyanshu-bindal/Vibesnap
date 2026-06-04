import 'package:flutter/material.dart';
import '../widgets/stories_bar.dart';
import '../widgets/post_card.dart';
import '../widgets/post_card_skeleton.dart';

class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({super.key});

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Simulate network delay
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('VibeSnap', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
        ],
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _isLoading = true;
          });
          await Future.delayed(const Duration(seconds: 2));
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
        },
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: StoriesBar(),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (_isLoading) {
                    return const PostCardSkeleton();
                  }
                  return PostCard(index: index);
                },
                childCount: _isLoading ? 3 : 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
