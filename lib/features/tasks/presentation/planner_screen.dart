import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Planner',
      icon: Icons.calendar_month_outlined,
    );
  }
}