// lib/widgets/goal_quote.dart
// Reusable motivational quote widget.

import 'package:flutter/material.dart';

class GoalQuote extends StatelessWidget {
  final String quote;
  final String goal;

  const GoalQuote({
    super.key,
    required this.quote,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.format_quote, color: const Color(0xFF6C63FF), size: 24),
        const SizedBox(width: 8),
        Expanded(child: Text(quote, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic))),
      ],
    );
  }
}