import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

class CaptionScreen extends StatefulWidget {
  final List<XFile> files;

  const CaptionScreen({super.key, required this.files});

  @override
  State<CaptionScreen> createState() => _CaptionScreenState();
}

class _CaptionScreenState extends State<CaptionScreen> {
  final TextEditingController _captionController = TextEditingController();
  final String _locationName = '';
  
  final List<String> _suggestedHashtags = ['#vibe', '#photography', '#art', '#travel', '#daily'];

  void _addHashtag(String tag) {
    final text = _captionController.text;
    _captionController.text = text.isEmpty ? tag : '$text $tag';
    _captionController.selection = TextSelection.fromPosition(TextPosition(offset: _captionController.text.length));
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Post', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: () {
              // Pass data to publish screen
              context.push('/post/publish', extra: {
                'files': widget.files,
                'caption': _captionController.text,
                'locationName': _locationName.isEmpty ? null : _locationName,
              });
            },
            child: const Text('Share', style: TextStyle(color: AppColors.brandPurple, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with thumbnail and caption
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.file(
                      File(widget.files.first.path),
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _captionController,
                      maxLength: 2200,
                      maxLines: 4,
                      minLines: 1,
                      decoration: const InputDecoration(
                        hintText: 'Write a caption...',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            
            // Hashtag Suggestions
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                itemCount: _suggestedHashtags.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ActionChip(
                      label: Text(_suggestedHashtags[index], style: const TextStyle(color: AppColors.brandPurple)),
                      backgroundColor: AppColors.brandPurple.withOpacity(0.1),
                      side: BorderSide.none,
                      onPressed: () => _addHashtag(_suggestedHashtags[index]),
                    ),
                  );
                },
              ),
            ),
            const Divider(),

            // Add Location
            ListTile(
              leading: const Icon(Icons.location_on_outlined, color: AppColors.inkDark),
              title: const Text('Add Location'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // Mock location picker
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location picker not implemented')));
              },
            ),
            const Divider(),

            // Tag People
            ListTile(
              leading: const Icon(Icons.person_outline, color: AppColors.inkDark),
              title: const Text('Tag People'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // Mock tag people
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tag people not implemented')));
              },
            ),
            const Divider(),
            
            // Advanced Settings
            ListTile(
              title: const Text('Advanced Settings', style: TextStyle(color: AppColors.inkMid)),
              trailing: const Icon(Icons.chevron_right, color: AppColors.inkMid),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}
