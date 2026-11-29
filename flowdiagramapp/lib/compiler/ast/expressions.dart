part of '../ast_nodes.dart';

// Nodos de expresión del AST: literales, identificadores, operadores,
// asignaciones, llamadas a función y arreglos.

// ============================================
// LITERAL NODES
// ============================================

/// Integer literal: 42, -17, 0
class IntegerLiteralNode extends ASTNode {
  final int value;

  const IntegerLiteralNode({
    required this.value,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitIntegerLiteral(this);

  @override
  List<ASTNode> get children => [];

  @override
  String toTreeString([int indent = 0]) =>
      '${_indent(indent)}IntegerLiteral($value)';
}

/// Float literal: 3.14, -0.5, 1.0
class FloatLiteralNode extends ASTNode {
  final double value;

  const FloatLiteralNode({
    required this.value,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitFloatLiteral(this);

  @override
  List<ASTNode> get children => [];

  @override
  String toTreeString([int indent = 0]) =>
      '${_indent(indent)}FloatLiteral($value)';
}

/// String literal: "hello", "world"
class StringLiteralNode extends ASTNode {
  final String value;

  const StringLiteralNode({
    required this.value,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitStringLiteral(this);

  @override
  List<ASTNode> get children => [];

  @override
  String toTreeString([int indent = 0]) =>
      '${_indent(indent)}StringLiteral("$value")';
}

/// Character literal: 'a', 'X'
class CharLiteralNode extends ASTNode {
  final String value;

  const CharLiteralNode({
    required this.value,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitCharLiteral(this);

  @override
  List<ASTNode> get children => [];

  @override
  String toTreeString([int indent = 0]) =>
      '${_indent(indent)}CharLiteral(\'$value\')';
}

/// Boolean literal: true, false
class BooleanLiteralNode extends ASTNode {
  final bool value;

  const BooleanLiteralNode({
    required this.value,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitBooleanLiteral(this);

  @override
  List<ASTNode> get children => [];

  @override
  String toTreeString([int indent = 0]) =>
      '${_indent(indent)}BooleanLiteral($value)';
}

// ============================================
// IDENTIFIER NODE
// ============================================

/// Identifier: x, contador, suma
class IdentifierNode extends ASTNode {
  final String name;

  const IdentifierNode({
    required this.name,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitIdentifier(this);

  @override
  List<ASTNode> get children => [];

  @override
  String toTreeString([int indent = 0]) =>
      '${_indent(indent)}Identifier($name)';
}

// ============================================
// EXPRESSION NODES
// ============================================

/// Binary operators
enum BinaryOperator {
  // Arithmetic
  add, // +
  subtract, // -
  multiply, // *
  divide, // /
  modulo, // %

  // Comparison
  equal, // ==
  notEqual, // !=
  less, // <
  lessEqual, // <=
  greater, // >
  greaterEqual, // >=

  // Logical
  and, // &&
  or, // ||

  // Bitwise
  bitAnd, // &
  bitOr, // |
  bitXor, // ^
  shiftLeft, // <<
  shiftRight, // >>
}

/// Extension for BinaryOperator
extension BinaryOperatorExtension on BinaryOperator {
  String get symbol {
    switch (this) {
      case BinaryOperator.add:
        return '+';
      case BinaryOperator.subtract:
        return '-';
      case BinaryOperator.multiply:
        return '*';
      case BinaryOperator.divide:
        return '/';
      case BinaryOperator.modulo:
        return '%';
      case BinaryOperator.equal:
        return '==';
      case BinaryOperator.notEqual:
        return '!=';
      case BinaryOperator.less:
        return '<';
      case BinaryOperator.lessEqual:
        return '<=';
      case BinaryOperator.greater:
        return '>';
      case BinaryOperator.greaterEqual:
        return '>=';
      case BinaryOperator.and:
        return '&&';
      case BinaryOperator.or:
        return '||';
      case BinaryOperator.bitAnd:
        return '&';
      case BinaryOperator.bitOr:
        return '|';
      case BinaryOperator.bitXor:
        return '^';
      case BinaryOperator.shiftLeft:
        return '<<';
      case BinaryOperator.shiftRight:
        return '>>';
    }
  }

  /// Convert from TokenType
  static BinaryOperator? fromTokenType(TokenType type) {
    switch (type) {
      case TokenType.opPlus:
        return BinaryOperator.add;
      case TokenType.opMinus:
        return BinaryOperator.subtract;
      case TokenType.opMultiply:
        return BinaryOperator.multiply;
      case TokenType.opDivide:
        return BinaryOperator.divide;
      case TokenType.opModulo:
        return BinaryOperator.modulo;
      case TokenType.opEqual:
        return BinaryOperator.equal;
      case TokenType.opNotEqual:
        return BinaryOperator.notEqual;
      case TokenType.opLess:
        return BinaryOperator.less;
      case TokenType.opLessEqual:
        return BinaryOperator.lessEqual;
      case TokenType.opGreater:
        return BinaryOperator.greater;
      case TokenType.opGreaterEqual:
        return BinaryOperator.greaterEqual;
      case TokenType.opAnd:
        return BinaryOperator.and;
      case TokenType.opOr:
        return BinaryOperator.or;
      case TokenType.opBitAnd:
        return BinaryOperator.bitAnd;
      case TokenType.opBitOr:
        return BinaryOperator.bitOr;
      case TokenType.opBitXor:
        return BinaryOperator.bitXor;
      case TokenType.opShiftLeft:
        return BinaryOperator.shiftLeft;
      case TokenType.opShiftRight:
        return BinaryOperator.shiftRight;
      default:
        return null;
    }
  }
}

/// Binary expression: a + b, x > 5, etc.
class BinaryExpressionNode extends ASTNode {
  final ASTNode left;
  final BinaryOperator operator;
  final ASTNode right;

  const BinaryExpressionNode({
    required this.left,
    required this.operator,
    required this.right,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitBinaryExpression(this);

  @override
  List<ASTNode> get children => [left, right];

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}BinaryExpr(${operator.symbol})');
    buffer.writeln(left.toTreeString(indent + 1));
    buffer.write(right.toTreeString(indent + 1));
    return buffer.toString();
  }
}

/// Unary operators
enum UnaryOperator {
  negate, // -
  not, // !
  bitNot, // ~
  preIncrement, // ++x
  preDecrement, // --x
  postIncrement, // x++
  postDecrement, // x--
  addressOf, // &x (address-of operator)
  dereference, // *x (pointer dereference)
}

/// Extension for UnaryOperator
extension UnaryOperatorExtension on UnaryOperator {
  String get symbol {
    switch (this) {
      case UnaryOperator.negate:
        return '-';
      case UnaryOperator.not:
        return '!';
      case UnaryOperator.bitNot:
        return '~';
      case UnaryOperator.preIncrement:
      case UnaryOperator.postIncrement:
        return '++';
      case UnaryOperator.preDecrement:
      case UnaryOperator.postDecrement:
        return '--';
      case UnaryOperator.addressOf:
        return '&';
      case UnaryOperator.dereference:
        return '*';
    }
  }

  bool get isPrefix {
    switch (this) {
      case UnaryOperator.negate:
      case UnaryOperator.not:
      case UnaryOperator.bitNot:
      case UnaryOperator.preIncrement:
      case UnaryOperator.preDecrement:
      case UnaryOperator.addressOf:
      case UnaryOperator.dereference:
        return true;
      case UnaryOperator.postIncrement:
      case UnaryOperator.postDecrement:
        return false;
    }
  }

  /// Convert from TokenType for prefix operators
  static UnaryOperator? fromTokenType(TokenType type, {bool isPrefix = true}) {
    switch (type) {
      case TokenType.opMinus:
        return UnaryOperator.negate;
      case TokenType.opNot:
        return UnaryOperator.not;
      case TokenType.opBitNot:
        return UnaryOperator.bitNot;
      case TokenType.opIncrement:
        return isPrefix
            ? UnaryOperator.preIncrement
            : UnaryOperator.postIncrement;
      case TokenType.opDecrement:
        return isPrefix
            ? UnaryOperator.preDecrement
            : UnaryOperator.postDecrement;
      case TokenType.opBitAnd:
        return UnaryOperator.addressOf;
      case TokenType.opMultiply:
        return UnaryOperator.dereference;
      default:
        return null;
    }
  }
}

/// Unary expression: -x, !condition, ++i
class UnaryExpressionNode extends ASTNode {
  final UnaryOperator operator;
  final ASTNode operand;

  const UnaryExpressionNode({
    required this.operator,
    required this.operand,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitUnaryExpression(this);

  @override
  List<ASTNode> get children => [operand];

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}UnaryExpr(${operator.symbol})');
    buffer.write(operand.toTreeString(indent + 1));
    return buffer.toString();
  }
}

/// Assignment operators
enum AssignmentOperator {
  assign, // =
  addAssign, // +=
  subtractAssign, // -=
  multiplyAssign, // *=
  divideAssign, // /=
  moduloAssign, // %=
}

/// Extension for AssignmentOperator
extension AssignmentOperatorExtension on AssignmentOperator {
  String get symbol {
    switch (this) {
      case AssignmentOperator.assign:
        return '=';
      case AssignmentOperator.addAssign:
        return '+=';
      case AssignmentOperator.subtractAssign:
        return '-=';
      case AssignmentOperator.multiplyAssign:
        return '*=';
      case AssignmentOperator.divideAssign:
        return '/=';
      case AssignmentOperator.moduloAssign:
        return '%=';
    }
  }

  /// Convert from TokenType
  static AssignmentOperator? fromTokenType(TokenType type) {
    switch (type) {
      case TokenType.opAssign:
        return AssignmentOperator.assign;
      case TokenType.opPlusAssign:
        return AssignmentOperator.addAssign;
      case TokenType.opMinusAssign:
        return AssignmentOperator.subtractAssign;
      case TokenType.opMultiplyAssign:
        return AssignmentOperator.multiplyAssign;
      case TokenType.opDivideAssign:
        return AssignmentOperator.divideAssign;
      case TokenType.opModuloAssign:
        return AssignmentOperator.moduloAssign;
      default:
        return null;
    }
  }
}

/// Assignment expression: x = 5, y += 2
class AssignmentExpressionNode extends ASTNode {
  final ASTNode target;
  final AssignmentOperator operator;
  final ASTNode value;

  const AssignmentExpressionNode({
    required this.target,
    required this.operator,
    required this.value,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitAssignmentExpression(this);

  @override
  List<ASTNode> get children => [target, value];

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}Assignment(${operator.symbol})');
    buffer.writeln(target.toTreeString(indent + 1));
    buffer.write(value.toTreeString(indent + 1));
    return buffer.toString();
  }
}

/// Conditional expression: condition ? trueExpr : falseExpr
class ConditionalExpressionNode extends ASTNode {
  final ASTNode condition;
  final ASTNode trueExpression;
  final ASTNode falseExpression;

  const ConditionalExpressionNode({
    required this.condition,
    required this.trueExpression,
    required this.falseExpression,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) =>
      visitor.visitConditionalExpression(this);

  @override
  List<ASTNode> get children => [condition, trueExpression, falseExpression];

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}ConditionalExpr');
    buffer.writeln('${_indent(indent + 1)}Condition:');
    buffer.writeln(condition.toTreeString(indent + 2));
    buffer.writeln('${_indent(indent + 1)}True:');
    buffer.writeln(trueExpression.toTreeString(indent + 2));
    buffer.writeln('${_indent(indent + 1)}False:');
    buffer.write(falseExpression.toTreeString(indent + 2));
    return buffer.toString();
  }
}

/// Function call: printf("hello"), scanf("%d", &x)
class FunctionCallNode extends ASTNode {
  final String functionName;
  final List<ASTNode> arguments;

  const FunctionCallNode({
    required this.functionName,
    required this.arguments,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitFunctionCall(this);

  @override
  List<ASTNode> get children => arguments;

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}FunctionCall($functionName)');
    for (var arg in arguments) {
      buffer.writeln(arg.toTreeString(indent + 1));
    }
    return buffer.toString().trimRight();
  }
}

/// Array access: arr[i], matrix[row][col]
class ArrayAccessNode extends ASTNode {
  final ASTNode array;
  final ASTNode index;

  const ArrayAccessNode({
    required this.array,
    required this.index,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitArrayAccess(this);

  @override
  List<ASTNode> get children => [array, index];

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}ArrayAccess');
    buffer.writeln(array.toTreeString(indent + 1));
    buffer.write(index.toTreeString(indent + 1));
    return buffer.toString();
  }
}

/// Array initializer: {1, 2, 3, 4, 5}
class ArrayInitializerNode extends ASTNode {
  final List<ASTNode> elements;

  const ArrayInitializerNode({
    required this.elements,
    required super.position,
    super.nodeId,
  });

  @override
  T accept<T>(ASTVisitor<T> visitor) => visitor.visitArrayInitializer(this);

  @override
  List<ASTNode> get children => elements;

  @override
  String toTreeString([int indent = 0]) {
    final buffer = StringBuffer();
    buffer.writeln('${_indent(indent)}ArrayInitializer');
    for (var element in elements) {
      buffer.writeln(element.toTreeString(indent + 1));
    }
    return buffer.toString().trimRight();
  }

  /// Generate the C representation of this initializer
  String toCString() {
    return '{${elements.map((e) => _elementToCString(e)).join(', ')}}';
  }

  String _elementToCString(ASTNode element) {
    if (element is IntegerLiteralNode) {
      return element.value.toString();
    } else if (element is FloatLiteralNode) {
      return element.value.toString();
    } else if (element is StringLiteralNode) {
      return '"${element.value}"';
    } else if (element is CharLiteralNode) {
      return "'${element.value}'";
    } else if (element is BooleanLiteralNode) {
      return element.value ? '1' : '0';
    } else if (element is IdentifierNode) {
      return element.name;
    } else if (element is ArrayInitializerNode) {
      return element.toCString();
    }
    return element.toString();
  }
}
