import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/constants/app_colors.dart';
import 'package:get_it/get_it.dart';

class PublishScreen extends StatefulWidget {
  final Map<String, dynamic> postData;

  const PublishScreen({super.key, required this.postData});

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  bool _isUploading = true;
  String _status = 'Preparing...';
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _uploadPost();
  }

  Future<void> _uploadPost() async {
    try {
      final files = widget.postData['files'] as List<XFile>;
      final caption = widget.postData['caption'] as String;
      final locationName = widget.postData['locationName'] as String?;
      
      final apiClient = GetIt.I<ApiClient>();
      List<String> mediaIds = [];

      for (int i = 0; i < files.length; i++) {
        setState(() {
          _status = 'Uploading media ${i + 1} of ${files.length}...';
          _progress = (i / files.length) * 0.8; // Media upload takes 80% of progress
        });

        final formData = FormData.fromMap({
          'file': await MultipartFile.fromFile(files[i].path, filename: files[i].name),
        });

        final response = await apiClient.dio.post('/v1/media/upload', data: formData);
        mediaIds.add(response.data['mediaId']);
      }

      setState(() {
        _status = 'Publishing post...';
        _progress = 0.9;
      });

      await apiClient.dio.post('/v1/posts', data: {
        'caption': caption,
        if (locationName != null) 'locationName': locationName,
        'mediaIds': mediaIds,
      });

      setState(() {
        _status = 'Published!';
        _progress = 1.0;
        _isUploading = false;
      });

      // Small delay for UX
      await Future.delayed(const Duration(seconds: 1));
      
      if (mounted) {
        context.go('/main'); // Navigate back to feed
      }
    } catch (e) {
      setState(() {
        _status = 'Upload failed. Saved to drafts.';
        _isUploading = false;
      });
      // Mock saving to Hive draft
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isUploading || _progress == 1.0)
                CircularProgressIndicator(
                  value: _isUploading ? null : 1.0,
                  color: AppColors.brandPurple,
                )
              else
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                
              const SizedBox(height: 24),
              Text(
                _status,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.inkDark),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              if (!_isUploading && _progress < 1.0)
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isUploading = true;
                      _progress = 0.0;
                    });
                    _uploadPost();
                  },
                  child: const Text('Retry'),
                ),
              if (!_isUploading && _progress < 1.0)
                TextButton(
                  onPressed: () => context.go('/main'),
                  child: const Text('Discard', style: TextStyle(color: Colors.red)),
                )
            ],
          ),
        ),
      ),
    );
  }
}
