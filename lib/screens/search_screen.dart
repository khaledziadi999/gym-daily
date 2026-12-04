import 'package:flutter/material.dart';
import '../data/exercises_data.dart';
import '../models/exercise.dart';
import '../theme/app_theme.dart';
import 'exercise_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final String? initialMuscleGroup;

  const SearchScreen({super.key, this.initialMuscleGroup});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  late String _selectedMuscle;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selectedMuscle = widget.initialMuscleGroup ?? 'الكل';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Exercise> get _filteredExercises {
    return allExercises.where((ex) {
      final matchesMuscle =
          _selectedMuscle == 'الكل' || ex.muscleGroup == _selectedMuscle;
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return matchesMuscle;

      final matchesText = ex.nameAr.toLowerCase().contains(q) ||
          ex.nameEn.toLowerCase().contains(q) ||
          ex.primaryMuscle.toLowerCase().contains(q) ||
          ex.muscleGroup.toLowerCase().contains(q) ||
          ex.equipment.toLowerCase().contains(q);

      return matchesMuscle && matchesText;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _filteredExercises;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _query = val),
            decoration: InputDecoration(
              hintText: 'ابحث عن تمرين، عضلة، أو أداة (مثال: صدر، Squat)...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
          ),
        ),
        SizedBox(
          height: 46,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: muscleGroups.length,
            itemBuilder: (context, index) {
              final group = muscleGroups[index];
              final selected = group == _selectedMuscle;
              return Padding(
                padding: const EdgeInsets.only(left: 8),
                child: ChoiceChip(
                  label: Text(group),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedMuscle = group),
                  selectedColor: AppTheme.primary,
                  backgroundColor: AppTheme.surface,
                  labelStyle: TextStyle(
                    color: selected ? Colors.black : AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  side: BorderSide(
                    color: selected ? AppTheme.primary : AppTheme.border,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Align(
            alignment: Alignment.centerRight,
            child: Text(
              'عدد التمارين المتوفرة: ${results.length}',
              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? const Center(
                  child: Text(
                    'لم يتم العثور على تمارين مطابقة للبحث.',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final ex = results[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExerciseDetailScreen(exercise: ex),
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color.fromRGBO(16, 185, 129, 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(ex.icon, color: AppTheme.primary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ex.nameAr,
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    ex.nameEn,
                                    style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '🎯 ${ex.primaryMuscle}',
                                    style: const TextStyle(
                                      color: AppTheme.primary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${ex.sets} مجموعات × ${ex.reps} تكرار  •  ${ex.difficulty}',
                                    style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 12,
                                    ),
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
}
