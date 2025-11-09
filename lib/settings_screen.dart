// lib/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'onboarding_screen.dart';
import 'utils/theme_service.dart';
import 'goal_setup_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications') ?? true;
      final themeIndex = prefs.getInt('themeMode') ?? 2;
      _themeMode = ThemeMode.values[themeIndex];
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', _notificationsEnabled);
  }

  Future<void> _editProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('userName') ?? '';
    final gender = prefs.getString('gender') ?? '';
    final height = prefs.getDouble('height') ?? 170.0;
    final weight = prefs.getDouble('weight') ?? 70.0;

    final nameController = TextEditingController(text: name);
    final heightController = TextEditingController(text: height.toString());
    final weightController = TextEditingController(text: weight.toString());
    String? selectedGender = gender;

    // return value will be the suggestedGoal string (or null)
    final result = await showDialog<String?>(
      context: context,
      builder: (context) {
        final colors = Theme.of(context).colorScheme;

        return AlertDialog(
          title: const Text('Edit Profile'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: (selectedGender ?? '').isEmpty ? null : selectedGender,
                    decoration: const InputDecoration(
                      labelText: 'Gender',
                      prefixIcon: Icon(Icons.transgender),
                      border: OutlineInputBorder(),
                    ),
                    items: ['Male', 'Female', 'Other']
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (val) => selectedGender = val,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: heightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Height (cm)',
                      prefixIcon: Icon(Icons.height),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: weightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Weight (kg)',
                      prefixIcon: Icon(Icons.fitness_center),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: Text('Cancel', style: TextStyle(color: colors.primary)),
            ),
            ElevatedButton(
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                final newHeight = double.tryParse(heightController.text) ?? height;
                final newWeight = double.tryParse(weightController.text) ?? weight;

                await prefs.setString('userName', nameController.text);
                await prefs.setString('gender', selectedGender ?? gender);
                await prefs.setDouble('height', newHeight);
                await prefs.setDouble('weight', newWeight);

                // Recalculate BMI and suggested goal (same logic as onboarding)
                final bmi = newWeight / ((newHeight / 100) * (newHeight / 100));
                String suggestedGoal;
                if (bmi < 18.5) {
                  suggestedGoal = 'Gain Muscle';
                } else if (bmi < 25) {
                  suggestedGoal = 'Stay Fit & Active';
                } else if (bmi < 30) {
                  suggestedGoal = 'Lose Weight';
                } else {
                  suggestedGoal = 'Build Stamina';
                }

                if (!mounted) return;
                Navigator.pop(context, suggestedGoal); // return the new suggestion
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile updated successfully!')),
                );
              },
              style: ElevatedButton.styleFrom(
                // Use theme primary to match app
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    // If we got a suggestion back, go to GoalSetupScreen with it.
    if (result != null && mounted) {
      // Push replacement to GoalSetup so user sees updated recommendation immediately.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => GoalSetupScreen(suggestedGoal: result)),
      );
    } else if (result == null) {
      // user cancelled, but ensure settings UI reloads
      setState(() {});
    }
  }

  Future<void> _showAbout() async {
    final colors = Theme.of(context).colorScheme;
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Fitness App'),
        content: const Text(
          'Version 1.0\nA gamified fitness tracker built with Flutter ❤️',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK', style: TextStyle(color: colors.primary)),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const OnboardingScreen()),
          (route) => false,
    );
  }

  void _showThemeDialog() {
    final colors = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: const Text('Light'),
              value: ThemeMode.light,
              groupValue: _themeMode,
              onChanged: (value) {
                ThemeService.updateThemeMode(value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('Dark'),
              value: ThemeMode.dark,
              groupValue: _themeMode,
              onChanged: (value) {
                ThemeService.updateThemeMode(value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('System Default'),
              value: ThemeMode.system,
              groupValue: _themeMode,
              onChanged: (value) {
                ThemeService.updateThemeMode(value!);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Edit Profile'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: _editProfile,
          ),
          ListTile(
            leading: const Icon(Icons.palette),
            title: const Text('Appearance'),
            subtitle: Text(
              'Current: ${_themeMode == ThemeMode.light ? 'Light' : _themeMode == ThemeMode.dark ? 'Dark' : 'System'}',
            ),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: _showThemeDialog,
          ),
          SwitchListTile(
            title: const Text('Notifications'),
            subtitle: const Text('Enable workout reminders'),
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() => _notificationsEnabled = value);
              _saveSettings();
            },
            secondary: const Icon(Icons.notifications),
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('About App'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: _showAbout,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Logout?'),
                  content: const Text('This will clear your data and restart setup.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel', style: TextStyle(color: colors.primary)),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _logout,
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
