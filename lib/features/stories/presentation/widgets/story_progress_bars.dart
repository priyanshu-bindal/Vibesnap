import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/story_viewer_bloc.dart';
import '../bloc/story_viewer_state.dart';
import '../bloc/story_viewer_event.dart';

class StoryProgressBars extends StatefulWidget {
  final int segmentCount;
  final int currentSegmentIndex;
  final Duration segmentDuration;
  final bool isPaused;

  const StoryProgressBars({
    super.key,
    required this.segmentCount,
    required this.currentSegmentIndex,
    required this.segmentDuration,
    required this.isPaused,
  });

  @override
  State<StoryProgressBars> createState() => _StoryProgressBarsState();
}

class _StoryProgressBarsState extends State<StoryProgressBars> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.segmentDuration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          context.read<StoryViewerBloc>().add(NextSegmentEvent());
        }
      });
    
    if (!widget.isPaused) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(StoryProgressBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Segment changed
    if (oldWidget.currentSegmentIndex != widget.currentSegmentIndex ||
        oldWidget.segmentDuration != widget.segmentDuration) {
      _controller.duration = widget.segmentDuration;
      _controller.reset();
      if (!widget.isPaused) {
        _controller.forward();
      }
    } 
    // Play/Pause changed
    else if (oldWidget.isPaused != widget.isPaused) {
      if (widget.isPaused) {
        _controller.stop();
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: List.generate(widget.segmentCount, (index) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index == widget.segmentCount - 1 ? 0 : 4.0),
              child: _buildBar(index),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBar(int index) {
    // Past segments are filled
    if (index < widget.currentSegmentIndex) {
      return Container(
        height: 3,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(1.5),
        ),
      );
    }
    // Future segments are empty
    else if (index > widget.currentSegmentIndex) {
      return Container(
        height: 3,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(1.5),
        ),
      );
    }
    // Current segment is animated
    else {
      return AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            children: [
              Container(
                height: 3,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _controller.value,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ),
            ],
          );
        },
      );
    }
  }
}
