import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Marcador visual de una pantalla que aún NO está desarrollada.
/// Cuando alguien implemente la pantalla, simplemente deja de usarlo.
class PantallaPendiente extends StatelessWidget {
  final String titulo;
  final String figma; // Ej.: 'Figma 01'
  final String descripcion;

  /// true = pantalla que se abre encima de otra (necesita su propia barra superior).
  final bool conScaffold;

  const PantallaPendiente({
    super.key,
    required this.titulo,
    required this.figma,
    required this.descripcion,
    this.conScaffold = false,
  });

  @override
  Widget build(BuildContext context) {
    final contenido = Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.construction_rounded, size: 56, color: AppColors.green),
            const SizedBox(height: 16),
            Text(titulo,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Chip(label: Text(figma)),
            const SizedBox(height: 12),
            Text(descripcion,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 16),
            const Text('🔧 Pantalla pendiente de desarrollo.\nVer el README y los comentarios de este archivo.',
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
    if (!conScaffold) return contenido;
    return Scaffold(appBar: AppBar(title: Text(titulo)), body: contenido);
  }
}
