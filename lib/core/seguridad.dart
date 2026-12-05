import 'dart:convert';
import 'package:crypto/crypto.dart';

/// Las claves y el PIN nunca se guardan en texto plano (Ley 1581 de 2012).
class Seguridad {
  static String hash(String texto) =>
      sha256.convert(utf8.encode('meditibasosa:$texto')).toString();
}
