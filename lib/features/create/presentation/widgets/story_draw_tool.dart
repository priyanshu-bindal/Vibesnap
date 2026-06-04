import 'package:flutter/material.dart';

class DrawnLine {
  final List<Offset?> points;
  final Color color;
  final double strokeWidth;

  DrawnLine({
    required this.points,
    required this.color,
    required this.strokeWidth,
  });
}

class StoryDrawTool extends StatefulWidget {
  final VoidCallback onClose;
  final Function(List<DrawnLine>) onSave;
  final List<DrawnLine> initialLines;

  const StoryDrawTool({
    super.key,
    required this.onClose,
    required this.onSave,
    this.initialLines = const [],
  });

  @override
  State<StoryDrawTool> createState() => _StoryDrawToolState();
}

class _StoryDrawToolState extends State<StoryDrawTool> {
  List<DrawnLine> _lines = [];
  List<Offset?> _currentLine = [];
  Color _selectedColor = Colors.white;
  double _strokeWidth = 5.0;

  final List<Color> _colors = [
    Colors.white,
    Colors.black,
    const Color(0xFF6200EE), // purple
    const Color(0xFFFF7F50), // coral
    const Color(0xFFFFD700), // yellow
    const Color(0xFF32CD32), // green
  ];

  @override
  void initState() {
    super.initState();
    _lines = List.from(widget.initialLines);
  }

  void _onPanStart(DragStartDetails details) {
    setState(() {
      _currentLine = [details.localPosition];
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _currentLine.add(details.localPosition);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() {
      _currentLine.add(null);
      _lines.add(DrawnLine(
        points: List.from(_currentLine),
        color: _selectedColor,
        strokeWidth: _strokeWidth,
      ));
      _currentLine.clear();
    });
  }

  void _undo() {
    if (_lines.isNotEmpty) {
      setState(() {
        _lines.removeLast();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onPanStart: _onPanStart,
          onPanUpdate: _onPanUpdate,
          onPanEnd: _onPanEnd,
          child: CustomPaint(
            painter: _DrawingPainter(
              lines: _lines,
              currentLine: _currentLine,
              currentColor: _selectedColor,
              currentStrokeWidth: _strokeWidth,
            ),
            size: Size.infinite,
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 16,
          right: 16,
          child: IconButton(
            icon: const Icon(Icons.check, color: Colors.white, size: 32),
            onPressed: () {
              widget.onSave(_lines);
              widget.onClose();
            },
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: MediaQuery.of(context).padding.bottom + 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Slider(
                value: _strokeWidth,
                min: 3,
                max: 20,
                activeColor: Colors.white,
                inactiveColor: Colors.white54,
                onChanged: (value) {
                  setState(() {
                    _strokeWidth = value;
                  });
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.undo, color: Colors.white),
                      onPressed: _undo,
                    ),
                    Row(
                      children: _colors.map((color) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedColor = color;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _selectedColor == color ? Colors.blue : Colors.white24,
                                width: 2,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DrawingPainter extends CustomPainter {
  final List<DrawnLine> lines;
  final List<Offset?> currentLine;
  final Color currentColor;
  final double currentStrokeWidth;

  _DrawingPainter({
    required this.lines,
    required this.currentLine,
    required this.currentColor,
    required this.currentStrokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final line in lines) {
      final paint = Paint()
        ..color = line.color
        ..strokeWidth = line.strokeWidth
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
        
      _paintLine(canvas, line.points, paint);
    }

    if (currentLine.isNotEmpty) {
      final paint = Paint()
        ..color = currentColor
        ..strokeWidth = currentStrokeWidth
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
        
      _paintLine(canvas, currentLine, paint);
    }
  }

  void _paintLine(Canvas canvas, List<Offset?> points, Paint paint) {
    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
