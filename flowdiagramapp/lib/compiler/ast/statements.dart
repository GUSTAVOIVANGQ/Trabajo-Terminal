part of '../ast_nodes.dart';

// Nodos de sentencia del AST: declaraciones, entrada/salida y control de flujo.

// ============================================
// STATEMENT NODES
// ============================================

/// Base class for statements
abstract class StatementNode extends ASTNode {
  const StatementNode({
    required super.position,
    super.nodeId,
  });
}

/// Expression statement: x = 5;
class ExpressionStatementNode extends StatementNode {
  final ASTNode expression;

  const ExpressionStatementNode({
    required this.expression,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitExpressionStatement(this);

  @override
  List<ASTNode> get children => [expression];

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}ExpressionStmt');
    buffer.write(expression.toTreeString(indent + 1));
    return buffer.toString();
  }
}

/// Declaration statement: int x = 5; or int *ptr = arr;
class DeclarationStatementNode extends StatementNode {
  final DataType dataType;
  final String variableName;
  final ASTNode? initializer;
  final bool isArray;
  final int? arraySize;

  /// Tamaños que siguen al primero: [3] en "int m[2][3]".
  final List<int> innerDimensions;

  /// Tamaños que no son un número: n en "int m[n][3]".
  final List<ASTNode> sizeExpressions;
  final bool isPointer;

  const DeclarationStatementNode({
    required this.dataType,
    required this.variableName,
    this.initializer,
    this.isArray = false,
    this.arraySize,
    this.innerDimensions = const [],
    this.sizeExpressions = const [],
    this.isPointer = false,
    required super.position,
    super.nodeId,
  });

  /// Todos los tamaños; 0 si alguno no es un número ("int v[]", "int v[n]").
  List<int> get arrayDimensions =>
      isArray ? [arraySize ?? 0, ...innerDimensions] : const [];

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitDeclarationStatement(this);

  @override
  List<ASTNode> get children =>
      [...sizeExpressions, if (initializer != null) initializer!];

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    final pointerStr = isPointer ? '*' : '';
    buffer.writeln(
        '${_indent(indent)}Declaration(${dataType.cRepresentation} $pointerStr$variableName)');
    for (final size in sizeExpressions) {
      buffer.write(size.toTreeString(indent + 1));
    }
    if (initializer != null) {
      buffer.write(initializer!.toTreeString(indent + 1));
    }
    return buffer.toString();
  }
}

/// Input statement: Leer(x), scanf("%d", &x)
class InputStatementNode extends StatementNode {
  final List<IdentifierNode> variables;
  final String? formatString;

  const InputStatementNode({
    required this.variables,
    this.formatString,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitInputStatement(this);

  @override
  List<ASTNode> get children => variables;

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln(
        '${_indent(indent)}InputStmt(${variables.map((v) => v.name).join(", ")})');
    return buffer.toString();
  }
}

/// Output statement: Mostrar(x), printf("%d", x)
class OutputStatementNode extends StatementNode {
  final List<ASTNode> expressions;
  final String? formatString;

  const OutputStatementNode({
    required this.expressions,
    this.formatString,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitOutputStatement(this);

  @override
  List<ASTNode> get children => expressions;

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}OutputStmt');
    for (var expr in expressions) {
      buffer.writeln(expr.toTreeString(indent + 1));
    }
    return buffer.toString().trimRight();
  }
}

/// If statement: if (condition) { ... } else { ... }
class IfStatementNode extends StatementNode {
  final ASTNode condition;
  final StatementNode thenBranch;
  final StatementNode? elseBranch;

  const IfStatementNode({
    required this.condition,
    required this.thenBranch,
    this.elseBranch,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitIfStatement(this);

  @override
  List<ASTNode> get children => elseBranch != null
      ? [condition, thenBranch, elseBranch!]
      : [condition, thenBranch];

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}IfStmt');
    buffer.writeln('${_indent(indent + 1)}Condition:');
    buffer.writeln(condition.toTreeString(indent + 2));
    buffer.writeln('${_indent(indent + 1)}Then:');
    buffer.writeln(thenBranch.toTreeString(indent + 2));
    if (elseBranch != null) {
      buffer.writeln('${_indent(indent + 1)}Else:');
      buffer.write(elseBranch!.toTreeString(indent + 2));
    }
    return buffer.toString().trimRight();
  }
}

/// While statement: while (condition) { ... }
class WhileStatementNode extends StatementNode {
  final ASTNode condition;
  final StatementNode body;

  const WhileStatementNode({
    required this.condition,
    required this.body,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitWhileStatement(this);

  @override
  List<ASTNode> get children => [condition, body];

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}WhileStmt');
    buffer.writeln('${_indent(indent + 1)}Condition:');
    buffer.writeln(condition.toTreeString(indent + 2));
    buffer.writeln('${_indent(indent + 1)}Body:');
    buffer.write(body.toTreeString(indent + 2));
    return buffer.toString();
  }
}

/// For statement: for (init; condition; update) { ... }
class ForStatementNode extends StatementNode {
  final ASTNode? initializer;
  final ASTNode? condition;
  final ASTNode? update;
  final StatementNode body;

  const ForStatementNode({
    this.initializer,
    this.condition,
    this.update,
    required this.body,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitForStatement(this);

  @override
  List<ASTNode> get children {
    final result = <ASTNode>[];
    if (initializer != null) result.add(initializer!);
    if (condition != null) result.add(condition!);
    if (update != null) result.add(update!);
    result.add(body);
    return result;
  }

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}ForStmt');
    if (initializer != null) {
      buffer.writeln('${_indent(indent + 1)}Init:');
      buffer.writeln(initializer!.toTreeString(indent + 2));
    }
    if (condition != null) {
      buffer.writeln('${_indent(indent + 1)}Condition:');
      buffer.writeln(condition!.toTreeString(indent + 2));
    }
    if (update != null) {
      buffer.writeln('${_indent(indent + 1)}Update:');
      buffer.writeln(update!.toTreeString(indent + 2));
    }
    buffer.writeln('${_indent(indent + 1)}Body:');
    buffer.write(body.toTreeString(indent + 2));
    return buffer.toString();
  }
}

/// Do-while statement: do { ... } while (condition);
class DoWhileStatementNode extends StatementNode {
  final StatementNode body;
  final ASTNode condition;

  const DoWhileStatementNode({
    required this.body,
    required this.condition,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitDoWhileStatement(this);

  @override
  List<ASTNode> get children => [body, condition];

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}DoWhileStmt');
    buffer.writeln('${_indent(indent + 1)}Body:');
    buffer.writeln(body.toTreeString(indent + 2));
    buffer.writeln('${_indent(indent + 1)}Condition:');
    buffer.write(condition.toTreeString(indent + 2));
    return buffer.toString();
  }
}

/// Block statement: { stmt1; stmt2; ... }
class BlockStatementNode extends StatementNode {
  final List<StatementNode> statements;

  const BlockStatementNode({
    required this.statements,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitBlockStatement(this);

  @override
  List<ASTNode> get children => statements;

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}Block');
    for (var stmt in statements) {
      buffer.writeln(stmt.toTreeString(indent + 1));
    }
    return buffer.toString().trimRight();
  }
}

/// Return statement: return value;
class ReturnStatementNode extends StatementNode {
  final ASTNode? value;

  const ReturnStatementNode({
    this.value,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitReturnStatement(this);

  @override
  List<ASTNode> get children => value != null ? [value!] : [];

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}ReturnStmt');
    if (value != null) {
      buffer.write(value!.toTreeString(indent + 1));
    }
    return buffer.toString();
  }
}

/// Break statement: break;
class BreakStatementNode extends StatementNode {
  const BreakStatementNode({
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitBreakStatement(this);

  @override
  List<ASTNode> get children => [];

  @override
  String toTreeString([int indent = 0]) => '${_indent(indent)}BreakStmt';
}

/// Continue statement: continue;
class ContinueStatementNode extends StatementNode {
  const ContinueStatementNode({
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitContinueStatement(this);

  @override
  List<ASTNode> get children => [];

  @override
  String toTreeString([int indent = 0]) => '${_indent(indent)}ContinueStmt';
}
