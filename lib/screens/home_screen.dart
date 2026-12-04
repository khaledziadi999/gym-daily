import 'package:flutter/material.dart';
import 'daily_plan_screen.dart';
import 'search_screen.dart';
import 'muscles_guide_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String? _selectedMuscleForSearch;

  void _openMuscleInSearch(String muscleGroup) {
    setState(() {
      _selectedMuscleForSearch = muscleGroup;
      _currentIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'البرنامج اليومي (v3)',
      'البحث ومكتبة التمارين',
      'دليل العضلات',
    ];

    Widget currentScreen;
    if (_currentIndex == 0) {
      currentScreen = const DailyPlanScreen();
    } else if (_currentIndex == 1) {
      currentScreen = SearchScreen(
        key: ValueKey(_selectedMuscleForSearch ?? 'all'),
        initialMuscleGroup: _selectedMuscleForSearch,
      );
    } else {
      currentScreen = MusclesGuideScreen(onSelectMuscle: _openMuscleInSearch);
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(titles[_currentIndex]),
        ),
        body: currentScreen,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              if (index == 1 && _currentIndex != 1) {
                _selectedMuscleForSearch = null;
              }
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_rounded),
              label: 'اليومي',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded),
              label: 'بحث',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.accessibility_new_rounded),
              label: 'العضلات',
            ),
          ],
        ),
      ),
    );
  }
}
