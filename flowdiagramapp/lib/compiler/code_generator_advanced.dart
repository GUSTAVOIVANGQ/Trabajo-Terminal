/// Advanced Code Generator for FlowCode Diagram Compiler
/// Phase 5: Generates C code from the diagram and the symbol tables
///
/// Es el único generador de la aplicación: la pantalla de resultados, la
/// exportación a .c y la opción de compartir usan su salida.

import '../models/c_io_call.dart';
import '../models/diagram_node.dart';
import '../models/flow_keywords.dart';
import '../models/terminal_info.dart';
import 'symbol_table.dart';
import 'compiler_errors.dart';
import 'expression_types.dart';
import 'program_flow.dart';
import 'source_text.dart';
import 'structs.dart';
import '../l10n/app_text.dart';

part 'code_generation/codegen_options.dart';
part 'code_generation/flow_analysis.dart';
part 'code_generation/function_checks.dart';
part 'code_generation/array_checks.dart';
part 'code_generation/array_sizes.dart';
part 'code_generation/struct_checks.dart';
part 'code_generation/node_code.dart';
part 'code_generation/input_prompts.dart';
part 'code_generation/control_flow_code.dart';
part 'code_generation/loop_code.dart';

/// Un flujo del diagrama junto con las variables que le pertenecen.
class FlowUnit {
  final ProgramFlow flow;
  final SymbolTable symbolTable;

  const FlowUnit(this.flow, this.symbolTable);
}

/// Datos de la función que se está generando.
class _FunctionScope {
  final ProgramFlow flow;
  final SymbolTable symbols;
  final DataType returnType;
  final ExpressionTypes types;

  /// Cadenas que se leen del teclado: necesitan memoria propia (char[]).
  final Set<String> textBuffers;

  /// Arreglos que se declaran donde aparecen y no al principio.
  final Set<String> inlineArrays;

  const _FunctionScope({
    required this.flow,
    required this.symbols,
    required this.returnType,
    required this.types,
    required this.textBuffers,
    required this.inlineArrays,
  });

  /// Sentencia para terminar antes de llegar al final del código.
  String get earlyReturn =>
      !flow.isMain && returnType == DataType.void_ ? 'return;' : 'return 0;';
}

/// Advanced code generator that uses the symbol table for type information
class AdvancedCodeGenerator {
  final CodeGenOptions options;
  final List<CompilerError> _errors = [];
  late _FlowGraph _graph;
  late _FunctionScope _scope;
  late StructTable _structs;
  int _emittedNodes = 0;

  AdvancedCodeGenerator({this.options = CodeGenOptions.defaults});

  /// Collapses visual newlines (from text wrapping in diagram nodes) into
  /// single spaces, so "int a,\nb, c" stays on one line.
  String _normalizeNodeText(String text) =>
      text.replaceAll(RegExp(r'\s+'), ' ').trim();

  /// Generate C code from the program flows.
  ///
  /// El primer elemento de [units] es el programa principal; el resto, las
  /// funciones.
  CodeGenerationResult generate({
    required List<FlowUnit> units,
    required List<Connection> connections,
  }) {
    final stopwatch = Stopwatch()..start();
    _errors.clear();
    _emittedNodes = 0;
    _graph = _FlowGraph(connections);

    _structs = StructTable.of({
      for (final unit in units)
        for (final node in unit.flow.nodes) node.id: node,
    }.values);
    for (final problem in _structs.problems) {
      _reportError(problem.node, problem.message);
    }

    final scopes = _createScopes(units);
    final functions = scopes.skip(1).toList();
    _checkFunctions(functions);
    final functionsByName = {
      for (final scope in functions) scope.flow.functionName!: scope,
    };
    for (final scope in scopes) {
      _checkCalls(scope, functionsByName);
      _checkSizes(scope);
      _checkArrays(scope);
      _checkStructs(scope);
    }
    final body = StringBuffer();

    // Con varias funciones, una puede llamar a otra definida más abajo.
    if (functions.length > 1) {
      for (final scope in functions) {
        body.writeln('${_signature(scope)};');
      }
      body.writeln('');
    }
    for (final scope in functions) {
      _generateFunction(scope, body);
      body.writeln('');
    }
    _generateFunction(scopes.first, body);

    final buffer = StringBuffer();
    _generateHeader(buffer);
    _generateIncludes(buffer, body.toString());
    buffer.write(_structs.code);
    buffer.write(body);
    stopwatch.stop();

    final code = buffer.toString();
    return CodeGenerationResult(
      success: _errors.isEmpty,
      code: code,
      errors: List.from(_errors),
      metrics: CodeGenMetrics(
        linesOfCode: code.split('\n').length,
        functionsGenerated: scopes.length,
        variablesUsed: units.fold(
            0, (total, unit) => total + unit.symbolTable.symbolCount),
        generationTimeMs: stopwatch.elapsedMilliseconds,
      ),
    );
  }

  /// Tipo que devuelve cada función de [functions]: el elegido por el usuario
  /// o, si no eligió, el que se deduce de sus "return".
  static Map<String, DataType> inferReturnTypes(
    List<FlowUnit> functions, {
    StructTable structs = const StructTable.empty(),
  }) {
    final returnTypes = <String, DataType>{
      for (final unit in functions)
        unit.flow.functionName!: unit.flow.returnType ?? DataType.integer,
    };
    // El tipo de una función puede depender del de otra: con tantas pasadas
    // como funciones, el dato llega a todas.
    for (var pass = 0; pass < functions.length; pass++) {
      for (final unit in functions) {
        returnTypes[unit.flow.functionName!] = unit.flow.returnType ??
            _returnTypeOf(unit.flow, _typesOf(unit, returnTypes, structs));
      }
    }
    return returnTypes;
  }

  static ExpressionTypes _typesOf(FlowUnit unit,
          Map<String, DataType> returnTypes, StructTable structs) =>
      ExpressionTypes(
        symbols: unit.symbolTable,
        pointers: _pointersOf(unit.flow),
        functions: returnTypes,
        structs: structs,
        structVariables: _structVariablesOf(unit.flow),
      );

  List<_FunctionScope> _createScopes(List<FlowUnit> units) {
    final returnTypes =
        inferReturnTypes(units.skip(1).toList(), structs: _structs);
    return [
      for (final unit in units)
        _FunctionScope(
          flow: unit.flow,
          symbols: unit.symbolTable,
          returnType: returnTypes[unit.flow.functionName] ?? DataType.integer,
          types: _typesOf(unit, returnTypes, _structs),
          textBuffers: _textBuffersOf(unit),
          inlineArrays: {
            for (final declarator in _declaratorsOf(unit.flow))
              if (declarator.isInline) declarator.name,
          },
        ),
    ];
  }

  static Iterable<FlowDeclarator> _declaratorsOf(ProgramFlow flow) sync* {
    for (final node in flow.nodes) {
      if (node.type != NodeType.process && node.type != NodeType.preparation) {
        continue;
      }
      for (final statement in splitStatements(node.text)) {
        yield* FlowDeclarator.parse(statement) ?? const [];
      }
    }
  }

  static Map<String, DataType> _pointersOf(ProgramFlow flow) => {
        for (final parameter in flow.parameters)
          if (parameter.isPointer) parameter.name: parameter.type,
        for (final declarator in _declaratorsOf(flow))
          if (declarator.isPointer) declarator.name: declarator.type,
      };

  static Map<String, String> _structVariablesOf(ProgramFlow flow) => {
        for (final parameter in flow.parameters)
          if (parameter.structName != null)
            parameter.name: parameter.structName!,
        for (final declarator in _declaratorsOf(flow))
          if (declarator.structName != null)
            declarator.name: declarator.structName!,
      };

  Set<String> _textBuffersOf(FlowUnit unit) {
    final parameters = unit.flow.parameters.map((p) => p.name).toSet();
    final names = <String>{};
    for (final node in unit.flow.nodes) {
      if (node.type != NodeType.data || dataActionOf(node) != DataVerb.read) {
        continue;
      }
      for (final match
          in RegExp(r'(?<![\w.])(?<!->)[A-Za-z_]\w*').allMatches(node.text)) {
        final name = match.group(0)!;
        final symbol = unit.symbolTable.lookup(name);
        if (symbol?.dataType == DataType.string && !parameters.contains(name)) {
          names.add(name);
        }
      }
    }
    return names;
  }

  /// Tipo que devuelve una función según sus nodos "return".
  static DataType _returnTypeOf(ProgramFlow flow, ExpressionTypes types) {
    final returned = _returnedValues(flow);
    return returned.isEmpty
        ? DataType.void_
        : types.typeOf(returned.first.value);
  }

  /// Valores que devuelve una función y el nodo donde lo hace.
  static List<MapEntry<DiagramNode, String>> _returnedValues(
          ProgramFlow flow) =>
      [
        for (final node in flow.nodes)
          if (node.type == NodeType.data || node.type == NodeType.process)
            for (final statement in splitStatements(node.text))
              if (FlowKeywords.dataVerb(statement) == DataVerb.returns &&
                  FlowKeywords.withoutDataVerb(statement).isNotEmpty)
                MapEntry(node, FlowKeywords.withoutDataVerb(statement)),
      ];

  String _signature(_FunctionScope scope) {
    if (scope.flow.isMain) return 'int main()';
    final parameters =
        scope.flow.parameters.map((p) => p.declaration).join(', ');
    final struct = scope.flow.returnType == null
        ? _StructChecks._returnedStruct(scope)
        : null;
    final type = struct ??
        (scope.returnType == DataType.pointer
            ? 'int*'
            : scope.returnType.cRepresentation);
    return '$type ${scope.flow.functionName}($parameters)';
  }

  void _generateFunction(_FunctionScope scope, StringBuffer buffer) {
    _scope = scope;
    if (options.includeComments && !scope.flow.isMain) {
      buffer.writeln(tr('// Función: {0}', [scope.flow.functionName]));
    }
    buffer.writeln('${_signature(scope)} {');
    final bodyStart = buffer.length;

    final declarations = _declarations(scope);
    if (declarations.isNotEmpty) {
      for (final line in declarations) {
        buffer.writeln('${options.indentation}$line');
      }
      buffer.writeln('');
    }

    _emitSequence(
        scope.flow.start, const _FlowContext(), buffer, options.indentation);
    _checkArrayPlaces(scope, buffer.toString().substring(bodyStart));

    if (scope.flow.isMain) {
      if (!buffer
          .toString()
          .trimRight()
          .endsWith('\n${options.indentation}return 0;')) {
        buffer.writeln('');
        buffer.writeln('${options.indentation}return 0;');
      }
    }
    buffer.writeln('}');
  }

  /// Declaraciones de las variables al principio de la función.
  List<String> _declarations(_FunctionScope scope) {
    final declarators = _declaratorsOf(scope.flow).toList();
    // La tabla de símbolos no guarda a qué apuntan ni qué estructura son.
    final written = {
      for (final d in declarators)
        if ((d.isPointer || d.structName != null) &&
            !scope.inlineArrays.contains(d.name))
          d.name: d,
    };
    final declaredElsewhere = {
      for (final parameter in scope.flow.parameters) parameter.name,
      ...scope.inlineArrays,
      ...written.keys,
      ...scope.textBuffers,
      for (final node in scope.flow.nodes)
        if (node.type == NodeType.preparation)
          if (_forDeclarators(node) case final variables
              when variables.isNotEmpty && _isLocalToLoop(node, variables))
            for (final variable in variables) variable.name,
    };
    return [
      ...scope.symbols
          .generateCDeclarations(excludeVars: declaredElsewhere)
          .split('\n')
          .where((line) => line.trim().isNotEmpty),
      for (final variable in written.values) '${variable.declaration};',
      // "static": un texto que se devuelve debe seguir existiendo al salir.
      for (final name in scope.textBuffers)
        '${scope.returnType == DataType.string ? 'static ' : ''}'
            'char $name[$textBufferSize];',
    ];
  }

  /// Generate the header comment
  void _generateHeader(StringBuffer buffer) {
    buffer.writeln(tr(
        '// Código C generado automáticamente a partir del diagrama de flujo'));
    if (options.includeTimestamp) {
      buffer.writeln(tr('// Generado el {0}', [DateTime.now()]));
    }
    buffer.writeln('');
  }

  /// Generate #include statements
  void _generateIncludes(StringBuffer buffer, String body) {
    bool uses(Set<String> functions) =>
        RegExp('\\b(${functions.join('|')})\\s*\\(').hasMatch(body);

    buffer.writeln('#include <stdio.h>');
    buffer.writeln('#include <stdlib.h>');
    buffer.writeln('#include <stdbool.h>');
    if (uses(ExpressionTypes.mathFunctions)) {
      buffer.writeln('#include <math.h>');
    }
    if (uses(ExpressionTypes.stringFunctions)) {
      buffer.writeln('#include <string.h>');
    }
    buffer.writeln('');
  }
}
