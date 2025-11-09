import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';

class GoalSetupScreen extends StatefulWidget {
  final String? suggestedGoal;
  const GoalSetupScreen({super.key, this.suggestedGoal});

  @override
  State<GoalSetupScreen> createState() => _GoalSetupScreenState();
}

class _GoalSetupScreenState extends State<GoalSetupScreen>
    with SingleTickerProviderStateMixin {
  String? _selectedGoal;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      lowerBound: 0.95,
      upperBound: 1.0,
    );
    _scaleAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _selectGoal(String goal) async {
    _controller.forward(from: 0.9);
    setState(() => _selectedGoal = goal);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedGoal', goal);

    Future.delayed(const Duration(milliseconds: 400), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Goal'),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.suggestedGoal != null) ...[
              Text(
                'Based on your BMI, we recommend:',
                style: TextStyle(
                    fontSize: 16,
                    color: colors.primary,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Card(
                color: colors.primaryContainer.withOpacity(0.3),
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: Colors.amber, size: 28),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.suggestedGoal} (Recommended)',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colors.primary,
                            fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
            Expanded(
              child: ListView(
                children: [
                  _buildGoalCard(
                    title: 'Lose Weight',
                    desc: 'Shed fat, burn calories, and get lean 🏃‍♀️',
                    icon: Icons.directions_run,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 12),
                  _buildGoalCard(
                    title: 'Gain Muscle',
                    desc: 'Build mass, strength, and power 💪',
                    icon: Icons.fitness_center,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 12),
                  _buildGoalCard(
                    title: 'Stay Fit & Active',
                    desc: 'Maintain balance, flexibility, and vitality 🌟',
                    icon: Icons.self_improvement,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 12),
                  _buildGoalCard(
                    title: 'Build Stamina',
                    desc: 'Boost stamina and energy for challenges 📈',
                    icon: Icons.trending_up,
                    color: Colors.blueAccent,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalCard({
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
  }) {
    final colors = Theme.of(context).colorScheme;
    final isSelected = _selectedGoal == title;
    final isRecommended = widget.suggestedGoal == title;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Card(
        elevation: isSelected ? 6 : 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _selectGoal(title),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Icon(icon, color: color, size: 30),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: isSelected
                                    ? colors.primary
                                    : colors.onSurface,
                              )),
                          if (isRecommended) ...[
                            const SizedBox(width: 6),
                            const Icon(Icons.recommend,
                                size: 18, color: Colors.amber),
                          ]
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(desc,
                          style: TextStyle(
                              color: colors.onSurfaceVariant, fontSize: 14)),
                    ],
                  ),
                ),
                if (isSelected)
                  const Icon(Icons.check_circle, color: Colors.green, size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
