import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/create_reel_bloc.dart';
import '../bloc/create_reel_event.dart';
import '../bloc/create_reel_state.dart';
import '../widgets/reel_cover_selector.dart';

class ReelCaptionScreen extends StatefulWidget {
  const ReelCaptionScreen({super.key});

  @override
  State<ReelCaptionScreen> createState() => _ReelCaptionScreenState();
}

class _ReelCaptionScreenState extends State<ReelCaptionScreen> {
  final _captionController = TextEditingController();
  bool _allowComments = true;
  String _privacy = 'Everyone';

  final List<String> _dummyHashtags = ['#vibes', '#trending', '#dance', '#comedy', '#life'];

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  void _onPost() {
    final bloc = context.read<CreateReelBloc>();
    bloc.add(CaptionUpdatedEvent(_captionController.text));
    bloc.add(SubmitReelEvent());
  }

  void _showProgressDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return BlocConsumer<CreateReelBloc, CreateReelState>(
          listener: (context, state) {
            if (state is CreateReelSuccess) {
              Navigator.pop(context); // close dialog
              context.go('/reels'); // back to main shell
            } else if (state is CreateReelError) {
              Navigator.pop(context); // close dialog
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed: ${state.message}')),
              );
            }
          },
          builder: (context, state) {
            double progress = 0.0;
            if (state is CreateReelUploading) {
              progress = state.progress;
            }
            return AlertDialog(
              backgroundColor: Theme.of(context).colorScheme.surface,
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: Color(0xFF6C63FF)),
                  const SizedBox(height: 16),
                  const Text('Posting Reel...'),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(value: progress, color: const Color(0xFF6C63FF)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CreateReelBloc, CreateReelState>(
      listener: (context, state) {
        if (state is CreateReelUploading && ModalRoute.of(context)?.isCurrent == true) {
          _showProgressDialog(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('New Reel'),
          actions: [
            TextButton(
              onPressed: _onPost,
              child: const Text('Post', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Preview & Caption
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Video Thumbnail Placeholder
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: BlocBuilder<CreateReelBloc, CreateReelState>(
                      builder: (context, state) {
                        if (state is CreateReelVideoSelected) {
                          // Simplification: In a real app we'd generate a thumbnail using video_thumbnail
                          return const Center(child: Icon(Icons.video_file, color: Colors.grey));
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _captionController,
                      maxLines: 4,
                      maxLength: 2200,
                      decoration: const InputDecoration(
                        hintText: 'Write a caption...',
                        border: InputBorder.none,
                        counterText: '',
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              
              // Hashtags
              SizedBox(
                height: 32,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _dummyHashtags.length,
                  itemBuilder: (context, index) {
                    final tag = _dummyHashtags[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ActionChip(
                        label: Text(tag, style: const TextStyle(fontSize: 12)),
                        onPressed: () {
                          _captionController.text += ' $tag';
                        },
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // Cover Selector
              ReelCoverSelector(
                onCoverSelected: (index) {
                  // Ignore for now, would typically extract frame
                },
              ),

              const SizedBox(height: 24),
              const Divider(),

              // Privacy
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Who can view this reel?'),
                subtitle: Text(_privacy),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (context) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: const Text('Everyone'),
                          onTap: () {
                            setState(() => _privacy = 'Everyone');
                            Navigator.pop(context);
                          },
                        ),
                        ListTile(
                          title: const Text('Followers only'),
                          onTap: () {
                            setState(() => _privacy = 'Followers only');
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Comments Toggle
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Allow comments'),
                activeColor: const Color(0xFF6C63FF),
                value: _allowComments,
                onChanged: (val) => setState(() => _allowComments = val),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
