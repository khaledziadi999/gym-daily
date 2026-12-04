import 'package:flutter/material.dart';
import '../data/daily_plan_data.dart';
import '../data/exercises_data.dart';
import '../models/exercise.dart';
import '../theme/app_theme.dart';
import 'exercise_detail_screen.dart';

class DailyPlanScreen extends StatefulWidget {
  const DailyPlanScreen({super.key});

  @override
  State<DailyPlanScreen> createState() => _DailyPlanScreenState();
}

class _DailyPlanScreenState extends State<DailyPlanScreen> {
  int _selectedDayIndex = 0;
  final Set<String> _completedKeys = {};

  void _toggleCompleted(int dayIndex, String exerciseId) {
    final key = '${dayIndex}_$exerciseId';
    setState(() {
      if (_completedKeys.contains(key)) {
        _completedKeys.remove(key);
      } else {
        _completedKeys.add(key);
      }
    });
  }

  void _resetDayProgress(int dayIndex) {
    setState(() {
      _completedKeys.removeWhere((k) => k.startsWith('${dayIndex}_'));
    });
  }

  @override
  Widget build(BuildContext context) {
    final WorkoutDay currentDay = weeklyWorkoutPlan[_selectedDayIndex];
    final List<Exercise> dayExercises = currentDay.exerciseIds
        .map((id) => getExerciseById(id))
        .whereType<Exercise>()
        .toList();

    final int completedCount = dayExercises
        .where((ex) => _completedKeys.contains('${_selectedDayIndex}_${ex.id}'))
        .length;
    final double progress =
        dayExercises.isEmpty ? 0.0 : completedCount / dayExercises.length;

    return Column(
      children: [
        SizedBox(
          height: 68,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            itemCount: weeklyWorkoutPlan.length,
            itemBuilder: (context, index) {
              final day = weeklyWorkoutPlan[index];
              final isSelected = index == _selectedDayIndex;
              return GestureDetector(
                onTap: () => setState(() => _selectedDayIndex = index),
                child: Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primary : AppTheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? AppTheme.primary : AppTheme.border,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'اليوم ${day.dayNumber}',
                      style: TextStyle(
                        color: isSelected ? Colors.black : AppTheme.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        currentDay.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    if (!currentDay.isRestDay && completedCount > 0)
                      TextButton(
                        onPressed: () => _resetDayProgress(_selectedDayIndex),
                        child: const Text(
                          'إعادة تعيين',
                          style: TextStyle(color: AppTheme.accent, fontSize: 12),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  currentDay.focusMuscles,
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (!currentDay.isRestDay) ...[
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'الإنجاز: $completedCount من ${dayExercises.length} تمارين',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '${(progress * 100).round()}%',
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: AppTheme.surfaceLight,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Expanded(
          child: currentDay.isRestDay
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.hotel_rounded,
                          size: 64,
                          color: AppTheme.primary,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'يوم راحة واستشفاء عضلي',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'العضلات تنمو أثناء الراحة والنوم الجيد. احرص على شرب الماء الكافي، تناول البروتين، والمشي الخفيف إن أمكن.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  itemCount: dayExercises.length,
                  itemBuilder: (context, index) {
                    final ex = dayExercises[index];
                    final isDone = _completedKeys
                        .contains('${_selectedDayIndex}_${ex.id}');

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExerciseDetailScreen(
                              exercise: ex,
                              isCompleted: isDone,
                              onToggleComplete: () =>
                                  _toggleCompleted(_selectedDayIndex, ex.id),
                            ),
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDone ? AppTheme.primary : AppTheme.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () =>
                                  _toggleCompleted(_selectedDayIndex, ex.id),
                              borderRadius: BorderRadius.circular(20),
                              child: Icon(
                                isDone
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: isDone
                                    ? AppTheme.primary
                                    : AppTheme.textSecondary,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ex.nameAr,
                                    style: TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      decoration: isDone
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'العضلة: ${ex.primaryMuscle}',
                                    style: const TextStyle(
                                      color: AppTheme.primary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      _miniInfo('${ex.sets} مجموعات'),
                                      const SizedBox(width: 8),
                                      _miniInfo('${ex.reps} تكرار'),
                                      const SizedBox(width: 8),
                                      _miniInfo('🎬 محاكاة HD'),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_left,
                              color: AppTheme.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _miniInfo(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
      ),
    );
  }
}
