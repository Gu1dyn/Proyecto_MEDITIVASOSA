import '../models/medicamento.dart';
import 'repositorio.dart';

class MedicamentoRepository extends Repositorio<Medicamento> {
  @override
  String get tabla => 'medicamento';
  @override
  String get columnaId => 'id_medicamento';
  @override
  int? idDe(Medicamento m) => m.id;
  @override
  Map<String, Object?> aMapa(Medicamento m) => m.toMap();
  @override
  Medicamento desdeMapa(Map<String, Object?> f) => Medicamento.fromMap(f);
}
