import 'package:flutter/material.dart';
import '../data/exercises_data.dart';
import '../theme/app_theme.dart';

class MusclesGuideScreen extends StatelessWidget {
  final ValueChanged<String> onSelectMuscle;

  const MusclesGuideScreen({super.key, required this.onSelectMuscle});

  @override
  Widget build(BuildContext context) {
    final groups = muscleGroups.where((g) => g != 'الكل').toList();

    final Map<String, IconData> iconsMap = {
      'الصدر': Icons.fitness_center,
      'الظهر': Icons.rowing,
      'الأكتاف': Icons.accessibility_new,
      'الأرجل': Icons.directions_walk,
      'الذراعين': Icons.sports_martial_arts,
      'البطن': Icons.self_improvement,
      'كارديو': Icons.directions_run,
    };

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.15,
      ),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final group = groups[index];
        final count = allExercises.where((e) => e.muscleGroup == group).length;

        return GestureDetector(
          onTap: () => onSelectMuscle(group),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color.fromRGBO(16, 185, 129, 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    iconsMap[group] ?? Icons.fitness_center,
                    color: AppTheme.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  group,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$count تمارين',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
