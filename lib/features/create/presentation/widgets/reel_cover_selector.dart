import 'package:flutter/material.dart';

class ReelCoverSelector extends StatefulWidget {
  final Function(int) onCoverSelected;

  const ReelCoverSelector({super.key, required this.onCoverSelected});

  @override
  State<ReelCoverSelector> createState() => _ReelCoverSelectorState();
}

class _ReelCoverSelectorState extends State<ReelCoverSelector> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Cover', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 5,
            itemBuilder: (context, index) {
              final isSelected = _selectedIndex == index;
              return GestureDetector(
                onTap: () {
                  setState(() => _selectedIndex = index);
                  widget.onCoverSelected(index);
                },
                child: Container(
                  width: 60,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade800,
                    border: isSelected ? Border.all(color: const Color(0xFF6C63FF), width: 3) : null,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Icon(Icons.image, color: Colors.white54, size: 24),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
