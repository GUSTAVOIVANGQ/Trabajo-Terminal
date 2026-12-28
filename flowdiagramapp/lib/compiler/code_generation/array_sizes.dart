part of '../code_generator_advanced.dart';

/// Comprueba los tamaños de los arreglos y dónde se declaran.
///
/// Los que tienen un tamaño variable o valores iniciales se declaran en el
/// lugar donde aparecen, así que solo existen a partir de ahí.
extension _ArraySizeChecks on AdvancedCodeGenerator {
  static const Set<DataType> _countable = {
    DataType.integer, DataType.char, DataType.boolean, //
  };

  void _checkSizes(_FunctionScope scope) {
    _checkParameterSizes(scope);
    for (final (node, declarator) in _arraysOf(scope)) {
      final sizes = bracketTexts(declarator.dimensions);
      final hasValues = declarator.initializer != null;
      final isMissing = [
        for (final (i, size) in sizes.indexed)
          // Con valores iniciales, C cuenta los elementos: "int v[] = {1, 2}".
          size.isEmpty ? i > 0 || !hasValues : (int.tryParse(size) ?? 1) <= 0,
      ];
      if (isMissing.contains(true)) {
        final example = [
          for (final (i, size) in sizes.indexed)
            '[${isMissing[i] ? '5' : size}]',
        ].join();
        _reportError(
          node,
          tr(
              'El arreglo "{0}" necesita un tamaño mayor que cero, por '
              'ejemplo: {1}.',
              [
                declarator.name,
                '${declarator.typeName} '
                    '${declarator.stars}${declarator.name}$example',
              ]),
        );
        continue;
      }
      for (final size in sizes) {
        if (size.isEmpty || _countable.contains(scope.types.typeOf(size))) {
          continue;
        }
        _reportError(
          node,
          tr('El tamaño de "{0}" debe ser un número entero, pero es "{1}".',
              [declarator.name, size]),
        );
      }
      if (hasValues && sizes.any((size) => _NameUse.allIn(size).isNotEmpty)) {
        _reportError(
          node,
          tr(
              'Con valores iniciales, el tamaño de "{0}" debe ser un número. '
              'Escribe el número o asigna los valores después.',
              [declarator.name]),
        );
      }
    }
  }

  /// En C, "int m[n][n]" solo es un parámetro válido si antes está "int n".
  void _checkParameterSizes(_FunctionScope scope) {
    final previous = <String>{};
    for (final parameter in scope.flow.parameters) {
      for (final (i, size) in bracketTexts(parameter.suffix).indexed) {
        if (size.isEmpty && i > 0) {
          _reportError(
            scope.flow.start!,
            tr(
                'El arreglo "{0}" necesita un tamaño mayor que cero, por '
                'ejemplo: {1}.',
                [
                  parameter.name,
                  parameter.declaration
                      .replaceAll(RegExp(r'\]\s*\[\s*\]'), '][5]'),
                ]),
          );
          break;
        }
        for (final use in _NameUse.allIn(size)) {
          if (previous.contains(use.name)) continue;
          _reportError(
            scope.flow.start!,
            tr(
                'La función "{0}" usa "{1}" como tamaño de "{2}". Escribe '
                '"{1}" como parámetro antes de "{2}".',
                [scope.flow.functionName, use.name, parameter.name]),
          );
        }
      }
      previous.add(parameter.name);
    }
  }

  static Iterable<(DiagramNode, FlowDeclarator)> _arraysOf(
      _FunctionScope scope) sync* {
    for (final node in scope.flow.nodes) {
      if (node.type != NodeType.process && node.type != NodeType.preparation) {
        continue;
      }
      for (final statement in splitStatements(node.text)) {
        for (final declarator
            in FlowDeclarator.parse(statement) ?? const <FlowDeclarator>[]) {
          if (declarator.isArray) yield (node, declarator);
        }
      }
    }
  }

  /// Revisa en el código [body] de una función que los arreglos declarados en
  /// su lugar no se usen antes ni fuera de su bloque, y que las variables que
  /// dan su tamaño ya tengan un valor.
  void _checkArrayPlaces(_FunctionScope scope, String body) {
    final lines = [
      for (final line in body.split('\n'))
        if (!line.trimLeft().startsWith('//')) blankTexts(line),
    ];
    int indentOf(int i) => lines[i].length - lines[i].trimLeft().length;

    final checked = <String>{};
    for (final (node, declarator) in _arraysOf(scope)) {
      final name = declarator.name;
      if (!scope.inlineArrays.contains(name) || !checked.add(name)) continue;

      final start = RegExp('^\\s*${RegExp.escape(declarator.typeName)}\\s+'
          '\\**$name\\s*\\[');
      final exists = List.filled(lines.length, false);
      int? place;
      for (var i = 0; i < lines.length; i++) {
        if (!start.hasMatch(lines[i])) continue;
        if (exists[i]) {
          _reportError(
              node, tr('La variable \'{0}\' ya ha sido declarada.', [name]));
          continue;
        }
        place ??= i;
        for (var j = i;
            j < lines.length &&
                (lines[j].trim().isEmpty || indentOf(j) >= indentOf(i));
            j++) {
          exists[j] = true;
        }
      }
      if (place == null) continue;

      _checkSizeValues(scope, node, declarator, lines.take(place));
      final use = RegExp('(?<![\\w.])(?<!->)$name\\b');
      for (var i = 0; i < lines.length; i++) {
        if (exists[i] || !use.hasMatch(lines[i])) continue;
        _reportError(
          node,
          indentOf(place) <= options.indentation.length
              ? tr('El arreglo "{0}" se usa antes de declararse.', [name])
              : tr(
                  'El arreglo "{0}" solo existe dentro de la decisión o el '
                  'ciclo donde se declara. Decláralo antes.',
                  [name]),
        );
        break;
      }
    }
  }

  /// Con un tamaño sin valor, el programa en C fallaría al ejecutarse.
  void _checkSizeValues(_FunctionScope scope, DiagramNode node,
      FlowDeclarator declarator, Iterable<String> before) {
    final parameters = {for (final p in scope.flow.parameters) p.name};
    for (final size in bracketTexts(declarator.dimensions)) {
      for (final path in AccessPath.allIn(AccessPath.prepare(size))) {
        final name = path.name;
        final symbol = scope.symbols.lookup(name);
        if (path.steps.isNotEmpty ||
            parameters.contains(name) ||
            symbol == null ||
            symbol.category == SymbolCategory.array) {
          continue;
        }
        final gives = RegExp('\\b$name\\s*=(?!=)|&\\s*$name\\b');
        if (before.any(gives.hasMatch)) continue;
        _reportError(
          node,
          tr(
              '"{0}" todavía no tiene un valor cuando da el tamaño de "{1}". '
              'Asígnalo o léelo antes.',
              [name, declarator.name]),
        );
      }
    }
  }
}
