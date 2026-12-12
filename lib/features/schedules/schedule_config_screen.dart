// features/schedules/schedule_config_screen.dart
// HU-04 · Pantalla 04 · Configurar/editar horario de toma
import 'package:flutter/material.dart';
import '../../data/models/recordatorio.dart';
import '../../data/repositories/recordatorio_repository.dart';
import '../../services/notification_service.dart';
import '../../core/constants.dart';

class ScheduleConfigScreen extends StatefulWidget {
  /// null = crear horario nuevo. Con datos = editar uno existente.
  final Recordatorio? recordatorio;

  /// Obligatorio en modo crear (viene del flujo "Agregar medicamento").
  final int? idTratamiento;

  const ScheduleConfigScreen({
    super.key,
    this.recordatorio,
    this.idTratamiento,
  });

  @override
  State<ScheduleConfigScreen> createState() => _ScheduleConfigScreenState();
}

class _ScheduleConfigScreenState extends State<ScheduleConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  final _recRepo = RecordatorioRepository();

  final Set<int> _diasSeleccionados = {};
  TimeOfDay _hora = const TimeOfDay(hour: 8, minute: 0);
  bool _notificar = true;

  static const List<int> _diasOrden = [1, 2, 3, 4, 5, 6, 7];
  static const Map<int, String> _diaLargo = {
    1: 'Lun', 2: 'Mar', 3: 'Mié', 4: 'Jue',
    5: 'Vie', 6: 'Sáb', 7: 'Dom',
  };

  @override
  void initState() {
    super.initState();
    final r = widget.recordatorio;
    if (r != null) {
      _hora = TimeOfDay(hour: r.horas, minute: r.minutos);
      _notificar = r.notificar;
      _diasSeleccionados.addAll(r.diasSemana);
    }
  }

  Future<void> _pickHora() async {
    final t = await showTimePicker(context: context, initialTime: _hora);
    if (t != null) setState(() => _hora = t);
  }

  String get _horaStr =>
      '${_hora.hour.toString().padLeft(2, '0')}:'
      '${_hora.minute.toString().padLeft(2, '0')}';

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    if (_diasSeleccionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona al menos un día')),
      );
      return;
    }

    final diasStr = (_diasSeleccionados.toList()..sort()).join(',');

    final idTrat = widget.recordatorio?.idTratamiento ?? widget.idTratamiento;
    if (idTrat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: falta el medicamento al que pertenece el horario'),
        ),
      );
      return;
    }

    final actuales = await _recRepo.porTratamiento(idTrat);

    final List<Recordatorio> nuevos;
    if (widget.recordatorio == null) {
      nuevos = [
        ...actuales,
        Recordatorio(
          idTratamiento: idTrat,
          hora: _horaStr,
          dias: diasStr,
          activo: true,
          notificar: _notificar,
        ),
      ];
    } else {
      nuevos = actuales.map((r) {
        if (r.id == widget.recordatorio!.id) {
          return Recordatorio(
            id: r.id,
            idTratamiento: idTrat,
            hora: _horaStr,
            dias: diasStr,
            activo: true,
            notificar: _notificar,
          );
        }
        return r;
      }).toList();
    }

    await _recRepo.reemplazar(idTrat, nuevos);

    await NotificationService.instance.reprogramarTodo();
    notificarCambioDatos();

    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = widget.recordatorio != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? 'Editar horario' : 'Horario de toma'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Días de la semana',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _diasOrden.map((d) {
                final sel = _diasSeleccionados.contains(d);
                return FilterChip(
                  label: Text(
                    _diaLargo[d]!,
                    style: const TextStyle(fontSize: 16),
                  ),
                  selected: sel,
                  onSelected: (v) {
                    setState(() {
                      v ? _diasSeleccionados.add(d)
                        : _diasSeleccionados.remove(d);
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                TextButton(
                  onPressed: () => setState(
                    () => _diasSeleccionados.addAll(_diasOrden),
                  ),
                  child: const Text('Todos los días'),
                ),
                TextButton(
                  onPressed: () => setState(
                    () => _diasSeleccionados
                      ..clear()
                      ..addAll({1, 2, 3, 4, 5}),
                  ),
                  child: const Text('Lunes a viernes'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            const Text(
              'Hora de la toma',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _pickHora,
              icon: const Icon(Icons.access_time, size: 28),
              label: Text(
                _horaStr,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w600),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(60),
              ),
            ),
            const SizedBox(height: 24),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Avisar con alarma',
                  style: TextStyle(fontSize: 18)),
              subtitle: const Text('Sonará a la hora indicada',
                  style: TextStyle(fontSize: 15)),
              value: _notificar,
              onChanged: (v) => setState(() => _notificar = v),
            ),
            const SizedBox(height: 32),

            ElevatedButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.save, size: 28),
              label: Text(
                esEdicion ? 'Guardar cambios' : 'Guardar horario',
                style: const TextStyle(fontSize: 20),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
            ),
          ],
        ),
      ),
    );
  }
}