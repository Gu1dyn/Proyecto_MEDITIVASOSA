import 'package:flutter_test/flutter_test.dart';
import 'package:meditibasosa/core/seguridad.dart';
import 'package:meditibasosa/data/models/historial.dart';
import 'package:meditibasosa/data/models/medicamento.dart';
import 'package:meditibasosa/data/models/recordatorio.dart';
import 'package:meditibasosa/data/models/tratamiento.dart';

void main() {
  group('Seguridad', () {
    test('el hash no es texto plano y es determinista', () {
      expect(Seguridad.hash('1234'), isNot('1234'));
      expect(Seguridad.hash('1234'), Seguridad.hash('1234'));
      expect(Seguridad.hash('1234'), isNot(Seguridad.hash('4321')));
    });
  });

  group('Recordatorio', () {
    test('aplicaEn respeta los días elegidos', () {
      const r = Recordatorio(idTratamiento: 1, hora: '08:00', dias: '1,3,5');
      expect(r.aplicaEn(DateTime(2026, 12, 7)), isTrue); // lunes
      expect(r.aplicaEn(DateTime(2026, 12, 8)), isFalse); // martes
      expect(r.aplicaEn(DateTime(2026, 12, 9)), isTrue); // miércoles
    });

    test('diasTexto resume los días', () {
      expect(const Recordatorio(idTratamiento: 1, hora: '08:00', dias: '1,2,3,4,5,6,7').diasTexto,
          'Todos los días');
      expect(const Recordatorio(idTratamiento: 1, hora: '08:00', dias: '1,2,3,4,5').diasTexto,
          'Lunes a viernes');
      expect(const Recordatorio(idTratamiento: 1, hora: '08:00', dias: '1,3').diasTexto,
          'Lun, Mié');
    });

    test('separa hora y minutos', () {
      const r = Recordatorio(idTratamiento: 1, hora: '20:30', dias: '1');
      expect(r.horas, 20);
      expect(r.minutos, 30);
    });

    test('toMap / fromMap conserva los datos', () {
      const r = Recordatorio(id: 3, idTratamiento: 1, hora: '07:30', dias: '1,2', notificar: false);
      final copia = Recordatorio.fromMap(r.toMap());
      expect(copia.hora, '07:30');
      expect(copia.notificar, isFalse);
      expect(copia.activo, isTrue);
    });
  });

  group('Historial y TomaProgramada', () {
    test('toMap / fromMap conserva el estado', () {
      final h = Historial(
        id: 1,
        idRecordatorio: 2,
        fechaProgramada: DateTime(2026, 12, 4, 8),
        fechaToma: DateTime(2026, 12, 4, 8, 3),
        estado: EstadoToma.noTomada,
      );
      final copia = Historial.fromMap(h.toMap());
      expect(copia.estado, EstadoToma.noTomada);
      expect(copia.fechaToma, DateTime(2026, 12, 4, 8, 3));
    });

    TomaProgramada toma(Historial? registro) => TomaProgramada(
          recordatorio: const Recordatorio(id: 1, idTratamiento: 1, hora: '08:00', dias: '1'),
          tratamiento: Tratamiento(
            id: 1,
            idAdulto: 1,
            idMedicamento: 1,
            cantidadPorToma: '1 tableta',
            fechaInicio: DateTime(2026, 12, 1),
            medicamento: const Medicamento(
                nombre: 'Losartán', concentracion: '50 mg', viaAdministracion: 'Oral'),
          ),
          fechaProgramada: DateTime(2026, 12, 4, 8),
          registro: registro,
        );

    test('una toma sin registro está pendiente', () {
      final t = toma(null);
      expect(t.pendiente, isTrue);
      expect(t.tomada, isFalse);
      expect(t.nombre, 'Losartán');
    });

    test('una toma marcada como tomada ya no está pendiente', () {
      final t = toma(Historial(
          idRecordatorio: 1,
          fechaProgramada: DateTime(2026, 12, 4, 8),
          estado: EstadoToma.tomada));
      expect(t.tomada, isTrue);
      expect(t.pendiente, isFalse);
    });

    test('una toma pospuesta sigue pendiente', () {
      final t = toma(Historial(
          idRecordatorio: 1,
          fechaProgramada: DateTime(2026, 12, 4, 8),
          estado: EstadoToma.pospuesta));
      expect(t.pendiente, isTrue);
    });
  });

  group('Tratamiento', () {
    test('resumenDosis incluye la vía de administración', () {
      final t = Tratamiento(
        idAdulto: 1,
        idMedicamento: 1,
        cantidadPorToma: '1 tableta',
        fechaInicio: DateTime(2026, 12, 1),
        medicamento: const Medicamento(nombre: 'Losartán', viaAdministracion: 'Oral'),
      );
      expect(t.resumenDosis, '1 tableta · Vía oral');
    });
  });
}
