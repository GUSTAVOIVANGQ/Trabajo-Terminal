/// AST Nodes for FlowCode Diagram Compiler
/// Defines the Abstract Syntax Tree node types for the syntactic analysis phase
///
/// This is part of the source-to-source compiler that transforms
/// flowchart diagrams into C code through proper compilation phases.

import 'token.dart';
import 'symbol_table.dart';

part 'ast/expressions.dart';
part 'ast/statements.dart';
part 'ast/program_and_visitors.dart';

/// Base class for all AST nodes
abstract class ASTNode {
  /// The source location of this node
  final SourcePosition position;

  /// Node ID from the diagram (optional)
  final String? nodeId;

  const ASTNode({
    required this.position,
    this.nodeId,
  });

  /// Accept a visitor
  T accept<T>(ASTVisitor<T> visitor);

  /// Get all child nodes
  List<ASTNode> get children;

  /// Convert to a readable string representation
  String toTreeString([int indent = 0]);

  /// Helper to create indentation
  String _indent(int level) => '  ' * level;
}

/// Source position information
class SourcePosition {
  final int line;
  final int column;
  final int? endLine;
  final int? endColumn;

  const SourcePosition({
    required this.line,
    required this.column,
    this.endLine,
    this.endColumn,
  });

  factory SourcePosition.fromToken(Token token) {
    return SourcePosition(
      line: token.line,
      column: token.column,
    );
  }

  @override
  String toString() => 'line $line, col $column';
}

// ============================================
// VISITOR PATTERN
// ============================================

/// Visitor interface for AST traversal
abstract class ASTVisitor<T> {
  // Literals
  T visitIntegerLiteral(IntegerLiteralNode node);
  T visitFloatLiteral(FloatLiteralNode node);
  T visitStringLiteral(StringLiteralNode node);
  T visitCharLiteral(CharLiteralNode node);
  T visitBooleanLiteral(BooleanLiteralNode node);

  // Identifiers
  T visitIdentifier(IdentifierNode node);

  // Expressions
  T visitBinaryExpression(BinaryExpressionNode node);
  T visitUnaryExpression(UnaryExpressionNode node);
  T visitAssignmentExpression(AssignmentExpressionNode node);
  T visitConditionalExpression(ConditionalExpressionNode node);
  T visitFunctionCall(FunctionCallNode node);
  T visitArrayAccess(ArrayAccessNode node);
  T visitArrayInitializer(ArrayInitializerNode node);

  // Statements
  T visitExpressionStatement(ExpressionStatementNode node);
  T visitDeclarationStatement(DeclarationStatementNode node);
  T visitInputStatement(InputStatementNode node);
  T visitOutputStatement(OutputStatementNode node);
  T visitIfStatement(IfStatementNode node);
  T visitWhileStatement(WhileStatementNode node);
  T visitForStatement(ForStatementNode node);
  T visitDoWhileStatement(DoWhileStatementNode node);
  T visitBlockStatement(BlockStatementNode node);
  T visitReturnStatement(ReturnStatementNode node);
  T visitBreakStatement(BreakStatementNode node);
  T visitContinueStatement(ContinueStatementNode node);

  // Program structure
  T visitProgram(ProgramNode node);
  T visitDiagramNode(DiagramASTNode node);
}
