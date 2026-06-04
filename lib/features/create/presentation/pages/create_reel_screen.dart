import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/constants/app_icons.dart';
import '../bloc/create_reel_bloc.dart';
import '../bloc/create_reel_event.dart';

class CreateReelScreen extends StatefulWidget {
  const CreateReelScreen({super.key});

  @override
  State<CreateReelScreen> createState() => _CreateReelScreenState();
}

class _CreateReelScreenState extends State<CreateReelScreen> with SingleTickerProviderStateMixin {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  
  // Recording State
  bool _isRecording = false;
  int _selectedDuration = 15; // 15, 30, 60
  double _currentProgress = 0.0;
  List<XFile> _recordedSegments = []; // Just holding them for UI. In a real app we'd merge them with ffmpeg.
  
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _initCamera();

    _progressController = AnimationController(
      vsync: this,
      duration: Duration(seconds: _selectedDuration),
    )..addListener(() {
        setState(() {
          _currentProgress = _progressController.value;
        });
        if (_progressController.isCompleted && _isRecording) {
          _stopRecording();
        }
      });
  }

  Future<void> _initCamera() async {
    _cameras = await availableCameras();
    if (_cameras.isNotEmpty) {
      _cameraController = CameraController(
        _cameras.firstWhere((c) => c.lensDirection == CameraLensDirection.back, orElse: () => _cameras.first),
        ResolutionPreset.high,
        enableAudio: true,
      );
      await _cameraController!.initialize();
      if (mounted) setState(() => _isCameraInitialized = true);
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _progressController.dispose();
    super.dispose();
  }

  void _onDurationChanged(int duration) {
    if (_isRecording || _recordedSegments.isNotEmpty) return;
    setState(() {
      _selectedDuration = duration;
      _progressController.duration = Duration(seconds: duration);
    });
  }

  Future<void> _startRecording() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;
    if (_isRecording) return;
    
    try {
      await _cameraController!.startVideoRecording();
      setState(() => _isRecording = true);
      _progressController.forward();
    } catch (e) {
      debugPrint("Error starting recording: $e");
    }
  }

  Future<void> _stopRecording() async {
    if (_cameraController == null || !_isRecording) return;
    
    try {
      final file = await _cameraController!.stopVideoRecording();
      _progressController.stop();
      setState(() {
        _isRecording = false;
        _recordedSegments.add(file);
      });
    } catch (e) {
      debugPrint("Error stopping recording: $e");
    }
  }

  void _onNext() {
    // In a real app we'd merge the segments. For Sprint 4, we pass the first segment
    // or just assume we have 1 segment for simplicity (mock).
    if (_recordedSegments.isNotEmpty) {
      context.read<CreateReelBloc>().add(VideoSelectedEvent(_recordedSegments.first.path));
      context.push('/create/reel/edit');
    }
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final file = await picker.pickVideo(source: ImageSource.gallery);
    if (file != null) {
      final videoPlayerController = VideoPlayerController.file(File(file.path));
      await videoPlayerController.initialize();
      final duration = videoPlayerController.value.duration;
      await videoPlayerController.dispose();

      if (duration.inSeconds > 60) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Video exceeds 60s. Please trim it in the next step.')),
          );
        }
      }

      if (mounted) {
        context.read<CreateReelBloc>().add(VideoSelectedEvent(file.path));
        context.push('/create/reel/edit');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Camera Preview
            if (_isCameraInitialized && _cameraController != null)
              Positioned.fill(
                child: CameraPreview(_cameraController!),
              )
            else
              const Center(child: CircularProgressIndicator(color: Colors.white)),

            // Top Bar
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(AppIcons.close, color: Colors.white, size: 28),
                    onPressed: () => context.pop(),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Camera', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 16),
                        GestureDetector(
                          onTap: _pickFromGallery,
                          child: const Text('Gallery', style: TextStyle(color: Colors.white70)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 48), // Balance for close button
                ],
              ),
            ),

            // Duration Selector & Segment UI
            Positioned(
              bottom: 120,
              left: 0,
              right: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_recordedSegments.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        'Segments: ${_recordedSegments.length}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [15, 30, 60].map((d) {
                      final isSelected = _selectedDuration == d;
                      return GestureDetector(
                        onTap: () => _onDurationChanged(d),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : Colors.black45,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${d}s',
                            style: TextStyle(
                              color: isSelected ? Colors.black : Colors.white,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            // Record Button
            Positioned(
              bottom: 32,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Next button (if segments > 0)
                  if (_recordedSegments.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 32),
                      child: GestureDetector(
                        onTap: () {
                          // Clear segments
                          setState(() {
                            _recordedSegments.clear();
                            _progressController.reset();
                            _currentProgress = 0.0;
                          });
                        },
                        child: const Icon(Icons.close, color: Colors.white, size: 32),
                      ),
                    )
                  else
                    const SizedBox(width: 64),

                  GestureDetector(
                    onLongPressStart: (_) => _startRecording(),
                    onLongPressEnd: (_) => _stopRecording(),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 80,
                          height: 80,
                          child: CircularProgressIndicator(
                            value: _currentProgress,
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFF6584)),
                            backgroundColor: Colors.white30,
                            strokeWidth: 6,
                          ),
                        ),
                        Container(
                          width: 60,
                          height: 60,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        if (_isRecording)
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6584),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                  ),

                  if (_recordedSegments.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: 32),
                      child: GestureDetector(
                        onTap: _onNext,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_forward_ios, color: Colors.black, size: 20),
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 64),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
