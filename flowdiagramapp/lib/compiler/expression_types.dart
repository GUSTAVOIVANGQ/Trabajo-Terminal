/// Tipo de las expresiones escritas en los nodos.
///
/// Se usa para elegir el formato de printf/scanf y el tipo de retorno de las
/// funciones.

import 'source_text.dart';
import 'symbol_table.dart';

class ExpressionTypes {
  final SymbolTable symbols;

  /// Punteros de la función, con el tipo al que apuntan.
  final Map<String, DataType> pointers;

  /// Tipo de retorno de las funciones definidas en el diagrama.
  final Map<String, DataType> functions;

  const ExpressionTypes({
    required this.symbols,
    this.pointers = const {},
    this.functions = const {},
  });

  static const Set<String> mathFunctions = {
    'sqrt', 'pow', 'fabs', 'sin', 'cos', 'tan', 'log', 'log10', 'exp', //
    'floor', 'ceil', 'round', 'fmod', 'log2', 'cbrt', 'hypot', 'trunc', //
    'asin', 'acos', 'atan', 'atan2',
  };

  static const Set<String> stringFunctions = {
    'strlen', 'strcmp', 'strcpy', 'strcat', //
  };

  static final RegExp _identifier = RegExp(r'^[A-Za-z_]\w*$');
  static final RegExp _call = RegExp(r'^([A-Za-z_]\w*)\s*\((.*)\)$');

  DataType typeOf(String expression) {
    final text = expression.trim();
    if (text.startsWith('"')) return DataType.string;
    if (RegExp(r"^'(\\.|[^'\\])'$").hasMatch(text)) return DataType.char;

    if (_identifier.hasMatch(text)) {
      if (pointers.containsKey(text)) return DataType.pointer;
      final symbol = symbols.lookup(text);
      if (symbol == null) return DataType.integer;
      if (symbol.category == SymbolCategory.array) {
        return symbol.dataType == DataType.char
            ? DataType.string
            : DataType.pointer;
      }
      return symbol.dataType;
    }

    if (RegExp(r'^&\s*[A-Za-z_]').hasMatch(text)) return DataType.pointer;

    // arr[i], *p y *(p + i) tienen el tipo del elemento.
    final element = RegExp(r'^([A-Za-z_]\w*)\s*(\[.*\])$').firstMatch(text) ??
        RegExp(r'^\*\s*\(?\s*([A-Za-z_]\w*)([^()]*)\)?$').firstMatch(text);
    if (element != null) return _elementType(element.group(1)!);

    final call = _call.firstMatch(text);
    if (call != null && splitTopLevel(text, ' ').length == 1) {
      final type = _functionType(call.group(1)!);
      if (type != null) return type;
    }

    return _arithmeticType(text);
  }

  DataType _elementType(String name) =>
      pointers[name] ?? symbols.lookup(name)?.dataType ?? DataType.integer;

  DataType? _functionType(String name) {
    if (functions.containsKey(name)) return functions[name];
    if (mathFunctions.contains(name)) return DataType.double_;
    if (stringFunctions.contains(name)) return DataType.integer;
    return null;
  }

  DataType _arithmeticType(String expression) {
    // Una comparación siempre da un entero.
    if (RegExp(r'==|!=|<=|>=|&&|\|\||[<>!]').hasMatch(expression)) {
      return DataType.integer;
    }
    var result = DataType.integer;
    // Los índices de los arreglos no influyen en el tipo del resultado.
    final operands = expression.replaceAll(RegExp(r'\[[^\]]*\]'), '');
    for (final match
        in RegExp(r'\d+\.\d*|\.\d+|[A-Za-z_]\w*').allMatches(operands)) {
      final token = match.group(0)!;
      final DataType type;
      if (token.contains('.')) {
        type = DataType.float;
      } else {
        type = _functionType(token) ??
            (token == 'double'
                ? DataType.double_
                : token == 'float'
                    ? DataType.float
                    : _elementType(token));
      }
      if (type == DataType.double_) return DataType.double_;
      if (type == DataType.float) result = DataType.float;
    }
    return result;
  }
}
