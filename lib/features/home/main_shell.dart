import 'package:flutter/material.dart';

import '../history/history_screen.dart';
import '../medications/medications_screen.dart';
import '../schedules/schedules_screen.dart';
import 'home_screen.dart';

/// Contenedor con la barra de navegación inferior (Inicio · Medicinas · Horarios · Historial).
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _indice = 0;

  static const _paginas = <Widget>[
    HomeScreen(),
    MedicationsScreen(),
    SchedulesScreen(),
    HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(child: IndexedStack(index: _indice, children: _paginas)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _indice,
          onDestinationSelected: (i) => setState(() => _indice = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Inicio'),
            NavigationDestination(icon: Icon(Icons.medication_outlined), selectedIcon: Icon(Icons.medication), label: 'Medicinas'),
            NavigationDestination(icon: Icon(Icons.schedule), label: 'Horarios'),
            NavigationDestination(icon: Icon(Icons.history), label: 'Historial'),
          ],
        ),
      );
}
