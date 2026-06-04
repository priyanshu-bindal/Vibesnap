import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../bloc/explore_bloc.dart';
import '../widgets/explore_grid_item.dart';
import '../widgets/explore_search_bar.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => di.sl<ExploreBloc>()..add(const FetchExploreGridEvent()),
      child: const ExploreView(),
    );
  }
}

class ExploreView extends StatefulWidget {
  const ExploreView({super.key});

  @override
  State<ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<ExploreView> {
  final List<String> _categories = ['All', 'Photos', 'Reels', 'Travel', 'Food', 'Style'];
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: ExploreSearchBar(),
            ),
            
            // Categories
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final isSelected = _selectedIndex == index;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                    child: ChoiceChip(
                      label: Text(
                        _categories[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 14,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: Theme.of(context).colorScheme.primary,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      onSelected: (selected) {
                        if (selected && _selectedIndex != index) {
                          setState(() => _selectedIndex = index);
                          context.read<ExploreBloc>().add(FetchExploreGridEvent(category: _categories[index]));
                        }
                      },
                    ),
                  );
                },
              ),
            ),
            
            // Grid
            Expanded(
              child: BlocBuilder<ExploreBloc, ExploreState>(
                builder: (context, state) {
                  if (state is ExploreLoading || state is ExploreInitial) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is ExploreError) {
                    return Center(child: Text(state.message));
                  } else if (state is ExploreLoaded) {
                    return RefreshIndicator(
                      onRefresh: () async {
                        context.read<ExploreBloc>().add(RefreshExploreGridEvent());
                      },
                      child: GridView.custom(
                        padding: const EdgeInsets.only(top: 2),
                        gridDelegate: SliverQuiltedGridDelegate(
                          crossAxisCount: 3,
                          mainAxisSpacing: 2,
                          crossAxisSpacing: 2,
                          repeatPattern: QuiltedGridRepeatPattern.inverted,
                          pattern: const [
                            QuiltedGridTile(2, 2), // Featured
                            QuiltedGridTile(1, 1),
                            QuiltedGridTile(1, 1),
                            QuiltedGridTile(1, 1),
                            QuiltedGridTile(1, 1),
                            QuiltedGridTile(1, 1),
                          ],
                        ),
                        childrenDelegate: SliverChildBuilderDelegate(
                          (context, index) {
                            // The QuiltedGridRepeatPattern repeats every 6 items. 
                            // Index 0 in each block of 6 is the 2x2 featured tile.
                            final isFeatured = index % 6 == 0;
                            
                            return ExploreGridItem(
                              post: state.posts[index],
                              isFeatured: isFeatured,
                              onTap: () {
                                // Navigate to post detail when ready
                              },
                            );
                          },
                          childCount: state.posts.length,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
