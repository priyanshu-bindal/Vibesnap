import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_icons.dart';
import '../bloc/create_reel_bloc.dart';
import '../bloc/create_reel_event.dart';

class ReelAudioScreen extends StatefulWidget {
  const ReelAudioScreen({super.key});

  @override
  State<ReelAudioScreen> createState() => _ReelAudioScreenState();
}

class _ReelAudioScreenState extends State<ReelAudioScreen> {
  String _selectedAudioId = 'original';
  String _selectedAudioName = 'Original Audio';
  double _originalVolume = 1.0;
  double _musicVolume = 0.5;

  final List<Map<String, String>> _dummyTracks = [
    {'id': '1', 'name': 'Chill Vibes', 'artist': 'LoFi Beats', 'duration': '0:45'},
    {'id': '2', 'name': 'Upbeat Pop', 'artist': 'Pop Star', 'duration': '1:20'},
    {'id': '3', 'name': 'Acoustic Sunrise', 'artist': 'Indie Artist', 'duration': '2:15'},
    {'id': '4', 'name': 'Hip Hop Groove', 'artist': 'DJ Mixer', 'duration': '0:55'},
    {'id': '5', 'name': 'Classical Strings', 'artist': 'Orchestra', 'duration': '1:30'},
  ];

  void _onNext() {
    context.read<CreateReelBloc>().add(AudioSelectedEvent(_selectedAudioId, _selectedAudioName));
    context.push('/create/reel/caption');
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Audio Search coming soon!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Audio'),
        actions: [
          TextButton(
            onPressed: _onNext,
            child: const Text('Next', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              readOnly: true,
              onTap: _showComingSoon,
              decoration: InputDecoration(
                hintText: 'Search audio...',
                prefixIcon: Icon(AppIcons.search),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),

          // Original Audio Option
          ListTile(
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(AppIcons.play, color: theme.colorScheme.onSurface),
            ),
            title: const Text('Original Audio', style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: _selectedAudioId == 'original'
                ? const Icon(Icons.check_circle, color: Color(0xFF6C63FF))
                : null,
            onTap: () {
              setState(() {
                _selectedAudioId = 'original';
                _selectedAudioName = 'Original Audio';
              });
            },
          ),
          
          const Divider(),

          // Dummy Tracks
          Expanded(
            child: ListView.builder(
              itemCount: _dummyTracks.length,
              itemBuilder: (context, index) {
                final track = _dummyTracks[index];
                final isSelected = _selectedAudioId == track['id'];

                return ListTile(
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(AppIcons.music, color: theme.colorScheme.onSurface),
                  ),
                  title: Text(track['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${track['artist']} • ${track['duration']}'),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: Color(0xFF6C63FF))
                      : OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _selectedAudioId = track['id']!;
                              _selectedAudioName = track['name']!;
                            });
                          },
                          child: const Text('Use'),
                        ),
                  onTap: () {
                    setState(() {
                      _selectedAudioId = track['id']!;
                      _selectedAudioName = track['name']!;
                    });
                  },
                );
              },
            ),
          ),

          // Volume Mixer (Bottom)
          Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                )
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Volume Controls', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(AppIcons.mute, size: 20, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 8),
                      const SizedBox(width: 80, child: Text('Original')),
                      Expanded(
                        child: Slider(
                          value: _originalVolume,
                          activeColor: theme.colorScheme.primary,
                          onChanged: (val) => setState(() => _originalVolume = val),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(AppIcons.music, size: 20, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 8),
                      const SizedBox(width: 80, child: Text('Music')),
                      Expanded(
                        child: Slider(
                          value: _musicVolume,
                          activeColor: theme.colorScheme.primary,
                          onChanged: _selectedAudioId == 'original'
                              ? null // Disable music volume if original selected
                              : (val) => setState(() => _musicVolume = val),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
