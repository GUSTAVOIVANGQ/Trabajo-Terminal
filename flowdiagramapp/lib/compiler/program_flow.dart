/// División del diagrama en flujos: el programa principal y sus funciones.
///
/// Cada nodo "Inicio Nombre(parámetros)" abre una función con variables
/// propias; el resto de los nodos pertenece al programa principal.

import '../models/diagram_node.dart';
import '../models/flow_keywords.dart';
import '../models/terminal_info.dart';
import 'symbol_table.dart';
import 'source_text.dart';

/// Tipo de dato a partir de su nombre en C o en español, o null.
DataType? dataTypeFromName(String name) {
  switch (name.toLowerCase()) {
    case 'int':
    case 'entero':
      return DataType.integer;
    case 'float':
    case 'real':
      return DataType.float;
    case 'double':
      return DataType.double_;
    case 'char':
    case 'caracter':
      return DataType.char;
    case 'bool':
    case 'booleano':
      return DataType.boolean;
    case 'string':
    case 'cadena':
      return DataType.string;
    case 'void':
      return DataType.void_;
    default:
      return null;
  }
}

/// Parámetro de una función definida en el diagrama.
class FlowParameter {
  final String name;
  final DataType type;
  final bool isPointer;
  final bool isArray;

  /// Declaración en C, por ejemplo "int *x".
  final String declaration;

  const FlowParameter({
    required this.name,
    required this.type,
    required this.declaration,
    this.isPointer = false,
    this.isArray = false,
  });

  /// Interpreta "x, float y, int *z, int datos[]". Sin tipo se asume int.
  static List<FlowParameter> parseAll(String text) {
    final parameters = <FlowParameter>[];
    for (final part in splitTopLevel(text, ',')) {
      final match =
          RegExp(r'^(.*?)([A-Za-z_]\w*)\s*((?:\[[^\]]*\])*)$').firstMatch(part);
      if (match == null) continue;
      final prefix = match.group(1)!.trim();
      final typeName = prefix.replaceAll('*', ' ').trim();
      if (typeName.isEmpty && dataTypeFromName(match.group(2)!) != null) {
        continue; // "void" o un tipo sin nombre
      }
      final type = dataTypeFromName(typeName.split(RegExp(r'\s+')).last) ??
          DataType.integer;
      final stars = '*' * '*'.allMatches(prefix).length;
      // Los tipos que la app no modela ("unsigned int") se respetan.
      final cType = typeName.isEmpty
          ? 'int'
          : (dataTypeFromName(typeName)?.cRepresentation ?? typeName);
      parameters.add(FlowParameter(
        name: match.group(2)!,
        type: type,
        isPointer: stars.isNotEmpty,
        isArray: match.group(3)!.isNotEmpty,
        declaration: '$cType $stars${match.group(2)}${match.group(3)}',
      ));
    }
    return parameters;
  }
}

/// Un flujo del diagrama: el programa principal o una función.
class ProgramFlow {
  final DiagramNode? start;

  /// Nombre de la función, o null en el programa principal.
  final String? functionName;
  final List<FlowParameter> parameters;
  final List<DiagramNode> nodes;

  const ProgramFlow({
    required this.start,
    required this.nodes,
    this.functionName,
    this.parameters = const [],
  });

  bool get isMain => functionName == null;

  /// Separa el diagrama. El primer elemento es siempre el programa principal.
  static List<ProgramFlow> split(
    List<DiagramNode> nodes,
    List<Connection> connections,
  ) {
    final outgoing = <String, List<DiagramNode>>{};
    for (final connection in connections) {
      outgoing
          .putIfAbsent(connection.source.id, () => [])
          .add(connection.target);
    }

    Set<String> reachableFrom(DiagramNode start) {
      final visited = <String>{start.id};
      final pending = <DiagramNode>[start];
      while (pending.isNotEmpty) {
        for (final next in outgoing[pending.removeLast().id] ?? const []) {
          if (visited.add(next.id)) pending.add(next);
        }
      }
      return visited;
    }

    DiagramNode? mainStart;
    final functions = <ProgramFlow>[];
    final ownedByFunctions = <String>{};
    for (final node in nodes) {
      final info = TerminalInfo.of(node);
      if (!info.isStart) continue;
      if (!info.isFunction) {
        mainStart ??= node;
        continue;
      }
      final ids = reachableFrom(node);
      ownedByFunctions.addAll(ids);
      functions.add(ProgramFlow(
        start: node,
        functionName: info.functionName,
        parameters: FlowParameter.parseAll(info.parameters),
        nodes: nodes.where((n) => ids.contains(n.id)).toList(),
      ));
    }

    final fromMain =
        mainStart == null ? const <String>{} : reachableFrom(mainStart);
    final mainNodes = nodes
        .where(
            (n) => fromMain.contains(n.id) || !ownedByFunctions.contains(n.id))
        .toList();
    return [
      ProgramFlow(
        start: mainStart ?? (mainNodes.isEmpty ? null : mainNodes.first),
        nodes: mainNodes,
      ),
      ...functions,
    ];
  }
}

/// Una variable dentro de una declaración ("*p = arr", "datos[5]", "x = 1").
class FlowDeclarator {
  final DataType type;
  final String name;
  final String stars;

  /// Dimensiones tal como se escribieron: "[5]" o "[3][3]".
  final String dimensions;
  final String? initializer;

  const FlowDeclarator({
    required this.type,
    required this.name,
    this.stars = '',
    this.dimensions = '',
    this.initializer,
  });

  bool get isPointer => stars.isNotEmpty;
  bool get isArray => dimensions.isNotEmpty;

  /// Los arreglos con valores o con varias dimensiones se declaran en el lugar
  /// donde aparecen; lo demás se declara al principio de la función.
  bool get isInline =>
      isArray &&
      (initializer != null || !RegExp(r'^\[\s*\d+\s*\]$').hasMatch(dimensions));

  String get declaration => '${type.cRepresentation} $stars$name$dimensions';

  static final RegExp _declaration = RegExp(
    r'^(?:const\s+)?(int|float|double|char|bool|entero|real|caracter|cadena|booleano|string)\b\s*(.+)$',
    caseSensitive: false,
    dotAll: true,
  );

  static final RegExp _declarator = RegExp(
      r'^(\**)\s*([A-Za-z_]\w*)\s*((?:\[[^\]]*\]\s*)*)(?:=(?!=)\s*(.+))?$',
      dotAll: true);

  /// Interpreta una sentencia de declaración, o devuelve null si no lo es.
  static List<FlowDeclarator>? parse(String statement) {
    final match = _declaration.firstMatch(statement.trim());
    if (match == null) return null;
    final type = dataTypeFromName(match.group(1)!)!;
    final declarators = <FlowDeclarator>[];
    for (final part in splitTopLevel(match.group(2)!, ',')) {
      final declarator = _declarator.firstMatch(part);
      if (declarator == null) return null;
      declarators.add(FlowDeclarator(
        type: type,
        stars: declarator.group(1)!,
        name: declarator.group(2)!,
        dimensions: declarator.group(3)!.trim(),
        initializer: declarator.group(4)?.trim(),
      ));
    }
    return declarators;
  }
}

/// Qué hace un nodo de datos.
///
/// El verbo del texto manda; sin verbo se usa la metadata y, si tampoco la
/// hay, se considera una salida.
DataVerb dataActionOf(DiagramNode node) {
  final text = node.text.trim();
  if (text.startsWith('scanf')) return DataVerb.read;
  if (text.startsWith('printf')) return DataVerb.write;
  final verb = FlowKeywords.dataVerb(text);
  if (verb != null) return verb;
  if (node.metadata['isReturn'] == true) return DataVerb.returns;
  if (node.metadata['isOutput'] == false ||
      node.metadata['dataDirection'] == 'input') {
    return DataVerb.read;
  }
  return DataVerb.write;
}
