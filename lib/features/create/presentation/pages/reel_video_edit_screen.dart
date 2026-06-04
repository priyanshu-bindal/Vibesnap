import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_editor/video_editor.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/create_reel_bloc.dart';
import '../bloc/create_reel_state.dart';
import '../bloc/create_reel_event.dart';

class ReelVideoEditScreen extends StatefulWidget {
  const ReelVideoEditScreen({super.key});

  @override
  State<ReelVideoEditScreen> createState() => _ReelVideoEditScreenState();
}

class _ReelVideoEditScreenState extends State<ReelVideoEditScreen> {
  late VideoEditorController _controller;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<CreateReelBloc>().state;
    if (state is CreateReelVideoSelected) {
      _controller = VideoEditorController.file(
        File(state.path),
        minDuration: const Duration(seconds: 1),
        maxDuration: const Duration(seconds: 60),
      );
      _controller.initialize().then((_) {
        if (mounted) setState(() {});
      }).catchError((e) {
        debugPrint("Error initializing video editor: $e");
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _exportAndProceed() async {
    setState(() => _isExporting = true);
    
    // In a real application we would export the trimmed/cropped video using _controller.exportVideo()
    // For Sprint 4, we will mock the export by just passing the original file and proceeding.
    // video_editor's export requires FFmpeg which is heavy to run on dev environment sometimes.
    
    await Future.delayed(const Duration(milliseconds: 800)); // Mock export delay
    
    if (mounted) {
      final state = context.read<CreateReelBloc>().state;
      if (state is CreateReelVideoSelected) {
        context.read<CreateReelBloc>().add(VideoEditedEvent(File(state.path)));
        context.push('/create/reel/audio');
      }
      setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.initialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Toolbar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    onPressed: () => context.pop(),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.rotate_right, color: Colors.white),
                        onPressed: () => _controller.rotate90Degrees(RotateDirection.right),
                      ),
                      IconButton(
                        icon: const Icon(Icons.crop, color: Colors.white),
                        onPressed: () => context.push('/create/reel/crop', extra: _controller), // Not implemented in sprint 4
                      ),
                      const SizedBox(width: 16),
                      _isExporting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : FilledButton(
                              onPressed: _exportAndProceed,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF6C63FF),
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Next'),
                            ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Video Preview
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CropGridViewer.preview(controller: _controller),
                  AnimatedBuilder(
                    animation: _controller.video,
                    builder: (_, __) => AnimatedOpacity(
                      opacity: _controller.isPlaying ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: GestureDetector(
                        onTap: _controller.video.play,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.play_arrow, color: Colors.black),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Trim Timeline
            Container(
              height: 120,
              padding: const EdgeInsets.only(top: 24, bottom: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formatter(_controller.startTrim),
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          formatter(_controller.endTrim),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: TrimSlider(
                      controller: _controller,
                      height: 48,
                      horizontalMargin: 16.0,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String formatter(Duration duration) => [
        duration.inMinutes.remainder(60).toString().padLeft(2, '0'),
        duration.inSeconds.remainder(60).toString().padLeft(2, '0')
      ].join(":");
}
