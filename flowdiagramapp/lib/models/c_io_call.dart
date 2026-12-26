import '../compiler/source_text.dart';

/// Llamada a scanf o printf escrita en C en un nodo de datos.
///
/// Permite mostrar sus partes en el diálogo de entrada y salida.
class CIoCall {
  final bool isRead;

  /// Texto del mensaje de printf; vacío si no tiene o si es scanf.
  final String message;

  /// Variables o expresiones, sin el "&" de scanf.
  final List<String> values;

  /// Tipo ("int", "float", "char" o "string") si scanf pide solo uno.
  final String? inputType;

  const CIoCall._({
    required this.isRead,
    required this.values,
    this.message = '',
    this.inputType,
  });

  static final RegExp _name = RegExp(r'^\s*(scanf|printf)\s*\(');
  static final RegExp _call =
      RegExp(r'^(scanf|printf)\s*\((.*)\)$', dotAll: true);
  static final RegExp _literal = RegExp(r'^"((?:\\.|[^"\\])*)"$');
  static final RegExp _inputFormat = RegExp(r'%\d*(?:l|h)?([difcs])');

  static const Map<String, String> _types = {
    'd': 'int',
    'i': 'int',
    'f': 'float',
    'c': 'char',
    's': 'string',
  };

  /// Si el nodo está escrito directamente en C.
  static bool isWrittenInC(String text) => _name.hasMatch(text);

  /// Partes de [text], o null si no es una única llamada a scanf o printf.
  static CIoCall? parse(String text) {
    final statements = splitTopLevel(text, ';');
    if (statements.length != 1) return null;
    final match = _call.firstMatch(statements.single);
    if (match == null) return null;

    final arguments = splitTopLevel(match.group(2)!, ',');
    final format = arguments.isEmpty
        ? null
        : _literal.firstMatch(arguments.first)?.group(1);
    final values = arguments.skip(format == null ? 0 : 1).toList();

    if (match.group(1) == 'scanf') {
      final types = {
        for (final specifier in _inputFormat.allMatches(format ?? ''))
          _types[specifier.group(1)],
      };
      return CIoCall._(
        isRead: true,
        values: [
          for (final value in values) value.replaceFirst(RegExp(r'^&\s*'), ''),
        ],
        inputType: types.length == 1 ? types.single : null,
      );
    }

    // El salto de línea final lo agrega el generador de código, y "%%" solo
    // hace falta cuando se escribe el printf a mano.
    var message = (format ?? '').replaceFirst(RegExp(r'\\n$'), '');
    if (values.isEmpty) message = message.replaceAll('%%', '%');
    return CIoCall._(isRead: false, message: message, values: values);
  }
}
