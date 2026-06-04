import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../bloc/search_bloc.dart';

class SearchResultsScreen extends StatelessWidget {
  const SearchResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => di.sl<SearchBloc>(),
      child: const SearchResultsView(),
    );
  }
}

class SearchResultsView extends StatefulWidget {
  const SearchResultsView({super.key});

  @override
  State<SearchResultsView> createState() => _SearchResultsViewState();
}

class _SearchResultsViewState extends State<SearchResultsView> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.onSurface),
          onPressed: () => context.pop(),
        ),
        titleSpacing: 0,
        title: Container(
          height: 44,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
          ),
          child: TextField(
            controller: _searchController,
            autofocus: true,
            style: const TextStyle(fontSize: 15),
            decoration: InputDecoration(
              hintText: 'Search',
              hintStyle: TextStyle(color: Colors.grey.shade600, fontSize: 15),
              prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
              suffixIcon: IconButton(
                icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                onPressed: () {
                  _searchController.clear();
                  context.read<SearchBloc>().add(const SearchQueryChanged(''));
                },
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onChanged: (val) {
              context.read<SearchBloc>().add(SearchQueryChanged(val));
            },
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).colorScheme.onSurface,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Theme.of(context).colorScheme.onSurface,
          indicatorWeight: 1,
          tabs: const [
            Tab(text: 'Top'),
            Tab(text: 'Accounts'),
            Tab(text: 'Tags'),
            Tab(text: 'Places'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildResultsList(context),
          _buildResultsList(context), // Mocking same for all tabs for now
          _buildResultsList(context),
          _buildResultsList(context),
        ],
      ),
    );
  }

  Widget _buildResultsList(BuildContext context) {
    return BlocBuilder<SearchBloc, SearchState>(
      builder: (context, state) {
        if (state is SearchInitial) {
          return Center(
            child: Text(
              'Search for users, tags, or places',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          );
        } else if (state is SearchLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is SearchError) {
          return Center(child: Text(state.message));
        } else if (state is SearchLoaded) {
          if (state.users.isEmpty && state.tags.isEmpty && state.places.isEmpty) {
            return Center(
              child: Text(
                'No results found',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            );
          }

          return ListView.builder(
            itemCount: state.users.length + state.tags.length + state.places.length,
            itemBuilder: (context, index) {
              if (index < state.users.length) {
                final user = state.users[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: user.profilePicture != null ? CachedNetworkImageProvider(user.profilePicture!) : null,
                    child: user.profilePicture == null ? const Icon(Icons.person) : null,
                  ),
                  title: Text(user.username, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text(user.bio ?? '', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  onTap: () {
                    // Navigate to user profile
                  },
                );
              }
              int tagIndex = index - state.users.length;
              if (tagIndex < state.tags.length) {
                final tag = state.tags[tagIndex];
                return ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.transparent,
                    child: Icon(Icons.tag, color: Colors.grey),
                  ),
                  title: Text(tag, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  onTap: () {},
                );
              }
              int placeIndex = tagIndex - state.tags.length;
              if (placeIndex >= 0 && placeIndex < state.places.length) {
                final place = state.places[placeIndex];
                return ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.transparent,
                    child: Icon(Icons.location_on, color: Colors.grey),
                  ),
                  title: Text(place, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  onTap: () {},
                );
              }
              return const SizedBox.shrink();
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
