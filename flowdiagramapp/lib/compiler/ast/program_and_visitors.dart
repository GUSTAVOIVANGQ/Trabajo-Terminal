part of '../ast_nodes.dart';

// Estructura del programa (ProgramNode, DiagramASTNode) y utilidades
// para recorrer el AST (visitantes y recolector de nodos).

// ============================================
// PROGRAM STRUCTURE NODES
// ============================================

/// Represents a single diagram node's AST
class DiagramASTNode extends ASTNode {
  final String diagramNodeId;
  final String nodeType;
  final List<StatementNode> statements;
  final String? label;

  const DiagramASTNode({
    required this.diagramNodeId,
    required this.nodeType,
    required this.statements,
    this.label,
    required super.position,
  }) : super(nodeId: diagramNodeId);

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitDiagramNode(this);

  @override
  List<ASTNode> get children => statements;

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer
        .writeln('${_indent(indent)}DiagramNode($nodeType, id=$diagramNodeId)');
    for (var stmt in statements) {
      buffer.writeln(stmt.toTreeString(indent + 1));
    }
    return buffer.toString().trimRight();
  }
}

/// Root node of the program
class ProgramNode extends ASTNode {
  final List<DiagramASTNode> diagramNodes;
  final List<DeclarationStatementNode> globalDeclarations;

  const ProgramNode({
    required this.diagramNodes,
    required this.globalDeclarations,
    required super.position,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitProgram(this);

  @override
  List<ASTNode> get children => [...globalDeclarations, ...diagramNodes];

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}Program');
    if (globalDeclarations.isNotEmpty) {
      buffer.writeln('${_indent(indent + 1)}GlobalDeclarations:');
      for (var decl in globalDeclarations) {
        buffer.writeln(decl.toTreeString(indent + 2));
      }
    }
    buffer.writeln('${_indent(indent + 1)}Nodes:');
    for (var node in diagramNodes) {
      buffer.writeln(node.toTreeString(indent + 2));
    }
    return buffer.toString().trimRight();
  }
}

// ============================================
// AST UTILITIES
// ============================================

/// Default visitor with no-op implementations
class DefaultASTVisitor<T> implements ASTVisitor<T?> {
  @override
  T? visitIntegerLiteral(IntegerLiteralNode node) => null;
  @override
  T? visitFloatLiteral(FloatLiteralNode node) => null;
  @override
  T? visitStringLiteral(StringLiteralNode node) => null;
  @override
  T? visitCharLiteral(CharLiteralNode node) => null;
  @override
  T? visitBooleanLiteral(BooleanLiteralNode node) => null;
  @override
  T? visitIdentifier(IdentifierNode node) => null;
  @override
  T? visitBinaryExpression(BinaryExpressionNode node) => null;
  @override
  T? visitUnaryExpression(UnaryExpressionNode node) => null;
  @override
  T? visitAssignmentExpression(AssignmentExpressionNode node) => null;
  @override
  T? visitConditionalExpression(ConditionalExpressionNode node) => null;
  @override
  T? visitFunctionCall(FunctionCallNode node) => null;
  @override
  T? visitArrayAccess(ArrayAccessNode node) => null;
  @override
  T? visitArrayInitializer(ArrayInitializerNode node) => null;
  @override
  T? visitExpressionStatement(ExpressionStatementNode node) => null;
  @override
  T? visitDeclarationStatement(DeclarationStatementNode node) => null;
  @override
  T? visitInputStatement(InputStatementNode node) => null;
  @override
  T? visitOutputStatement(OutputStatementNode node) => null;
  @override
  T? visitIfStatement(IfStatementNode node) => null;
  @override
  T? visitWhileStatement(WhileStatementNode node) => null;
  @override
  T? visitForStatement(ForStatementNode node) => null;
  @override
  T? visitDoWhileStatement(DoWhileStatementNode node) => null;
  @override
  T? visitBlockStatement(BlockStatementNode node) => null;
  @override
  T? visitReturnStatement(ReturnStatementNode node) => null;
  @override
  T? visitBreakStatement(BreakStatementNode node) => null;
  @override
  T? visitContinueStatement(ContinueStatementNode node) => null;
  @override
  T? visitProgram(ProgramNode node) => null;
  @override
  T? visitDiagramNode(DiagramASTNode node) => null;
}

/// Visitor that traverses all children
class TraversingASTVisitor extends DefaultASTVisitor<void> {
  void visitNode(ASTNode node) {
    node.accept(this);
    for (var child in node.children) {
      visitNode(child);
    }
  }
}

/// Collects all nodes of a specific type
class NodeCollector<T extends ASTNode> extends TraversingASTVisitor {
  final List<T> nodes = [];

  void collect(ASTNode root) {
    visitNode(root);
  }

  void _checkAndAdd(ASTNode node) {
    if (node is T) {
      nodes.add(node);
    }
  }

  @override
  void visitIntegerLiteral(IntegerLiteralNode node) => _checkAndAdd(node);
  @override
  void visitFloatLiteral(FloatLiteralNode node) => _checkAndAdd(node);
  @override
  void visitStringLiteral(StringLiteralNode node) => _checkAndAdd(node);
  @override
  void visitCharLiteral(CharLiteralNode node) => _checkAndAdd(node);
  @override
  void visitBooleanLiteral(BooleanLiteralNode node) => _checkAndAdd(node);
  @override
  void visitIdentifier(IdentifierNode node) => _checkAndAdd(node);
  @override
  void visitBinaryExpression(BinaryExpressionNode node) => _checkAndAdd(node);
  @override
  void visitUnaryExpression(UnaryExpressionNode node) => _checkAndAdd(node);
  @override
  void visitAssignmentExpression(AssignmentExpressionNode node) =>
      _checkAndAdd(node);
  @override
  void visitConditionalExpression(ConditionalExpressionNode node) =>
      _checkAndAdd(node);
  @override
  void visitFunctionCall(FunctionCallNode node) => _checkAndAdd(node);
  @override
  void visitArrayAccess(ArrayAccessNode node) => _checkAndAdd(node);
  @override
  void visitArrayInitializer(ArrayInitializerNode node) => _checkAndAdd(node);
  @override
  void visitExpressionStatement(ExpressionStatementNode node) =>
      _checkAndAdd(node);
  @override
  void visitDeclarationStatement(DeclarationStatementNode node) =>
      _checkAndAdd(node);
  @override
  void visitInputStatement(InputStatementNode node) => _checkAndAdd(node);
  @override
  void visitOutputStatement(OutputStatementNode node) => _checkAndAdd(node);
  @override
  void visitIfStatement(IfStatementNode node) => _checkAndAdd(node);
  @override
  void visitWhileStatement(WhileStatementNode node) => _checkAndAdd(node);
  @override
  void visitForStatement(ForStatementNode node) => _checkAndAdd(node);
  @override
  void visitDoWhileStatement(DoWhileStatementNode node) => _checkAndAdd(node);
  @override
  void visitBlockStatement(BlockStatementNode node) => _checkAndAdd(node);
  @override
  void visitReturnStatement(ReturnStatementNode node) => _checkAndAdd(node);
  @override
  void visitBreakStatement(BreakStatementNode node) => _checkAndAdd(node);
  @override
  void visitContinueStatement(ContinueStatementNode node) => _checkAndAdd(node);
  @override
  void visitProgram(ProgramNode node) => _checkAndAdd(node);
  @override
  void visitDiagramNode(DiagramASTNode node) => _checkAndAdd(node);
}
