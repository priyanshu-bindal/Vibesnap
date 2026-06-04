import 'package:flutter/material.dart';

class StoryTextOverlayTool extends StatefulWidget {
  final VoidCallback onCancel;
  final Function(String text, TextStyle style) onSave;

  const StoryTextOverlayTool({
    super.key,
    required this.onCancel,
    required this.onSave,
  });

  @override
  State<StoryTextOverlayTool> createState() => _StoryTextOverlayToolState();
}

class _StoryTextOverlayToolState extends State<StoryTextOverlayTool> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  
  Color _selectedColor = Colors.white;
  double _fontSize = 24.0;
  TextAlign _textAlign = TextAlign.center;
  bool _hasBackground = false;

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
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _toggleAlign() {
    setState(() {
      if (_textAlign == TextAlign.left) {
        _textAlign = TextAlign.center;
      } else if (_textAlign == TextAlign.center) {
        _textAlign = TextAlign.right;
      } else {
        _textAlign = TextAlign.left;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.6),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: widget.onCancel,
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          _textAlign == TextAlign.left
                              ? Icons.format_align_left
                              : _textAlign == TextAlign.center
                                  ? Icons.format_align_center
                                  : Icons.format_align_right,
                          color: Colors.white,
                        ),
                        onPressed: _toggleAlign,
                      ),
                      IconButton(
                        icon: Icon(
                          _hasBackground ? Icons.font_download : Icons.font_download_outlined,
                          color: Colors.white,
                        ),
                        onPressed: () {
                          setState(() {
                            _hasBackground = !_hasBackground;
                          });
                        },
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () {
                      if (_controller.text.trim().isNotEmpty) {
                        widget.onSave(
                          _controller.text,
                          TextStyle(
                            color: _hasBackground ? Colors.black : _selectedColor,
                            backgroundColor: _hasBackground ? _selectedColor : Colors.transparent,
                            fontSize: _fontSize,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      } else {
                        widget.onCancel();
                      }
                    },
                    child: const Text(
                      'Done',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: IntrinsicWidth(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    autofocus: true,
                    textAlign: _textAlign,
                    maxLines: null,
                    style: TextStyle(
                      color: _hasBackground ? Colors.black : _selectedColor,
                      backgroundColor: _hasBackground ? _selectedColor : Colors.transparent,
                      fontSize: _fontSize,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Type something...',
                      hintStyle: TextStyle(color: Colors.white54),
                    ),
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: _fontSize,
                      min: 16,
                      max: 64,
                      activeColor: Colors.white,
                      inactiveColor: Colors.white54,
                      onChanged: (value) {
                        setState(() {
                          _fontSize = value;
                        });
                      },
                    ),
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
                          width: 24,
                          height: 24,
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
    );
  }
}
