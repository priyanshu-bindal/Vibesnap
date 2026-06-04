import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';

class MainShellScreen extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainShellScreen({
    super.key,
    required this.navigationShell,
  });

  void _onTabTapped(BuildContext context, int index) {
    if (index == 2) {
      // Intercept the Create tab — show modal instead
      _showCreateModal(context);
      return; // Don't update navigationShell branch
    }
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  void _showCreateModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const CreateOptionsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => _onTabTapped(context, index),
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: [
          BottomNavigationBarItem(
            icon: Icon(AppIcons.homeOutline),
            activeIcon: Icon(AppIcons.homeFilled),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(AppIcons.exploreOutline),
            activeIcon: Icon(AppIcons.exploreFilled),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.add_circle_outline,
              size: 28,
            ),
            label: 'Create',
          ),
          BottomNavigationBarItem(
            icon: Icon(AppIcons.reelsOutline),
            activeIcon: Icon(AppIcons.reelsFilled),
            label: 'Reels',
          ),
          BottomNavigationBarItem(
            icon: Icon(AppIcons.profileOutline),
            activeIcon: Icon(AppIcons.profileFilled),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class CreateOptionsSheet extends StatelessWidget {
  const CreateOptionsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          ListTile(
            leading: Icon(AppIcons.createPost),
            title: const Text('Post'),
            onTap: () {
              Navigator.pop(context);
              context.push('/create/post');
            },
          ),
          ListTile(
            leading: Icon(AppIcons.play),
            title: const Text('Reel'),
            onTap: () {
              Navigator.pop(context);
              context.push('/create/reel');
            },
          ),
          ListTile(
            leading: Icon(AppIcons.camera),
            title: const Text('Story'),
            onTap: () {
              Navigator.pop(context);
              context.push('/create/story');
            },
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }
}
