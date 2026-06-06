import 'package:flutter/material.dart';

import 'shell/app_shell.dart';

class IdeasNotesCalendarApp extends StatelessWidget {
  const IdeasNotesCalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ideas Notes Calendar',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const AppShell(),
    );
  }
}

