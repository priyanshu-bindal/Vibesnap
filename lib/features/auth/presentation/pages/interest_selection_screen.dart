import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

class Interest {
  final String label;
  final IconData icon;

  Interest(this.label, this.icon);
}

class InterestSelectionScreen extends StatefulWidget {
  const InterestSelectionScreen({super.key});

  @override
  State<InterestSelectionScreen> createState() => _InterestSelectionScreenState();
}

class _InterestSelectionScreenState extends State<InterestSelectionScreen> {
  final List<Interest> _availableInterests = [
    Interest('Photography', LucideIcons.camera),
    Interest('Travel', LucideIcons.plane),
    Interest('Food', LucideIcons.utensils),
    Interest('Music', LucideIcons.music),
    Interest('Fashion', LucideIcons.shirt),
    Interest('Sports', LucideIcons.dribbble),
    Interest('Art', LucideIcons.palette),
    Interest('Technology', LucideIcons.laptop),
    Interest('Gaming', LucideIcons.gamepad2),
    Interest('Fitness', LucideIcons.dumbbell),
  ];

  final Set<String> _selectedInterests = {};

  void _toggleInterest(String label) {
    setState(() {
      if (_selectedInterests.contains(label)) {
        _selectedInterests.remove(label);
      } else {
        _selectedInterests.add(label);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool canContinue = _selectedInterests.length >= 3;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick Your Interests'),
        centerTitle: true,
        automaticallyImplyLeading: false, // Don't allow going back to email verification
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Select at least 3 interests to personalize your feed.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 2.5,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                ),
                itemCount: _availableInterests.length,
                itemBuilder: (context, index) {
                  final interest = _availableInterests[index];
                  final isSelected = _selectedInterests.contains(interest.label);

                  return GestureDetector(
                    onTap: () => _toggleInterest(interest.label),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.brandPurple.withValues(alpha: 0.15)
                            : theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.brandPurple
                              : theme.dividerColor.withValues(alpha: 0.5),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            interest.icon,
                            color: isSelected
                                ? AppColors.brandPurple
                                : theme.iconTheme.color?.withValues(alpha: 0.7),
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            interest.label,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                              color: isSelected
                                  ? AppColors.brandPurple
                                  : theme.textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: ElevatedButton(
                  onPressed: canContinue ? () => context.go('/onboarding/suggested') : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandPurple,
                    foregroundColor: AppColors.white,
                    disabledBackgroundColor: theme.disabledColor.withValues(alpha: 0.2),
                    disabledForegroundColor: theme.disabledColor,
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Continue (${_selectedInterests.length}/3)',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
