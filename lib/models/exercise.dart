import 'package:flutter/material.dart';

enum ExerciseAnimationType {
  benchPress,
  inclinePress,
  cableFly,
  latPulldown,
  barbellRow,
  seatedRow,
  overheadPress,
  lateralRaise,
  facePull,
  squat,
  rdl,
  legPress,
  calfRaise,
  bicepCurl,
  hammerCurl,
  tricepPushdown,
  overheadTricep,
  cableCrunch,
  plank,
  inclineWalk,
}

class Exercise {
  final String id;
  final String nameAr;
  final String nameEn;
  final String muscleGroup;
  final String primaryMuscle;
  final List<String> secondaryMuscles;
  final int sets;
  final String reps;
  final int restSeconds;
  final String equipment;
  final String difficulty;
  final List<String> correctFormSteps;
  final List<String> commonMistakes;
  final String breathingTip;
  final IconData icon;
  final ExerciseAnimationType animationType;
  final String phaseEccentricLabel;
  final String phaseConcentricLabel;

  const Exercise({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.muscleGroup,
    required this.primaryMuscle,
    required this.secondaryMuscles,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    required this.equipment,
    required this.difficulty,
    required this.correctFormSteps,
    required this.commonMistakes,
    required this.breathingTip,
    required this.icon,
    required this.animationType,
    required this.phaseEccentricLabel,
    required this.phaseConcentricLabel,
  });
}

class WorkoutDay {
  final int dayNumber;
  final String title;
  final String subtitle;
  final String focusMuscles;
  final bool isRestDay;
  final List<String> exerciseIds;

  const WorkoutDay({
    required this.dayNumber,
    required this.title,
    required this.subtitle,
    required this.focusMuscles,
    this.isRestDay = false,
    required this.exerciseIds,
  });
}
