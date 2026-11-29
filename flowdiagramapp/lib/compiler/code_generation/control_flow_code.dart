part of '../code_generator_advanced.dart';

/// Generación de código C para decisiones, switch, ciclos, subprocesos y comentarios.
extension _CodeGenControlFlow on AdvancedCodeGenerator {
  /// Generate code for decision nodes
  void _generateDecisionCode(
    DiagramNode node,
    List<DiagramNode> allNodes,
    List<Connection> connections,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
  ) {
    // Normalizar la condición (quitar signos de interrogación y formatear)
    final condition = _formatCondition(_normalizeNodeText(node.text));

    if (options.includeComments) {
      buffer.writeln('$indent// Decisión: $condition');
    }

    // Check for switch statement
    if (node.metadata['structureType'] == 'switch' ||
        condition.toLowerCase().startsWith('switch')) {
      _generateSwitchCode(
          node, allNodes, connections, symbolTable, buffer, indent);
      return;
    }

    // Generate if statement
    buffer.writeln('${indent}if ($condition) {');

    // Find and generate 'yes' branch
    final yesBranch = connections.where((c) =>
        c.source.id == node.id &&
        (c.label.toLowerCase() == 'sí' ||
            c.label.toLowerCase() == 'si' ||
            c.label.toLowerCase() == 'yes' ||
            c.label.toLowerCase() == 'true' ||
            c.label.toLowerCase() == 'verdadero'));

    for (final conn in yesBranch) {
      _generateBranchCode(conn.target, allNodes, connections, symbolTable,
          buffer, indent + options.indentation);
    }

    buffer.writeln('$indent}');

    // Find and generate 'no' branch
    final noBranch = connections.where((c) =>
        c.source.id == node.id &&
        (c.label.toLowerCase() == 'no' ||
            c.label.toLowerCase() == 'false' ||
            c.label.toLowerCase() == 'falso'));

    if (noBranch.isNotEmpty) {
      // Use a temporary buffer to avoid emitting empty else blocks
      final elseBuffer = StringBuffer();
      for (final conn in noBranch) {
        _generateBranchCode(conn.target, allNodes, connections, symbolTable,
            elseBuffer, indent + options.indentation);
      }
      if (elseBuffer.isNotEmpty) {
        buffer.writeln('${indent}else {');
        buffer.write(elseBuffer);
        buffer.writeln('$indent}');
      }
    }
  }

  /// Generate code for a branch (helper for decision nodes)
  void _generateBranchCode(
    DiagramNode node,
    List<DiagramNode> allNodes,
    List<Connection> connections,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
  ) {
    // Skip if it's a terminal end node
    if (node.type == NodeType.terminal &&
        (node.text.toLowerCase().contains('fin') ||
            node.text.toLowerCase().contains('end'))) {
      return;
    }

    // Generate code for this node, passing the branch indent so nested
    // nodes are indented correctly inside if/else blocks.
    _generateNodeCode(node, allNodes, connections, symbolTable, buffer,
        overrideIndent: indent);
  }

  /// Generate code for switch statements
  void _generateSwitchCode(
    DiagramNode node,
    List<DiagramNode> allNodes,
    List<Connection> connections,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
  ) {
    // Extract switch variable
    final switchMatch =
        RegExp(r'switch\s*\(\s*(\w+)\s*\)').firstMatch(node.text);
    final switchVar = switchMatch?.group(1) ?? node.text;

    buffer.writeln('${indent}switch ($switchVar) {');

    // Find case nodes
    final caseConnections = connections.where((c) => c.source.id == node.id);

    for (final conn in caseConnections) {
      final caseNode = conn.target;
      final caseValue = conn.label.isNotEmpty
          ? conn.label
          : (caseNode.metadata['caseValue']?.toString() ?? 'default');

      if (caseValue.toLowerCase() == 'default') {
        buffer.writeln('$indent${options.indentation}default:');
      } else {
        buffer.writeln('$indent${options.indentation}case $caseValue:');
      }

      // Generate case body
      _generateBranchCode(caseNode, allNodes, connections, symbolTable, buffer,
          indent + options.indentation + options.indentation);

      buffer
          .writeln('$indent${options.indentation}${options.indentation}break;');
    }

    buffer.writeln('$indent}');
  }

  /// Generate code for loop nodes - HANDLES isLoopBack to prevent infinite recursion
  void _generateLoopCode(
    DiagramNode node,
    List<DiagramNode> allNodes,
    List<Connection> connections,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
  ) {
    final loopText = _normalizeNodeText(node.text);

    if (options.includeComments) {
      buffer.writeln('$indent// Bucle: $loopText');
    }

    // Detect loop type from metadata or text
    final loopType = node.metadata['loopType']?.toString() ?? 'while';

    if (loopType == 'for' || loopText.toLowerCase().startsWith('for')) {
      // For loop
      if (loopText.toLowerCase().startsWith('for')) {
        buffer.writeln('$indent$loopText {');
      } else {
        buffer.writeln('${indent}for ($loopText) {');
      }
    } else if (loopType == 'do-while') {
      buffer.writeln('${indent}do {');
    } else {
      // While loop (default)
      if (loopText.toLowerCase().startsWith('while')) {
        buffer.writeln('$indent$loopText {');
      } else {
        buffer.writeln('${indent}while ($loopText) {');
      }
    }

    final outgoing =
        connections.where((c) => c.source.id == node.id && !c.isLoopBack);

    final hasExplicitLoopLabels = outgoing.any((c) {
      final label = c.label.toLowerCase();
      return label == 'verdadero' ||
          label == 'true' ||
          label == 'sí' ||
          label == 'si' ||
          label == 'falso' ||
          label == 'false' ||
          label == 'no';
    });

    final bodyConnections = hasExplicitLoopLabels
        ? outgoing.where((c) {
            final label = c.label.toLowerCase();
            return label == 'verdadero' ||
                label == 'true' ||
                label == 'sí' ||
                label == 'si';
          })
        : outgoing.take(1);

    final followNextConnectionsInBody = hasExplicitLoopLabels;

    // Track visited nodes within the loop body to prevent cycles
    final visitedInBody = <String>{};

    for (final conn in bodyConnections) {
      _generateLoopBodyCode(conn.target, allNodes, connections, symbolTable,
          buffer, indent + options.indentation, visitedInBody, node.id,
          followNextConnections: followNextConnectionsInBody);
    }

    if (loopType == 'do-while') {
      buffer.writeln('$indent} while ($loopText);');
    } else {
      buffer.writeln('$indent}');
    }
  }

  /// Generate code for loop body - tracks visited nodes to prevent infinite recursion
  void _generateLoopBodyCode(
    DiagramNode node,
    List<DiagramNode> allNodes,
    List<Connection> connections,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
    Set<String> visitedInBody,
    String loopNodeId, {
    bool followNextConnections = true,
  }) {
    // Skip if already visited in this loop body
    if (visitedInBody.contains(node.id)) return;
    visitedInBody.add(node.id);

    // Avoid emitting the same node many times across nested traversals.
    if (_emittedNodeIds.contains(node.id)) return;
    _emittedNodeIds.add(node.id);

    // Skip terminal end nodes
    if (node.type == NodeType.terminal &&
        (node.text.toLowerCase().contains('fin') ||
            node.text.toLowerCase().contains('end'))) {
      return;
    }

    // Skip if this is the loop node itself (loopback)
    if (node.id == loopNodeId) return;

    var handledBranchTraversal = false;

    // Generate code for this node based on its type
    switch (node.type) {
      case NodeType.process:
        _generateProcessCode(node, symbolTable, buffer, indent);
        break;
      case NodeType.data:
        _generateDataCode(node, symbolTable, buffer, indent);
        break;
      case NodeType.decision:
        handledBranchTraversal = true;
        _generateDecisionCodeInLoop(node, allNodes, connections, symbolTable,
            buffer, indent, visitedInBody, loopNodeId,
            followNextConnections: followNextConnections);
        break;
      case NodeType.preparation:
        // Nested loop
        _generateLoopCode(
            node, allNodes, connections, symbolTable, buffer, indent);
        break;
      case NodeType.comment:
        _generateCommentCode(node, buffer, indent);
        break;
      default:
        break;
    }

    if (followNextConnections && !handledBranchTraversal) {
      // Follow non-loopback connections within the body
      final nextConnections =
          connections.where((c) => c.source.id == node.id && !c.isLoopBack);

      for (final conn in nextConnections) {
        // Don't follow back to the original loop node
        if (conn.target.id != loopNodeId) {
          _generateLoopBodyCode(conn.target, allNodes, connections, symbolTable,
              buffer, indent, visitedInBody, loopNodeId,
              followNextConnections: followNextConnections);
        }
      }
    }
  }

  /// Generate decision code within a loop body context
  void _generateDecisionCodeInLoop(
    DiagramNode node,
    List<DiagramNode> allNodes,
    List<Connection> connections,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
    Set<String> visitedInBody,
    String loopNodeId, {
    bool followNextConnections = true,
  }) {
    // Normalizar la condición (quitar signos de interrogación y formatear)
    final condition = _formatCondition(_normalizeNodeText(node.text));

    if (options.includeComments) {
      buffer.writeln('$indent// Decisión: $condition');
    }

    buffer.writeln('${indent}if ($condition) {');

    // Find and generate 'yes' branch
    final yesBranch = connections.where((c) =>
        c.source.id == node.id &&
        !c.isLoopBack &&
        (c.label.toLowerCase() == 'sí' ||
            c.label.toLowerCase() == 'si' ||
            c.label.toLowerCase() == 'yes' ||
            c.label.toLowerCase() == 'true' ||
            c.label.toLowerCase() == 'verdadero'));

    for (final conn in yesBranch) {
      if (conn.target.id != loopNodeId) {
        _generateLoopBodyCode(conn.target, allNodes, connections, symbolTable,
            buffer, indent + options.indentation, visitedInBody, loopNodeId,
            followNextConnections: followNextConnections);
      }
    }

    buffer.writeln('$indent}');

    // Find and generate 'no' branch (if not a loopback)
    final noBranch = connections.where((c) =>
        c.source.id == node.id &&
        !c.isLoopBack &&
        (c.label.toLowerCase() == 'no' ||
            c.label.toLowerCase() == 'false' ||
            c.label.toLowerCase() == 'falso'));

    if (noBranch.isNotEmpty) {
      // Use a temporary buffer to avoid emitting empty else blocks
      final elseBuffer = StringBuffer();
      for (final conn in noBranch) {
        if (conn.target.id != loopNodeId) {
          _generateLoopBodyCode(
              conn.target,
              allNodes,
              connections,
              symbolTable,
              elseBuffer,
              indent + options.indentation,
              visitedInBody,
              loopNodeId,
              followNextConnections: followNextConnections);
        }
      }
      if (elseBuffer.isNotEmpty) {
        buffer.writeln('${indent}else {');
        buffer.write(elseBuffer);
        buffer.writeln('$indent}');
      }
    }
  }

  /// Generate code for subprocess nodes
  void _generateSubprocessCode(
      DiagramNode node, StringBuffer buffer, String indent) {
    final funcName = _normalizeNodeText(node.text);

    if (options.includeComments) {
      buffer.writeln('$indent// Subproceso: $funcName');
    }

    if (funcName.contains('(')) {
      buffer.writeln('$indent$funcName;');
    } else {
      buffer.writeln('$indent$funcName();');
    }
  }

  /// Generate code for comment nodes
  void _generateCommentCode(
      DiagramNode node, StringBuffer buffer, String indent) {
    if (options.includeComments) {
      final comment = node.text.trim();
      if (comment.startsWith('/*') && comment.endsWith('*/')) {
        buffer.writeln('$indent$comment');
      } else if (comment.startsWith('//')) {
        buffer.writeln('$indent$comment');
      } else {
        // Multi-line comment
        final lines = comment.split('\n');
        if (lines.length > 1) {
          buffer.writeln('$indent/*');
          for (final line in lines) {
            buffer.writeln('$indent * ${line.trim()}');
          }
          buffer.writeln('$indent */');
        } else {
          buffer.writeln('$indent// $comment');
        }
      }
    }
  }
}
