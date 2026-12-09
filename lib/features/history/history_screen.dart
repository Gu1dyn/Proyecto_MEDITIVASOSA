import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/app_theme.dart';
import '../../core/constants.dart';
import '../../data/models/historial.dart';
import '../../data/repositories/tratamiento_repository.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _repositorio = TratamientoRepository();
  DateTime _referencia = DateTime.now();
  bool _porMes = false;
  late Future<List<TomaProgramada>> _consulta;

  DateTime get _inicio {
    final dia = _porMes ? 1 : _referencia.day - _referencia.weekday + 1;
    return DateTime(_referencia.year, _referencia.month, dia);
  }

  DateTime get _fin => _porMes
      ? DateTime(_inicio.year, _inicio.month + 1, 0)
      : DateTime(_inicio.year, _inicio.month, _inicio.day + 6);

  @override
  void initState() {
    super.initState();
    _consulta = _repositorio.tomasEnRango(_inicio, _fin);
    refrescoGlobal.addListener(_recargar);
  }

  @override
  void dispose() {
    refrescoGlobal.removeListener(_recargar);
    super.dispose();
  }

  void _recargar() {
    setState(() {
      _consulta = _repositorio.tomasEnRango(_inicio, _fin);
    });
  }

  void _seleccionar(bool porMes) {
    _porMes = porMes;
    _referencia = DateTime.now();
    _recargar();
  }

  void _mover(int paso) {
    final inicio = _inicio;
    _referencia = _porMes
        ? DateTime(inicio.year, inicio.month + paso)
        : DateTime(inicio.year, inicio.month, inicio.day + 7 * paso);
    _recargar();
  }

  String get _periodo {
    if (_porMes) {
      return Formato.mayuscula(DateFormat('MMMM yyyy', 'es').format(_inicio));
    }
    if (_inicio.month == _fin.month) {
      return '${_inicio.day}–${Formato.diaMes(_fin)}, ${_fin.year}';
    }
    final anioInicial = _inicio.year == _fin.year ? '' : ', ${_inicio.year}';
    return '${Formato.diaMes(_inicio)}$anioInicial – ${Formato.diaMes(_fin)}, ${_fin.year}';
  }

  Widget _filtro(String texto, bool porMes) {
    final activo = _porMes == porMes;
    return Expanded(
      child: Semantics(
        selected: activo,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            foregroundColor: activo ? Colors.white : AppColors.green,
            backgroundColor: activo ? AppColors.green : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () => _seleccionar(porMes),
          child: Text(texto, style: const TextStyle(fontSize: 16)),
        ),
      ),
    );
  }

  String _tituloDia(DateTime dia, DateTime ahora) {
    final ayer = DateTime(ahora.year, ahora.month, ahora.day - 1);
    if (DateUtils.isSameDay(dia, ahora)) return 'Hoy, ${Formato.diaMes(dia)}';
    if (DateUtils.isSameDay(dia, ayer)) return 'Ayer, ${Formato.diaMes(dia)}';
    return Formato.fechaLarga(dia);
  }

  List<Widget> _tarjetas(List<TomaProgramada> tomas) {
    final ahora = DateTime.now();
    final grupos = <DateTime, List<TomaProgramada>>{};
    for (final toma in tomas) {
      if (toma.registro == null && toma.fechaProgramada.isAfter(ahora)) continue;
      final dia = Formato.soloFecha(toma.fechaProgramada);
      grupos.putIfAbsent(dia, () => []).add(toma);
    }
    if (grupos.isEmpty) {
      return [const Text('Aún no hay tomas para mostrar en este período.')];
    }
    final dias = grupos.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final dia in dias) ...[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(_tituloDia(dia, ahora),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        for (final toma in grupos[dia]!) _TarjetaToma(toma: toma),
      ],
      const SizedBox(height: 12),
      const Text('Las horas corresponden a tu registro.',
          style: TextStyle(color: AppColors.muted)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(AppConstants.nombreApp,
            style: TextStyle(color: AppColors.green, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text('Historial de tomas', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        const Text('Consulta lo que has registrado'),
        const SizedBox(height: 20),
        Row(children: [
          _filtro('Esta semana', false),
          const SizedBox(width: 8),
          _filtro('Este mes', true),
        ]),
        Row(children: [
          IconButton(tooltip: 'Período anterior', onPressed: () => _mover(-1),
              icon: const Icon(Icons.chevron_left)),
          Expanded(child: Text(_periodo, textAlign: TextAlign.center)),
          IconButton(tooltip: 'Período siguiente', onPressed: () => _mover(1),
              icon: const Icon(Icons.chevron_right)),
        ]),
        FutureBuilder<List<TomaProgramada>>(
          future: _consulta,
          builder: (context, resultado) {
            if (resultado.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (resultado.hasError) {
              return Column(children: [
                const Text('No pudimos cargar el historial.'),
                TextButton(onPressed: _recargar, child: const Text('Reintentar')),
              ]);
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _tarjetas(resultado.requireData));
          },
        ),
      ],
    );
  }
}

class _TarjetaToma extends StatelessWidget {
  final TomaProgramada toma;
  const _TarjetaToma({required this.toma});

  @override
  Widget build(BuildContext context) {
    final (texto, icono, color) = switch (toma.estado) {
      EstadoToma.tomada => ('Tomada', Icons.check, AppColors.green),
      EstadoToma.noTomada => ('No tomada', Icons.remove, AppColors.amberDark),
      EstadoToma.pospuesta => ('Pospuesta', Icons.schedule, AppColors.amberDark),
      null => ('Sin registro', Icons.help_outline, AppColors.muted),
    };
    final horaReal = toma.registro?.fechaToma;
    final hora = horaReal == null
        ? 'Programada: ${Formato.hora(toma.fechaProgramada)}'
        : Formato.hora(horaReal);
    return Container(
      decoration: AppTheme.tarjeta(),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(toma.nombre,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
          const SizedBox(width: 8),
          Flexible(child: Text(toma.concentracion, textAlign: TextAlign.end)),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Icon(icono, size: 20, color: color),
          const SizedBox(width: 6),
          Expanded(child: Text('$texto · $hora', style: TextStyle(color: color))),
        ]),
      ]),
    );
  }
}
