import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:lottie/lottie.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/network/api_client.dart';
import '../bloc/post_bloc.dart';
import '../bloc/post_event.dart';
import '../bloc/post_state.dart';
import '../../data/models/post_model.dart';
import '../widgets/stories_bar.dart';
import '../widgets/post_card.dart';
import '../widgets/post_card_skeleton.dart';
import '../../../stories/presentation/bloc/stories_feed_bloc.dart';
import '../../../stories/presentation/bloc/stories_feed_event.dart';
import '../../../../core/di/injection_container.dart' as di;
import 'package:go_router/go_router.dart';

class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({super.key});

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  final PagingController<String?, PostModel> _pagingController = PagingController(firstPageKey: null);
  late PostBloc _postBloc;

  @override
  void initState() {
    super.initState();
    _postBloc = PostBloc(apiClient: GetIt.I<ApiClient>());
    
    _pagingController.addPageRequestListener((pageKey) {
      _postBloc.add(FetchFeedEvent());
    });

    _postBloc.stream.listen((state) {
      if (state is PostLoaded) {
        if (state.nextCursor == null) {
          _pagingController.appendLastPage(state.posts);
        } else {
          // Calculate only new items if we want, but since PostBloc keeps state of ALL posts,
          // we must just update the paginated list or replace it.
          // Wait, PostBloc keeps a list of _all_ posts. PagingController also keeps a list.
          // It's better to let PagingController handle the list. 
          // Since PostBloc currently returns the FULL list, we just update the controller's item list.
          _pagingController.value = PagingState(
            nextPageKey: state.nextCursor,
            error: null,
            itemList: state.posts,
          );
        }
      } else if (state is PostError) {
        _pagingController.error = state.message;
      }
    });
  }

  @override
  void dispose() {
    _pagingController.dispose();
    _postBloc.close();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    _postBloc.add(RefreshFeedEvent());
    // Wait for the bloc to load the new data
    await _postBloc.stream.firstWhere((state) => state is PostLoaded || state is PostError);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _postBloc),
        BlocProvider(create: (_) => di.sl<StoriesFeedBloc>()..add(FetchStoriesFeedEvent())),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('VibeSnap', style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_none),
              onPressed: () {
                context.push('/notifications');
              },
            ),
          ],
          backgroundColor: Theme.of(context).colorScheme.surface,
          elevation: 0,
          scrolledUnderElevation: 1,
        ),
        body: RefreshIndicator(
          onRefresh: _onRefresh,
          // We can use custom Lottie refresh indicator conceptually, but sticking to standard for now 
          // unless a custom package is required, UIUX mentions custom Lottie pull-to-refresh.
          child: CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: StoriesBar(),
                ),
              ),
              PagedSliverList<String?, PostModel>(
                pagingController: _pagingController,
                builderDelegate: PagedChildBuilderDelegate<PostModel>(
                  itemBuilder: (context, item, index) => PostCard(post: item),
                  firstPageProgressIndicatorBuilder: (_) => const Column(
                    children: [
                      PostCardSkeleton(),
                      PostCardSkeleton(),
                    ],
                  ),
                  newPageProgressIndicatorBuilder: (_) => const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
