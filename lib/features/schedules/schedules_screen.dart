// features/schedules/schedules_screen.dart
// HU-04 · Pantalla 06 · Horarios agrupados por día
import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../data/models/recordatorio.dart';
import '../../data/models/tratamiento.dart';
import '../../data/models/medicamento.dart';
import '../../data/repositories/recordatorio_repository.dart';
import '../../data/repositories/tratamiento_repository.dart';
import '../../data/repositories/medicamento_repository.dart';
import '../../services/notification_service.dart';
import '../auth/pin_dialog.dart';
import 'schedule_config_screen.dart';

class SchedulesScreen extends StatefulWidget {
  const SchedulesScreen({super.key});

  @override
  State<SchedulesScreen> createState() => _SchedulesScreenState();
}

class _SchedulesScreenState extends State<SchedulesScreen> {
  final _recRepo = RecordatorioRepository();
  final _tratRepo = TratamientoRepository();
  final _medRepo = MedicamentoRepository();

  List<_HorarioVista> _horarios = [];
  bool _cargando = true;

  static const Map<int, String> _diaNombre = {
    1: 'Lunes', 2: 'Martes', 3: 'Miércoles', 4: 'Jueves',
    5: 'Viernes', 6: 'Sábado', 7: 'Domingo',
  };

  @override
  void initState() {
    super.initState();
    refrescoGlobal.addListener(_cargar);
    _cargar();
  }

  @override
  void dispose() {
    refrescoGlobal.removeListener(_cargar);
    super.dispose();
  }

  Future<void> _cargar() async {
    final recordatorios = await _recRepo.listar();
    final tratamientos = await _tratRepo.listar();
    final medicamentos = await _medRepo.listar();

    final lista = <_HorarioVista>[];
    for (final r in recordatorios) {
      if (!r.activo) continue;

      final trat = tratamientos.firstWhere(
        (t) => t.id == r.idTratamiento,
        orElse: () => Tratamiento(
          id: -1,
          idAdulto: -1,
          idMedicamento: -1,
          cantidadPorToma: '',
          fechaInicio: DateTime.now(),
        ),
      );

      final med = medicamentos.firstWhere(
        (m) => m.id == trat.idMedicamento,
        orElse: () => Medicamento(
          id: -1,
          nombre: 'Medicamento eliminado',
        ),
      );

      lista.add(_HorarioVista(
        recordatorio: r,
        medicamento: med,
        tratamiento: trat,
      ));
    }

    lista.sort((a, b) {
      final da = a.recordatorio.diasSemana.isEmpty
          ? 99 : a.recordatorio.diasSemana.first;
      final db = b.recordatorio.diasSemana.isEmpty
          ? 99 : b.recordatorio.diasSemana.first;
      final cmpDia = da.compareTo(db);
      if (cmpDia != 0) return cmpDia;
      return a.recordatorio.hora.compareTo(b.recordatorio.hora);
    });

    setState(() {
      _horarios = lista;
      _cargando = false;
    });
  }

  Future<void> _editar(_HorarioVista h) async {
    final ok = await pedirPin(context);
    if (ok != true) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScheduleConfigScreen(
          recordatorio: h.recordatorio,
          idTratamiento: h.recordatorio.idTratamiento,
        ),
      ),
    );
    _cargar();
  }

  Future<void> _eliminar(_HorarioVista h) async {
    final ok = await pedirPin(context);
    if (ok != true) return;

    final idTrat = h.recordatorio.idTratamiento;
    final actuales = await _recRepo.porTratamiento(idTrat);
    final nuevos = actuales.where((r) => r.id != h.recordatorio.id).toList();

    await _recRepo.reemplazar(idTrat, nuevos);
    await NotificationService.instance.reprogramarTodo();
    notificarCambioDatos();
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final porDia = <int, List<_HorarioVista>>{};
    for (final h in _horarios) {
      for (final d in h.recordatorio.diasSemana) {
        porDia.putIfAbsent(d, () => []).add(h);
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Mis horarios')),
      body: _horarios.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Aún no tienes horarios registrados.\n'
                  'Pulsa "Añadir horario" para crear el primero.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                for (final d in porDia.keys.toList()..sort())
                  _seccionDia(d, porDia[d]!),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ScheduleConfigScreen()),
          );
          _cargar();
        },
        icon: const Icon(Icons.add_alarm),
        label: const Text('Añadir horario'),
      ),
    );
  }

  Widget _seccionDia(int dia, List<_HorarioVista> lista) {
    lista.sort((a, b) => a.recordatorio.hora.compareTo(b.recordatorio.hora));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            _diaNombre[dia] ?? 'Día $dia',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        ...lista.map(_tarjetaHorario),
        const Divider(height: 32),
      ],
    );
  }

  Widget _tarjetaHorario(_HorarioVista h) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: const Icon(Icons.schedule, size: 36),
        title: Text(
          '${h.recordatorio.hora}  ·  ${h.medicamento.nombre}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${h.tratamiento.cantidadPorToma} · ${h.recordatorio.diasTexto}',
          style: const TextStyle(fontSize: 16),
        ),
        trailing: PopupMenuButton<String>(
          iconSize: 28,
          onSelected: (v) {
            if (v == 'editar') _editar(h);
            if (v == 'eliminar') _eliminar(h);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'editar', child: Text('Cambiar horario')),
            PopupMenuItem(value: 'eliminar', child: Text('Eliminar')),
          ],
        ),
        onTap: () => _editar(h),
      ),
    );
  }
}

class _HorarioVista {
  final Recordatorio recordatorio;
  final Medicamento medicamento;
  final Tratamiento tratamiento;
  _HorarioVista({
    required this.recordatorio,
    required this.medicamento,
    required this.tratamiento,
  });
}