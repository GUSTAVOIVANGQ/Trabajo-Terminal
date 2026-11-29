part of '../code_generator_advanced.dart';

/// Generación de código C para nodos terminales, de proceso y de entrada/salida.
extension _CodeGenNodeCode on AdvancedCodeGenerator {
  /// Generate C code for a single node
  void _generateNodeCode(
    DiagramNode node,
    List<DiagramNode> allNodes,
    List<Connection> connections,
    SymbolTable symbolTable,
    StringBuffer buffer, {
    String? overrideIndent,
  }) {
    if (_emittedNodeIds.contains(node.id)) {
      return;
    }
    _emittedNodeIds.add(node.id);

    final indent = overrideIndent ?? options.indentation;

    switch (node.type) {
      case NodeType.terminal:
        _generateTerminalCode(node, buffer, indent);
        break;
      case NodeType.process:
        // Detectar si es el inicio de un do-while
        if (_isDoWhileBodyNode(node)) {
          _generateDoWhileFromBody(
              node, allNodes, connections, symbolTable, buffer, indent);
        } else {
          _generateProcessCode(node, symbolTable, buffer, indent);
        }
        break;
      case NodeType.data:
        // Detectar si es el inicio de un do-while (nodos data también pueden ser body)
        if (_isDoWhileBodyNode(node)) {
          _generateDoWhileFromBody(
              node, allNodes, connections, symbolTable, buffer, indent);
        } else {
          _generateDataCode(node, symbolTable, buffer, indent);
        }
        break;
      case NodeType.decision:
        // Detectar si es la condición de un do-while (ya procesada)
        if (_isDoWhileConditionNode(node)) {
          // La condición ya fue procesada desde el nodo body, omitir
          // Pero debemos seguir las conexiones de salida (rama "No"/exit)
          _skipToDoWhileExit(node, allNodes, connections, symbolTable, buffer);
          break;
        }
        // Detectar si es un ciclo while (decision con back-edge)
        if (_isWhileLoopDecision(node, connections)) {
          _generateWhileFromDecision(
              node, allNodes, connections, symbolTable, buffer, indent);
          break;
        }
        _generateDecisionCode(
            node, allNodes, connections, symbolTable, buffer, indent);
        break;
      case NodeType.preparation:
        _generateLoopCode(
            node, allNodes, connections, symbolTable, buffer, indent);
        break;
      case NodeType.predefinedProcess:
        _generateSubprocessCode(node, buffer, indent);
        break;
      case NodeType.comment:
        _generateCommentCode(node, buffer, indent);
        break;
      case NodeType.connector:
      case NodeType.offPageConnector:
        // Connectors don't generate code
        break;
      // ISO 5807 Data Symbols - not used for basic code generation
      case NodeType.storedData:
      case NodeType.internalStorage:
      case NodeType.sequentialStorage:
      case NodeType.directStorage:
      case NodeType.document:
      case NodeType.manualInput:
      case NodeType.card:
      case NodeType.punchedTape:
      case NodeType.display:
      // ISO 5807 Process Symbols - not used for basic code generation
      case NodeType.manualOperation:
      case NodeType.parallelMode:
      case NodeType.loopLimit:
      case NodeType.collate:
      case NodeType.summingJunction:
      // ISO 5807 Special Symbols
      case NodeType.annotation:
        // These node types are not supported for code generation yet
        if (options.includeComments) {
          buffer.writeln('$indent// [Nodo no soportado: ${node.type.name}]');
        }
        break;
    }
  }

  /// Generate code for terminal nodes (start/end)
  void _generateTerminalCode(
      DiagramNode node, StringBuffer buffer, String indent) {
    if (options.includeComments) {
      final isStart = node.text.toLowerCase().contains('inicio') ||
          node.text.toLowerCase().contains('start');
      if (isStart) {
        buffer.writeln('$indent// Inicio del programa');
      } else {
        buffer.writeln('$indent// Fin del programa');
      }
    }
  }

  /// Generate code for process nodes - SUPPORTS MULTIPLE VARIABLE DECLARATIONS
  /// AND MULTIPLE ASSIGNMENTS ON SEPARATE LINES
  void _generateProcessCode(
    DiagramNode node,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
  ) {
    final text = _normalizeNodeText(node.text);
    if (text.isEmpty) return;

    // ── Multi-line assignment detection ──
    // When a process node contains multiple newline-separated assignments
    // (e.g. "temp = arr[j]\narr[j] = arr[j+1]\narr[j+1] = temp"),
    // _normalizeNodeText collapses them into one line, breaking the code.
    // Detect this pattern using the ORIGINAL text and emit each assignment
    // as a separate C statement.
    final rawLines = node.text
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    if (rawLines.length > 1) {
      // Check that the text is NOT a single type-declaration with commas
      // (e.g. "int a,\nb, c" should still be handled by the declaration path).
      final firstLineIsDecl = RegExp(
        r'^(int|float|double|char|bool)\s+',
      ).hasMatch(rawLines.first);

      if (!firstLineIsDecl) {
        // Verify each line looks like an assignment or an increment/decrement.
        final assignOrIncRegex = RegExp(
          r'^[a-zA-Z_][a-zA-Z0-9_]*(\[[^\]]*\])?\s*' // lhs (var or arr[expr])
          r'(=|\+=|-=|\*=|/=|%=)\s*' // assignment operator
          r'.+$', // rhs
        );
        final incDecRegex = RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*(\+\+|--)$');

        final allAreAssignments = rawLines.every(
          (line) =>
              assignOrIncRegex.hasMatch(line) || incDecRegex.hasMatch(line),
        );

        if (allAreAssignments) {
          if (options.includeComments) {
            buffer.writeln('$indent// Proceso: $text');
          }
          for (final line in rawLines) {
            final normalized = line.trim();
            if (normalized.endsWith(';')) {
              buffer.writeln('$indent$normalized');
            } else {
              buffer.writeln('$indent$normalized;');
            }
          }
          return;
        }
      }
    }

    // Check if it's a variable declaration (e.g., "int a, b" or "float x = 0.0").
    // NOTE: comment emission is deferred to after this block so we can suppress
    // it when all variables are already declared in the symbol table.
    final multiDeclMatch =
        RegExp(r'^(int|float|double|char|bool)\s+(.+)$').firstMatch(text);
    if (multiDeclMatch != null) {
      final type = multiDeclMatch.group(1)!;
      var varsSection = multiDeclMatch.group(2)!.trim();
      if (varsSection.endsWith(';')) {
        varsSection = varsSection.substring(0, varsSection.length - 1).trim();
      }

      // Detect array initialization: type name[size] = {values}
      // In C, brace-initialization can ONLY happen at declaration time,
      // so we emit the full declaration here (the symbol table header skips it).
      final arrayInitMatch = RegExp(
        r'^([a-zA-Z_]\w*)\s*\[\s*(\d+)\s*\]\s*=\s*(\{.+\})$',
      ).firstMatch(varsSection);
      if (arrayInitMatch != null) {
        if (options.includeComments) {
          buffer.writeln('$indent// Proceso: $text');
        }
        buffer.writeln('$indent$text;');
        return;
      }

      final declarationParts = <String>[];
      final assignmentParts = <String>[];

      for (final rawPart in varsSection.split(',')) {
        final part = rawPart.trim();
        if (part.isEmpty) continue;

        // Detect array declaration: name[size]  →  already emitted by generateCDeclarations
        final arrayDeclMatch =
            RegExp(r'^([a-zA-Z_][a-zA-Z0-9_]*)\s*\[\s*(\d+)\s*\]$')
                .firstMatch(part);
        if (arrayDeclMatch != null) {
          // Already declared as array in symbol table → skip re-declaration
          continue;
        }

        final assignMatch =
            RegExp(r'^([a-zA-Z_][a-zA-Z0-9_]*)\s*=\s*(.+)$').firstMatch(part);
        if (assignMatch != null) {
          final varName = assignMatch.group(1)!;
          final value = assignMatch.group(2)!.trim();
          final hasSymbol = symbolTable.lookup(varName) != null;
          if (hasSymbol) {
            assignmentParts.add('$varName = $value;');
          } else {
            declarationParts.add('$varName = $value');
          }
          continue;
        }

        if (RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$').hasMatch(part)) {
          final hasSymbol = symbolTable.lookup(part) != null;
          if (!hasSymbol) {
            declarationParts.add(part);
          }
        } else {
          // Fallback: emit the original statement if parsing fails.
          if (options.includeComments) {
            buffer.writeln('$indent// Proceso: $text');
          }
          if (!text.endsWith(';')) {
            buffer.writeln('$indent$text;');
          } else {
            buffer.writeln('$indent$text');
          }
          return;
        }
      }

      // Only emit comment and code when there is something to output.
      if (declarationParts.isNotEmpty || assignmentParts.isNotEmpty) {
        if (options.includeComments) {
          buffer.writeln('$indent// Proceso: $text');
        }
        if (declarationParts.isNotEmpty) {
          buffer.writeln('$indent$type ${declarationParts.join(', ')};');
        }
        for (final assignment in assignmentParts) {
          buffer.writeln('$indent$assignment');
        }
      }
      // Always return after handling a type-declaration node to prevent
      // fallthrough to the generic emitter below.
      return;
    }

    if (options.includeComments) {
      buffer.writeln('$indent// Proceso: $text');
    }

    // Check for assignment
    final assignmentMatch =
        RegExp(r'^([a-zA-Z_][a-zA-Z0-9_]*(\[[^\]]*\])?)\s*=\s*(.+)$')
            .firstMatch(text);
    if (assignmentMatch != null) {
      final varName = assignmentMatch.group(1)!;
      final expression = assignmentMatch.group(3)!;
      buffer.writeln('$indent$varName = $expression;');
      return;
    }

    // Check for increment/decrement
    if (text.endsWith('++') || text.endsWith('--')) {
      buffer.writeln('$indent$text;');
      return;
    }

    // Default: treat as expression statement
    if (!text.endsWith(';')) {
      buffer.writeln('$indent$text;');
    } else {
      buffer.writeln('$indent$text');
    }
  }

  /// Generate code for data (I/O) nodes - IMPROVED for multiple variables
  void _generateDataCode(
    DiagramNode node,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
  ) {
    final text = _normalizeNodeText(node.text);
    final lowerText = text.toLowerCase();

    if (options.includeComments) {
      buffer.writeln('$indent// Dato: $text');
    }

    // Determine if it's input or output
    final isOutput = lowerText.startsWith('escribir') ||
        lowerText.startsWith('mostrar') ||
        lowerText.startsWith('imprimir') ||
        lowerText.startsWith('print') ||
        lowerText.contains('salida') ||
        (node.metadata['isOutput'] == true);

    if (isOutput) {
      _generateOutputCode(node, text, symbolTable, buffer, indent);
    } else {
      _generateInputCode(node, text, symbolTable, buffer, indent);
    }
  }

  /// Generate printf statement for output - HANDLES MULTIPLE VARIABLES
  void _generateOutputCode(
    DiagramNode node,
    String text,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
  ) {
    // Extract content to output (remove keywords)
    String content = text;
    for (final keyword in [
      'escribir',
      'mostrar',
      'imprimir',
      'print',
      'salida'
    ]) {
      if (content.toLowerCase().startsWith(keyword)) {
        content = content.substring(keyword.length).trim();
        break;
      }
    }

    // Check for string literal
    final stringMatch = RegExp(r'^"([^"]*)"(.*)$').firstMatch(content);
    if (stringMatch != null) {
      final stringContent = stringMatch.group(1)!;
      final afterString = stringMatch.group(2)!.trim();

      if (afterString.isNotEmpty) {
        // There are variables after the string
        final vars = _extractVariables(afterString);
        if (vars.isNotEmpty) {
          final formatParts = <String>[];
          final varList = <String>[];

          for (final varName in vars) {
            final formatSpec =
                _getFormatSpecifierForVariable(varName, symbolTable);
            formatParts.add(formatSpec);
            varList.add(varName);
          }

          buffer.writeln(
              '${indent}printf("$stringContent ${formatParts.join(' ')}\\n", ${varList.join(', ')});');
          return;
        }
      }

      // Just a string literal
      buffer.writeln('${indent}printf("$stringContent\\n");');
      return;
    }

    // Check for multiple variables separated by comma
    if (content.contains(',')) {
      final vars = _extractVariables(content);
      if (vars.isNotEmpty) {
        final formatParts = <String>[];
        final varList = <String>[];

        for (final varName in vars) {
          final formatSpec =
              _getFormatSpecifierForVariable(varName, symbolTable);
          formatParts.add(formatSpec);
          varList.add(varName);
        }

        buffer.writeln(
            '${indent}printf("${formatParts.join(' ')}\\n", ${varList.join(', ')});');
        return;
      }
    }

    // Single variable
    if (_isValidIdentifier(content)) {
      final formatSpec = _getFormatSpecifierForVariable(content, symbolTable);
      buffer.writeln('${indent}printf("$formatSpec\\n", $content);');
      return;
    }

    // Array element access: name[expr] (e.g. arr[i], arr[j+1], matrix[i*n+j])
    final arrayAccessMatch =
        RegExp(r'^([a-zA-Z_][a-zA-Z0-9_]*)\s*\[(.+)\]$').firstMatch(content);
    if (arrayAccessMatch != null) {
      final arrName = arrayAccessMatch.group(1)!;
      final indexExpr = arrayAccessMatch.group(2)!.trim();
      final formatSpec = _getFormatSpecifierForVariable(arrName, symbolTable);
      buffer
          .writeln('${indent}printf("$formatSpec\\n", $arrName[$indexExpr]);');
      return;
    }

    // Default: treat as literal text
    buffer.writeln('${indent}printf("$content\\n");');
  }

  /// Generate scanf statement for input
  void _generateInputCode(
    DiagramNode node,
    String text,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
  ) {
    // Extract variable name
    String content = text;
    for (final keyword in ['leer', 'entrada', 'input', 'read', 'scanf']) {
      if (content.toLowerCase().startsWith(keyword)) {
        content = content.substring(keyword.length).trim();
        break;
      }
    }

    // Handle multiple variables
    if (content.contains(',')) {
      final parts = content.split(',');
      for (final rawPart in parts) {
        final varExpr = rawPart.trim();
        _emitScanfForExpression(varExpr, symbolTable, buffer, indent);
      }
      return;
    }

    // Single variable or array element access
    _emitScanfForExpression(content.trim(), symbolTable, buffer, indent);
  }

  /// Emit a single scanf call for a variable expression (plain var or arr[i])
  void _emitScanfForExpression(
    String expr,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
  ) {
    // Detect array element access: name[index_expr]
    final arrayAccessMatch =
        RegExp(r'^([a-zA-Z_][a-zA-Z0-9_]*)\s*\[(.+)\]$').firstMatch(expr);
    if (arrayAccessMatch != null) {
      final arrName = arrayAccessMatch.group(1)!;
      final indexExpr = arrayAccessMatch.group(2)!.trim();
      // Determine format specifier from the array's element type
      final formatSpec = _getFormatSpecifierForVariable(arrName, symbolTable);
      buffer.writeln('${indent}scanf("$formatSpec", &$arrName[$indexExpr]);');
      return;
    }

    // Plain identifier
    if (_isValidIdentifier(expr)) {
      final formatSpec = _getFormatSpecifierForVariable(expr, symbolTable);
      final needsAmpersand = formatSpec != '%s';
      final ampersand = needsAmpersand ? '&' : '';
      buffer.writeln('${indent}scanf("$formatSpec", $ampersand$expr);');
    }
  }

  /// Get the format specifier for a variable using the symbol table
  String _getFormatSpecifierForVariable(
      String varName, SymbolTable symbolTable) {
    // First, try to look up in symbol table
    final symbol = symbolTable.lookup(varName);
    if (symbol != null) {
      return symbol.dataType.formatSpecifier;
    }

    // Fallback: infer from variable name conventions
    final lowerName = varName.toLowerCase();

    // Char detection
    if (lowerName == 'c' ||
        lowerName == 'z' ||
        lowerName.startsWith('ch') ||
        lowerName.contains('char') ||
        lowerName == 'letra' ||
        lowerName == 'caracter') {
      return '%c';
    }

    // Float detection
    if (lowerName == 'y' ||
        lowerName == 'f' ||
        lowerName.contains('float') ||
        lowerName.contains('decimal') ||
        lowerName.contains('real') ||
        lowerName == 'pi' ||
        lowerName.contains('promedio') ||
        lowerName.contains('average') ||
        lowerName.contains('celsius') ||
        lowerName.contains('fahrenheit') ||
        lowerName.contains('temp')) {
      return '%f';
    }

    // Double detection
    if (lowerName == 'd' || lowerName.contains('double')) {
      return '%lf';
    }

    // String detection
    if (lowerName.contains('str') ||
        lowerName.contains('nombre') ||
        lowerName.contains('texto') ||
        lowerName.contains('cadena') ||
        lowerName.contains('name')) {
      return '%s';
    }

    // Default: int
    return '%d';
  }

  /// Extract variable names from text
  List<String> _extractVariables(String text) {
    return text
        .split(RegExp(r'[,\s]+'))
        .map((v) => v.trim())
        .where((v) => v.isNotEmpty && _isValidIdentifier(v))
        .toList();
  }

  /// Check if text is a valid C identifier
  bool _isValidIdentifier(String text) {
    return RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$').hasMatch(text.trim());
  }
}
