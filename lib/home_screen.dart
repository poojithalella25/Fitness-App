// lib/home_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'settings_screen.dart';
import 'widgets/goal_quote.dart';
import 'category_screen.dart';
import 'calendar_screen.dart';
import 'goal_setup_screen.dart';
import 'package:flutter/services.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late Future<Map<String, dynamic>> _userDataFuture;

  final List<String> allCategories = [
    'Lose Weight',
    'Gain Muscle',
    'Stay Fit & Active',
    'Build Stamina'
  ];

  @override
  void initState() {
    super.initState();
    _userDataFuture = _loadUserData();
  }

  // 🔹 Load user profile + calculate BMI
  Future<Map<String, dynamic>> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('userName') ?? 'User';
    final gender = prefs.getString('gender') ?? '';
    final height = prefs.getDouble('height') ?? 170.0;
    final weight = prefs.getDouble('weight') ?? 70.0;
    final goal = prefs.getString('selectedGoal') ?? '';
    final bmi = weight / ((height / 100) * (height / 100));

    String bmiCategory;
    if (bmi < 18.5) {
      bmiCategory = 'Underweight';
    } else if (bmi < 25) {
      bmiCategory = 'Normal';
    } else if (bmi < 30) {
      bmiCategory = 'Overweight';
    } else {
      bmiCategory = 'Obese';
    }

    return {
      'name': name,
      'gender': gender,
      'height': height,
      'weight': weight,
      'goal': goal,
      'bmi': bmi.toStringAsFixed(1),
      'bmiCategory': bmiCategory,
    };
  }

  // 🍗 Protein Recommendation (Dynamic)
  Map<String, dynamic> _proteinRecommendation(double weight, String bmiCategory) {
    double gramsPerKg;
    List<String> foods;

    switch (bmiCategory) {
      case 'Underweight':
        gramsPerKg = 2.0;
        foods = ['🥚 3 Eggs', '🍗 200g Chicken', '🥛 1 Glass Milk'];
        break;
      case 'Normal':
        gramsPerKg = 1.6;
        foods = ['🥚 2 Eggs', '🐟 150g Fish/Paneer', '🍲 1 Cup Dal'];
        break;
      case 'Overweight':
        gramsPerKg = 1.2;
        foods = ['🥚 2 Boiled Eggs', '🥗 Green Salad', '🌱 Sprouts'];
        break;
      default:
        gramsPerKg = 1.0;
        foods = ['🥚 Egg Whites', '🍗 Grilled Chicken', '🥤 Protein Shake'];
    }

    double total = gramsPerKg * weight;
    return {
      'protein': total.toStringAsFixed(1),
      'foods': foods,
    };
  }

  Future<bool> _isCategoryFullyCompletedToday(
      String category, int exerciseCount) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    for (int i = 0; i < exerciseCount; i++) {
      final key =
          'progress_${category}_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_idx$i';
      if (!(prefs.getBool(key) ?? false)) return false;
    }
    return true;
  }

  Widget _buildCategoryCard(String title, String subtitle, IconData icon) {
    return GestureDetector(
      onTap: () => _openCategory(title),
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withAlpha(20),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(subtitle,
                        style: Theme.of(context).textTheme.bodyMedium),
                  ]),
            ),
            const Icon(Icons.play_circle_fill, color: Colors.teal, size: 32),
          ]),
        ),
      ),
    );
  }

  void _openCategory(String category) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CategoryScreen(category: category)),
    ).then((_) => setState(() {})); // reload after returning
  }

  void _navigateToSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    ).then((value) {
      setState(() {
        _userDataFuture = _loadUserData(); // reload updated height/weight/BMI
      });
    });
  }

  BottomNavigationBar _buildBottomNavBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (index) => setState(() => _currentIndex = index),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.trending_up), label: 'Progress'),
        BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'Calendar'),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
      ],
      type: BottomNavigationBarType.fixed,
      backgroundColor: Theme.of(context).colorScheme.surface,
      selectedItemColor: Theme.of(context).colorScheme.primary,
      unselectedItemColor: Colors.grey,
    );
  }

  // ✅ Progress data loader
  Future<Map<String, bool>> _loadTodayProgressForSelectedGoal(String? selectedGoal) async {
    final Map<String, bool> out = {};
    if (selectedGoal == null || selectedGoal.isEmpty) return out;
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    bool all = true;

    for (int i = 0; i < 10; i++) {
      final key =
          'progress_${selectedGoal}_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_idx$i';
      final val = prefs.getBool(key) ?? false;
      out['Exercise ${i + 1}'] = val;
      if (!val) all = false;
    }

    out['__ALL_DONE__'] = all;
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      // 🏠 HOME
      FutureBuilder<Map<String, dynamic>>(
        future: _userDataFuture,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          final data = snap.data!;
          final selectedGoal = (data['goal'] as String).trim();
          final bmiCategory = data['bmiCategory'];

          // 🔹 Auto redirect if BMI category changed
          if ((bmiCategory == 'Underweight' && selectedGoal != 'Gain Muscle') ||
              (bmiCategory == 'Normal' && selectedGoal != 'Stay Fit & Active') ||
              (bmiCategory == 'Overweight' && selectedGoal != 'Lose Weight')) {
            Future.microtask(() {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const GoalSetupScreen()),
              );
            });
          }

          final List<String> toShow =
          selectedGoal.isNotEmpty && allCategories.contains(selectedGoal)
              ? [selectedGoal]
              : allCategories;

          final rec = _proteinRecommendation(data['weight'], data['bmiCategory']);

          return Scaffold(
            appBar: AppBar(
              title: const Text('Fitness App'),
              centerTitle: true,
              actions: [
                GestureDetector(
                  onTap: _navigateToSettings,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.onPrimary,
                      child: Icon(Icons.person,
                          color: Theme.of(context).colorScheme.primary),
                    ),
                  ),
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GoalQuote(quote: _quoteForGoal(data['goal']), goal: data['goal']),
                    const SizedBox(height: 16),
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(children: [
                          Expanded(
                              child: Text(
                                  'BMI: ${data['bmi']} (${data['bmiCategory']})',
                                  style: Theme.of(context).textTheme.titleMedium)),
                          Text('Goal: ${data['goal']}',
                              style: Theme.of(context).textTheme.bodyMedium),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 🥚 Protein Recommendation Card
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: const [
                                  Icon(Icons.fitness_center, color: Colors.deepPurple),
                                  SizedBox(width: 8),
                                  Text('Protein Recommendation',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.deepPurple,
                                          fontSize: 16)),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '💪 Recommended Intake: ${rec['protein']} g/day',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (var item in rec['foods'])
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.deepPurple.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.deepPurple.shade100),
                                      ),
                                      child: Text(item, style: const TextStyle(fontSize: 14)),
                                    ),
                                ],
                              ),
                            ]),
                      ),
                    ),

                    const SizedBox(height: 20),
                    const Text('Workout Categories',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.separated(
                        itemBuilder: (context, i) {
                          final t = toShow[i];
                          return _buildCategoryCard(
                            t,
                            _subtitleFor(t),
                            t == 'Gain Muscle'
                                ? Icons.whatshot
                                : (t == 'Lose Weight'
                                ? Icons.fitness_center
                                : (t == 'Stay Fit & Active'
                                ? Icons.directions_walk
                                : Icons.speed)),
                          );
                        },
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemCount: toShow.length,
                      ),
                    ),
                  ]),
            ),
            bottomNavigationBar: _buildBottomNavBar(),
          );
        },
      ),

      // 📈 PROGRESS TAB
      FutureBuilder<Map<String, dynamic>>(
        future: _userDataFuture,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          final data = snap.data!;
          final selectedGoal = (data['goal'] as String).trim();

          return Scaffold(
            appBar: AppBar(title: const Text('Progress')),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: FutureBuilder<Map<String, bool>>(
                future: _loadTodayProgressForSelectedGoal(selectedGoal),
                builder: (context, progressSnap) {
                  if (!progressSnap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final progressMap = progressSnap.data!;
                  final allDone = progressMap['__ALL_DONE__'] ?? false;
                  final entries = progressMap.entries
                      .where((e) => e.key != '__ALL_DONE__')
                      .toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        allDone
                            ? "🎯 Today’s Workout Completed!"
                            : "🔥 Keep Going! Some Exercises Left",
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          itemCount: entries.length,
                          itemBuilder: (context, i) {
                            final e = entries[i];
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              child: ListTile(
                                leading: Icon(
                                  e.value ? Icons.check_circle : Icons.close,
                                  color: e.value ? Colors.green : Colors.red,
                                ),
                                title: Text(e.key),
                                trailing: e.value
                                    ? const Text('Done ✅', style: TextStyle(color: Colors.green))
                                    : const Text('Pending ❌', style: TextStyle(color: Colors.red)),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            bottomNavigationBar: _buildBottomNavBar(),
          );
        },
      ),

      // 🗓️ CALENDAR (not const → reloads)
      CalendarScreen(),

      // ⚙️ SETTINGS (not const → reloads)
      SettingsScreen(),
    ];

    return WillPopScope(
      onWillPop: () async {
        if (_currentIndex == 0) {
          SystemNavigator.pop();
          return false;
        } else {
          setState(() => _currentIndex = 0);
          return false;
        }
      },
      child: pages[_currentIndex],
    );
  }

  String _quoteForGoal(String goal) {
    switch (goal) {
      case 'Lose Weight':
        return 'Small steps lead to big changes. Keep going! 🏃‍♀️';
      case 'Gain Muscle':
        return 'Push harder than yesterday 💪';
      case 'Stay Fit & Active':
        return 'Every day is a chance to feel alive 🌟';
      case 'Build Stamina':
        return 'Endurance is built one breath at a time 🏔️';
      default:
        return 'Stay strong and keep moving forward!';
    }
  }

  String _subtitleFor(String t) {
    switch (t) {
      case 'Lose Weight':
        return 'Cardio & fat burning';
      case 'Gain Muscle':
        return 'Strength & hypertrophy';
      case 'Stay Fit & Active':
        return 'Low-impact daily routine';
      default:
        return 'Build stamina & cardio';
    }
  }
}
