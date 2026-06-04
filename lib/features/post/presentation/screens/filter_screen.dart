import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

class FilterScreen extends StatefulWidget {
  final List<XFile> files;

  const FilterScreen({super.key, required this.files});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  int _currentIndex = 0;
  double _intensity = 1.0;
  
  // Basic list of filters: Normal + a few colored tints as a simple implementation of ColorFiltered
  final List<Color> _filters = [
    Colors.transparent,
    Colors.brown.withOpacity(0.3),
    Colors.blue.withOpacity(0.2),
    Colors.purple.withOpacity(0.2),
    Colors.yellow.withOpacity(0.2),
    Colors.grey.withOpacity(0.5),
  ];
  
  final List<String> _filterNames = [
    'Normal',
    'Sepia',
    'Cool',
    'Vibe',
    'Warm',
    'B&W',
  ];

  late List<int> _selectedFilters;

  @override
  void initState() {
    super.initState();
    _selectedFilters = List.filled(widget.files.length, 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filters', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: () {
              // Pass both files and their selected filter indices/intensities to the next screen
              context.push('/post/caption', extra: widget.files);
            },
            child: const Text('Next', style: TextStyle(color: AppColors.brandPurple, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              itemCount: widget.files.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final filterColor = _filters[_selectedFilters[index]];
                
                return ColorFiltered(
                  colorFilter: filterColor == Colors.transparent 
                      ? const ColorFilter.mode(Colors.transparent, BlendMode.multiply)
                      : ColorFilter.mode(filterColor.withOpacity(_intensity * filterColor.opacity), BlendMode.color),
                  child: Image.file(
                    File(widget.files[index].path),
                    fit: BoxFit.contain,
                  ),
                );
              },
            ),
          ),
          if (widget.files.length > 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.files.length,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentIndex == index ? AppColors.brandPurple : AppColors.mutedGray,
                    ),
                  ),
                ),
              ),
            ),
          // Intensity Slider
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
            child: Row(
              children: [
                const Icon(Icons.brightness_low, color: AppColors.inkMid),
                Expanded(
                  child: Slider(
                    value: _intensity,
                    min: 0.0,
                    max: 1.0,
                    activeColor: AppColors.brandPurple,
                    onChanged: (val) {
                      setState(() {
                        _intensity = val;
                      });
                    },
                  ),
                ),
                const Icon(Icons.brightness_high, color: AppColors.inkMid),
              ],
            ),
          ),
          // Filter Strip
          Container(
            height: 100,
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              itemBuilder: (context, i) {
                final isSelected = _selectedFilters[_currentIndex] == i;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedFilters[_currentIndex] = i;
                    });
                  },
                  child: Container(
                    width: 72,
                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Column(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected ? AppColors.brandPurple : Colors.transparent,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: ColorFiltered(
                              colorFilter: _filters[i] == Colors.transparent 
                                  ? const ColorFilter.mode(Colors.transparent, BlendMode.multiply)
                                  : ColorFilter.mode(_filters[i], BlendMode.color),
                              child: Image.file(
                                File(widget.files[_currentIndex].path),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _filterNames[i],
                          style: AppTextTheme.textTheme.bodySmall?.copyWith(
                            color: isSelected ? AppColors.brandPurple : AppColors.inkMid,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
