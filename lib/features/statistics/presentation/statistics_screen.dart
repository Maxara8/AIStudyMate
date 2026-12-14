import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Statistics',
      icon: Icons.bar_chart_outlined,
    );
  }
}