import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart'; // ✅ Added import

class ExerciseSessionScreen extends StatefulWidget {
  final String category;
  final List<Map<String, String>> exercises;
  final int startIndex;
  final VoidCallback? onDayCompleted; // ✅ Callback for instant calendar update

  const ExerciseSessionScreen({
    super.key,
    required this.category,
    required this.exercises,
    this.startIndex = 0,
    this.onDayCompleted,
  });

  @override
  State<ExerciseSessionScreen> createState() => _ExerciseSessionScreenState();
}

class _ExerciseSessionScreenState extends State<ExerciseSessionScreen>
    with SingleTickerProviderStateMixin {
  late int _index;
  int _remaining = 30;
  Timer? _timer;
  bool _running = false;
  bool _completedCurrent = false;
  bool _allDone = false;

  late final AnimationController _animController;
  final AudioPlayer _audioPlayer = AudioPlayer(); // ✅ Sound player instance

  @override
  void initState() {
    super.initState();
    _index = widget.startIndex;
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _loadCompletedStateForIndex();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animController.dispose();
    _audioPlayer.dispose(); // ✅ release sound
    super.dispose();
  }

  String _exerciseKey(int idx) {
    final now = DateTime.now();
    final day =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    return 'progress_${widget.category}_${day}_idx$idx';
  }

  Future<void> _loadCompletedStateForIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final done = prefs.getBool(_exerciseKey(_index)) ?? false;
    if (done) {
      setState(() {
        _completedCurrent = true;
        _running = false;
      });
    }
  }

  Future<void> _markCurrentDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_exerciseKey(_index), true);
  }

  /// ✅ Start timer and play ticking sound
  void _startTimer() async {
    _timer?.cancel();
    setState(() {
      _remaining = 30;
      _running = true;
      _completedCurrent = false;
      _allDone = false;
    });

    _animController.forward(from: 0.0);

    // ✅ Start tick-tock sound (loop mode)
    await _audioPlayer.setReleaseMode(ReleaseMode.loop);
    await _audioPlayer.play(AssetSource('sounds/tick_tock.wav'));

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (_remaining > 0) {
          _remaining--;
          _animController.forward(from: 0.0);
        } else {
          HapticFeedback.mediumImpact();
          _timer?.cancel();
          _running = false;
          _completedCurrent = true;

          _audioPlayer.stop(); // ✅ Stop sound when time ends

          _markCurrentDone().then((_) => _checkAllDone());
        }
      });
    });
  }

  /// ✅ Check if all done and update instantly
  Future<void> _checkAllDone() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    bool all = true;

    for (int i = 0; i < widget.exercises.length; i++) {
      final key =
          'progress_${widget.category}_${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_idx$i';
      if (!(prefs.getBool(key) ?? false)) {
        all = false;
        break;
      }
    }

    if (all) {
      final todayKey =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      await prefs.setBool('dayCompleted_$todayKey', true);
      widget.onDayCompleted?.call();

      if (mounted) {
        setState(() => _allDone = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("🎯 All exercises completed! Calendar updated instantly."),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.pop(context, true);
        });
      }
    }
  }

  void _nextExercise() {
    _timer?.cancel();
    _audioPlayer.stop(); // ✅ Stop sound when going to next exercise
    if (_index >= widget.exercises.length - 1) {
      _checkAllDone();
      return;
    }
    setState(() {
      _index++;
      _remaining = 30;
      _running = false;
      _completedCurrent = false;
      _allDone = false;
    });
    _animController.forward(from: 0.0);
  }

  void _back() {
    _timer?.cancel();
    _audioPlayer.stop(); // ✅ Stop sound on back
    Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercises[_index];
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title:
        Text('${widget.category} — ${_index + 1}/${widget.exercises.length}'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: _back),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          children: [
            Text(
              ex['title'] ?? '',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              ex['desc'] ?? '',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),

            Expanded(
              child: Center(
                child: _allDone
                    ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.celebration,
                        size: 64, color: colors.secondary),
                    const SizedBox(height: 12),
                    Text(
                      "All Exercises Completed!",
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.secondary),
                    ),
                  ],
                )
                    : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                          begin: _remaining / 30, end: _remaining / 30),
                      duration: const Duration(milliseconds: 400),
                      builder: (context, value, child) {
                        final progress = _remaining / 30;
                        final color = progress > 0.6
                            ? Colors.green
                            : progress > 0.3
                            ? Colors.orange
                            : Colors.red;
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 160,
                              height: 160,
                              child: CircularProgressIndicator(
                                value: progress,
                                strokeWidth: 10,
                                backgroundColor:
                                Colors.grey.withOpacity(0.2),
                                valueColor:
                                AlwaysStoppedAnimation(color),
                              ),
                            ),
                            Text(
                              '$_remaining',
                              key: ValueKey<int>(_remaining),
                              style: TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    if (!_running && !_completedCurrent && !_allDone)
                      ElevatedButton.icon(
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('Start'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 28, vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _startTimer,
                      ),
                    if (_completedCurrent && !_allDone)
                      ElevatedButton.icon(
                        icon: const Icon(Icons.navigate_next_rounded),
                        label: Text(_index < widget.exercises.length - 1
                            ? 'Next Exercise'
                            : 'Finish'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurpleAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 28, vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _nextExercise,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
