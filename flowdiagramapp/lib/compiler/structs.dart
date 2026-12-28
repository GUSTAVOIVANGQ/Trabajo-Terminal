/// Estructuras ("struct") que declara el diagrama y acceso a sus campos.

import '../l10n/app_text.dart';
import '../models/diagram_node.dart';
import 'program_flow.dart';
import 'source_text.dart';
import 'symbol_table.dart';

/// Lo que hay guardado en una variable, un elemento o un campo.
class ValueShape {
  final DataType type;

  /// Nombre de la estructura, si es una o apunta a una.
  final String? structName;
  final bool isPointer;

  /// Dimensiones que faltan por indicar: 1 en "v" de "int v[5]", 0 en "v[2]".
  final int dimensions;

  const ValueShape(
    this.type, {
    this.structName,
    this.isPointer = false,
    this.dimensions = 0,
  });

  /// Un texto guardado en un arreglo de char.
  bool get isText => !isPointer && dimensions == 1 && type == DataType.char;

  bool get isWholeStruct =>
      !isPointer && dimensions == 0 && type == DataType.struct_;

  DataType get dataType {
    if (isText) return DataType.string;
    return isPointer || dimensions > 0 ? DataType.pointer : type;
  }
}

/// Un paso de un acceso: "[i]", ".x" o "->x".
class AccessStep {
  /// Campo al que se accede, o null si es un índice.
  final String? field;
  final bool isArrow;

  /// Dónde empieza dentro del código.
  final int start;

  const AccessStep(this.start, {this.field, this.isArrow = false});
}

/// Una variable con los índices y campos que la siguen: "puntos[i].x".
class AccessPath {
  final String name;
  final List<AccessStep> steps;
  final int start;
  final int end;

  const AccessPath(this.name, this.steps, this.start, this.end);

  bool get hasFields => steps.any((step) => step.field != null);

  static final RegExp _name = RegExp(r'(?<![\w.])(?<!->)[A-Za-z_]\w*');
  static final RegExp _member = RegExp(r'\s*(\.|->)\s*([A-Za-z_]\w*)');
  static final RegExp _index = RegExp(r'\s*\[');
  static final RegExp _pointed =
      RegExp(r'\(\s*\*\s*([A-Za-z_]\w*)\s*\)\s*\.(?=\s*[A-Za-z_])');

  /// [code] listo para buscar accesos: sin textos y con "(*p).x" como "p->x".
  static String prepare(String code) => blankTexts(code)
      .replaceAllMapped(_pointed, (match) => '${match.group(1)}->');

  /// Accesos que hay en [code], que debe venir de [prepare].
  static List<AccessPath> allIn(String code) =>
      [for (final match in _name.allMatches(code)) _at(code, match)];

  /// [text] como un solo acceso, o null si es otra cosa.
  static AccessPath? parse(String text) {
    final code = prepare(text.trim());
    final match = _name.matchAsPrefix(code);
    if (match == null) return null;
    final path = _at(code, match);
    return path.end == code.length ? path : null;
  }

  static AccessPath _at(String code, Match name) {
    final steps = <AccessStep>[];
    var end = name.end;
    while (true) {
      final member = _member.matchAsPrefix(code, end);
      if (member != null) {
        steps.add(AccessStep(end,
            field: member.group(2), isArrow: member.group(1) == '->'));
        end = member.end;
        continue;
      }
      final index = _index.matchAsPrefix(code, end);
      final close = index == null ? -1 : closingIndex(code, index.end - 1);
      if (close < 0) break;
      steps.add(AccessStep(end));
      end = close + 1;
    }
    return AccessPath(name.group(0)!, steps, name.start, end);
  }
}

/// Campo de una estructura.
class StructField {
  final String name;
  final ValueShape shape;

  /// Declaración en C, por ejemplo "char nombre[30]".
  final String declaration;

  const StructField(this.name, this.shape, this.declaration);
}

/// Una estructura declarada en el diagrama.
class StructType {
  final String name;
  final Map<String, StructField> fields;

  const StructType(this.name, this.fields);
}

/// Un error al declarar una estructura y el nodo donde está.
class StructProblem {
  final DiagramNode node;
  final String message;

  const StructProblem(this.node, this.message);
}

/// Todas las estructuras del diagrama.
///
/// Se pueden usar en cualquier flujo, sin importar en cuál se declararon.
class StructTable {
  final Map<String, StructType> _types;
  final List<StructProblem> problems;

  const StructTable.empty()
      : _types = const {},
        problems = const [];

  StructTable._(this._types, this.problems);

  StructType? operator [](String? name) => _types[name];
  bool contains(String name) => _types.containsKey(name);

  factory StructTable.of(Iterable<DiagramNode> nodes) {
    final types = <String, StructType>{};
    final owners = <String, DiagramNode>{};
    final problems = <StructProblem>[];
    for (final node in nodes) {
      if (node.type != NodeType.process && node.type != NodeType.preparation) {
        continue;
      }
      for (final statement in splitStatements(node.text)) {
        final struct = StructStatement.parse(statement);
        final body = struct?.body;
        if (struct == null || body == null) continue;
        void report(String message) =>
            problems.add(StructProblem(node, message));

        final name = struct.name;
        if (name == null) {
          report(tr('La estructura necesita un nombre, por ejemplo: '
              'struct Punto { int x; int y; }'));
          continue;
        }
        if (types.containsKey(name)) {
          report(tr(
              'Hay dos estructuras llamadas "{0}". Cambia el nombre de una.',
              [name]));
          continue;
        }
        if (FlowDeclarator.parse(statement) == null) {
          report(tr('Falta ";" después de la estructura "{0}".', [name]));
        }
        types[name] = StructType(name, _parseFields(name, body, report));
        owners[name] = node;
      }
    }
    final table = StructTable._(types, problems);
    for (final type in types.values) {
      table._checkFields(type, owners[type.name]!);
    }
    return table;
  }

  static Map<String, StructField> _parseFields(
      String struct, String body, void Function(String) report) {
    final fields = <String, StructField>{};
    for (final text in splitTopLevel(body, ';')) {
      final declarators = FlowDeclarator.parse(text) ?? const [];
      final isValid = declarators.isNotEmpty &&
          StructStatement.parse(text)?.body == null &&
          declarators.every((d) =>
              d.initializer == null &&
              d.sizes.every((size) => size > 0) &&
              !fields.containsKey(d.name));
      if (!isValid) {
        report(tr(
            'No se reconoce el campo "{0}" de la estructura "{1}". '
            'Escríbelo como en "int x;".',
            [text, struct]));
        continue;
      }
      for (final d in declarators) {
        // Un texto necesita su propia memoria para poder guardarse.
        final isText = d.type == DataType.string && !d.isPointer;
        fields[d.name] = StructField(
          d.name,
          ValueShape(
            isText ? DataType.char : d.type,
            structName: d.structName,
            isPointer: d.isPointer,
            dimensions: isText ? 1 : d.sizes.length,
          ),
          isText ? 'char ${d.name}[$textBufferSize]' : d.declaration,
        );
      }
    }
    if (body.isEmpty) {
      report(tr('La estructura "{0}" no tiene campos.', [struct]));
    }
    return fields;
  }

  void _checkFields(StructType type, DiagramNode node) {
    for (final field in type.fields.values) {
      final used = field.shape.structName;
      if (used != null && !contains(used)) {
        problems.add(StructProblem(node, unknownStruct(used)));
      }
    }
    if (_contains(type, type.name, {})) {
      problems.add(StructProblem(
          node,
          tr(
              'La estructura "{0}" no puede contenerse a sí misma. '
              'Usa un puntero: struct {0} *siguiente.',
              [type.name])));
    }
  }

  /// Si [type] guarda dentro una estructura [name], directa o indirectamente.
  bool _contains(StructType type, String name, Set<String> visited) =>
      _partsOf(type).any((part) =>
          part.name == name ||
          visited.add(part.name) && _contains(part, name, visited));

  /// Estructuras guardadas dentro de [type]. Un puntero no la guarda.
  Iterable<StructType> _partsOf(StructType type) => type.fields.values
      .where((field) => !field.shape.isPointer)
      .map((field) => this[field.shape.structName])
      .nonNulls;

  static String unknownStruct(String name) => tr(
      'No existe la estructura "{0}". Agrega un proceso que la declare: '
      'struct {0} { int x; }',
      [name]);

  /// Declaraciones en C. Cada estructura va después de las que contiene.
  String get code {
    final buffer = StringBuffer();
    final written = <String>{};
    void write(StructType type) {
      if (!written.add(type.name)) return;
      _partsOf(type).forEach(write);
      buffer.writeln('struct ${type.name} {');
      for (final field in type.fields.values) {
        buffer.writeln('  ${field.declaration};');
      }
      buffer.writeln('};');
      buffer.writeln('');
    }

    _types.values.forEach(write);
    return buffer.toString();
  }
}
