// lib/category_screen.dart
import 'package:flutter/material.dart';
import 'exercise_session_screen.dart';
import 'widgets/exercise_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CategoryScreen extends StatefulWidget {
  final String category;
  const CategoryScreen({super.key, required this.category});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late List<Map<String, String>> exercises;
  late List<bool> completed;

  @override
  void initState() {
    super.initState();
    exercises = _exercisesFor(widget.category);
    completed = List<bool>.filled(exercises.length, false);
    _loadCompletedStatus();
  }

  Future<void> _loadCompletedStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    for (int i = 0; i < exercises.length; i++) {
      final key =
          'progress_${widget.category}_${now.year}${now.month.toString().padLeft(2,'0')}${now.day.toString().padLeft(2,'0')}_idx$i';
      completed[i] = prefs.getBool(key) ?? false;
    }
    if (mounted) setState(() {});
  }

  List<Map<String, String>> _exercisesFor(String category) {
    switch (category) {
      case 'Gain Muscle':
        return [
          {'title': 'Push-Ups', 'desc': 'Keep your body straight, lower chest to floor, push up again.'},
          {'title': 'Squats', 'desc': 'Stand tall, bend knees, lower hips, and rise back up.'},
          {'title': 'Lunges', 'desc': 'Step forward with one leg, bend both knees, return, switch sides.'},
          {'title': 'Plank Shoulder Taps', 'desc': 'From plank position, tap each shoulder alternately.'},
          {'title': 'Burpees', 'desc': 'Jump up, drop into plank, do a push-up, and jump again.'},
          {'title': 'Mountain Climbers', 'desc': 'In plank, drive knees to chest quickly one by one.'},
          {'title': 'Triceps Dips', 'desc': 'Use a chair, lower your body, and push back up.'},
          {'title': 'Jump Squats', 'desc': 'Do a squat, then jump explosively upwards.'},
          {'title': 'Plank Hold', 'desc': 'Hold a straight plank position, engaging your core.'},
          {'title': 'Superman Hold', 'desc': 'Lie on your stomach, lift arms and legs up like flying.'},
        ];
      case 'Lose Weight':
        return [
          {'title': 'Jumping Jacks', 'desc': 'Jump feet out and arms overhead, then return.'},
          {'title': 'High Knees', 'desc': 'Run in place bringing knees up to waist height.'},
          {'title': 'Burpees', 'desc': 'Jump up, go into plank, push-up, and jump again.'},
          {'title': 'Skater Jumps', 'desc': 'Jump side to side like skating, landing softly.'},
          {'title': 'Mountain Climbers', 'desc': 'Drive knees to chest rapidly from plank.'},
          {'title': 'Plank Jacks', 'desc': 'Jump legs in and out while in plank position.'},
          {'title': 'Jump Squats', 'desc': 'Perform a squat, then jump as high as possible.'},
          {'title': 'Butt Kicks', 'desc': 'Run in place kicking heels toward glutes.'},
          {'title': 'Flutter Kicks', 'desc': 'Lie on back and alternate leg lifts quickly.'},
          {'title': 'Standing Side Crunch', 'desc': 'Bring elbow and knee together on one side, alternate sides.'},
        ];
      case 'Stay Fit & Active':
        return [
          {'title': 'Arm Circles', 'desc': 'Extend arms and make small circles.'},
          {'title': 'Side Lunges', 'desc': 'Step sideways and bend one knee, keep other leg straight.'},
          {'title': 'Standing Toe Touches', 'desc': 'Touch opposite toe with opposite hand while standing.'},
          {'title': 'Squats', 'desc': 'Lower down and rise back up slowly.'},
          {'title': 'March in Place', 'desc': 'March on the spot lifting knees high.'},
          {'title': 'Shoulder Rolls', 'desc': 'Roll shoulders forward and backward to release tension.'},
          {'title': 'Jumping Jacks', 'desc': 'Light jumps with arm and leg movements.'},
          {'title': 'Knee Push-Ups', 'desc': 'Modified push-up with knees on the ground.'},
          {'title': 'Calf Raises', 'desc': 'Rise up on toes and slowly lower back down.'},
          {'title': 'Standing Side Bends', 'desc': 'Bend sideways from the waist, alternate sides.'},
        ];
      default:
        return [
          {'title': 'Jump Rope (Simulated)', 'desc': 'Jump continuously, rotating wrists as if holding rope.'},
          {'title': 'Sprint in Place', 'desc': 'Run fast on the spot with high energy.'},
          {'title': 'Burpees', 'desc': 'Jump up, drop to plank, push-up, and rise again.'},
          {'title': 'Mountain Climbers', 'desc': 'Fast knee drives from plank position.'},
          {'title': 'Plank to Push-Up', 'desc': 'Move between forearm plank and push-up position.'},
          {'title': 'Jump Lunges', 'desc': 'Alternate lunges while jumping explosively.'},
          {'title': 'Fast Squats', 'desc': 'Quick and controlled squats without rest.'},
          {'title': 'Skater Jumps', 'desc': 'Side-to-side jumps with balance.'},
          {'title': 'Bear Crawl', 'desc': 'Crawl forward using hands and feet, keeping back flat.'},
          {'title': 'Plank Hold', 'desc': 'Hold plank to test stamina and endurance.'},
        ];
    }
  }

  Future<void> _openSession(int startIndex) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExerciseSessionScreen(
          category: widget.category,
          exercises: exercises,
          startIndex: startIndex,
        ),
      ),
    );

    if (result == true && mounted) {
      // 🟢 Refresh UI + signal to home that progress changed
      await _loadCompletedStatus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Today's workout updated! Check calendar."),
          backgroundColor: Colors.teal,
        ),
      );
    } else {
      await _loadCompletedStatus();
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color.fromRGBO(108, 99, 255, 1), Color.fromRGBO(72, 52, 223, 1)]),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.separated(
          itemCount: exercises.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final ex = exercises[index];
            // NOTE: We intentionally do NOT show a green tick overlay here.
            // Progress is still stored per exercise and will be visible in Progress tab / Calendar.
            return ExerciseCard(
              title: ex['title'] ?? '',
              description: ex['desc'] ?? '',
              icon: '🏋️',
              onStart: () => _openSession(index),
            );
          },
        ),
      ),
    );
  }
}
