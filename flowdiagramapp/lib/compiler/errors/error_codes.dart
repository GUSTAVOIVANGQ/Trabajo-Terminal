part of '../compiler_errors.dart';

// Severidades, fases y códigos de error del compilador, con sus mensajes.

/// Severity level of a compiler message
enum CompilerSeverity {
  info, // Informational message
  warning, // Warning (compilation continues)
  error, // Error (compilation may fail)
  fatal, // Fatal error (compilation stops)
}

/// Extension for CompilerSeverity
extension CompilerSeverityExtension on CompilerSeverity {
  String get prefix {
    switch (this) {
      case CompilerSeverity.info:
        return 'INFO';
      case CompilerSeverity.warning:
        return 'WARNING';
      case CompilerSeverity.error:
        return 'ERROR';
      case CompilerSeverity.fatal:
        return 'FATAL';
    }
  }

  String get emoji {
    switch (this) {
      case CompilerSeverity.info:
        return 'ℹ️';
      case CompilerSeverity.warning:
        return '⚠️';
      case CompilerSeverity.error:
        return '❌';
      case CompilerSeverity.fatal:
        return '🛑';
    }
  }
}

/// The phase where an error occurred
enum CompilerPhase {
  structural, // Structural validation (graph topology)
  lexical, // Lexical analysis (tokenization)
  syntactic, // Syntactic analysis (parsing)
  semantic, // Semantic analysis (type checking)
  optimization, // Optimization phase
  codeGen, // Code generation
}

/// Extension for CompilerPhase
extension CompilerPhaseExtension on CompilerPhase {
  String get displayName {
    switch (this) {
      case CompilerPhase.structural:
        return tr('Validación Estructural');
      case CompilerPhase.lexical:
        return tr('Análisis Léxico');
      case CompilerPhase.syntactic:
        return tr('Análisis Sintáctico');
      case CompilerPhase.semantic:
        return tr('Análisis Semántico');
      case CompilerPhase.optimization:
        return tr('Optimización');
      case CompilerPhase.codeGen:
        return tr('Generación de Código');
    }
  }

  String get englishName {
    switch (this) {
      case CompilerPhase.structural:
        return 'Structural Validation';
      case CompilerPhase.lexical:
        return 'Lexical Analysis';
      case CompilerPhase.syntactic:
        return 'Syntactic Analysis';
      case CompilerPhase.semantic:
        return 'Semantic Analysis';
      case CompilerPhase.optimization:
        return 'Optimization';
      case CompilerPhase.codeGen:
        return 'Code Generation';
    }
  }
}

/// Error codes for specific error types
enum CompilerErrorCode {
  // Lexical errors (1xxx)
  unexpectedCharacter, // 1001
  unterminatedString, // 1002
  unterminatedComment, // 1003
  invalidNumber, // 1004
  invalidIdentifier, // 1005
  invalidEscapeSequence, // 1006
  numberOverflow, // 1007
  emptyCharLiteral, // 1008
  multiCharacterLiteral, // 1009
  invalidFormatSpecifier, // 1010

  // Syntactic errors (2xxx)
  unexpectedToken, // 2001
  missingToken, // 2002
  unbalancedParentheses, // 2003
  unbalancedBraces, // 2004
  unbalancedBrackets, // 2005
  invalidExpression, // 2006
  missingSemicolon, // 2007
  invalidAssignment, // 2008
  invalidDeclaration, // 2009
  invalidStatement, // 2010

  // Semantic errors (3xxx)
  undeclaredVariable, // 3001
  duplicateDeclaration, // 3002
  typeMismatch, // 3003
  invalidOperation, // 3004
  uninitializedVariable, // 3005
  unusedVariable, // 3006
  invalidTypeConversion, // 3007
  divisionByZero, // 3008
  invalidArrayIndex, // 3009
  outOfScope, // 3010
  unknownFunction, // 3011

  // Structural errors (4xxx)
  missingStartNode, // 4001
  missingEndNode, // 4002
  multipleStartNodes, // 4003
  disconnectedNode, // 4004
  invalidConnection, // 4005
  infiniteLoop, // 4006
  unreachableNode, // 4007
  invalidDecisionBranch, // 4008
  missingReturnPath, // 4009
  cyclicDependency, // 4010

  // Code generation errors (5xxx)
  unsupportedConstruct, // 5001
  codeGenerationFailed, // 5002
  templateError, // 5003

  // Generic
  unknown, // 9999
}

/// Extension for CompilerErrorCode
extension CompilerErrorCodeExtension on CompilerErrorCode {
  int get numericCode {
    switch (this) {
      // Lexical errors
      case CompilerErrorCode.unexpectedCharacter:
        return 1001;
      case CompilerErrorCode.unterminatedString:
        return 1002;
      case CompilerErrorCode.unterminatedComment:
        return 1003;
      case CompilerErrorCode.invalidNumber:
        return 1004;
      case CompilerErrorCode.invalidIdentifier:
        return 1005;
      case CompilerErrorCode.invalidEscapeSequence:
        return 1006;
      case CompilerErrorCode.numberOverflow:
        return 1007;
      case CompilerErrorCode.emptyCharLiteral:
        return 1008;
      case CompilerErrorCode.multiCharacterLiteral:
        return 1009;
      case CompilerErrorCode.invalidFormatSpecifier:
        return 1010;

      // Syntactic errors
      case CompilerErrorCode.unexpectedToken:
        return 2001;
      case CompilerErrorCode.missingToken:
        return 2002;
      case CompilerErrorCode.unbalancedParentheses:
        return 2003;
      case CompilerErrorCode.unbalancedBraces:
        return 2004;
      case CompilerErrorCode.unbalancedBrackets:
        return 2005;
      case CompilerErrorCode.invalidExpression:
        return 2006;
      case CompilerErrorCode.missingSemicolon:
        return 2007;
      case CompilerErrorCode.invalidAssignment:
        return 2008;
      case CompilerErrorCode.invalidDeclaration:
        return 2009;
      case CompilerErrorCode.invalidStatement:
        return 2010;

      // Semantic errors
      case CompilerErrorCode.undeclaredVariable:
        return 3001;
      case CompilerErrorCode.duplicateDeclaration:
        return 3002;
      case CompilerErrorCode.typeMismatch:
        return 3003;
      case CompilerErrorCode.invalidOperation:
        return 3004;
      case CompilerErrorCode.uninitializedVariable:
        return 3005;
      case CompilerErrorCode.unusedVariable:
        return 3006;
      case CompilerErrorCode.invalidTypeConversion:
        return 3007;
      case CompilerErrorCode.divisionByZero:
        return 3008;
      case CompilerErrorCode.invalidArrayIndex:
        return 3009;
      case CompilerErrorCode.outOfScope:
        return 3010;
      case CompilerErrorCode.unknownFunction:
        return 3011;

      // Structural errors
      case CompilerErrorCode.missingStartNode:
        return 4001;
      case CompilerErrorCode.missingEndNode:
        return 4002;
      case CompilerErrorCode.multipleStartNodes:
        return 4003;
      case CompilerErrorCode.disconnectedNode:
        return 4004;
      case CompilerErrorCode.invalidConnection:
        return 4005;
      case CompilerErrorCode.infiniteLoop:
        return 4006;
      case CompilerErrorCode.unreachableNode:
        return 4007;
      case CompilerErrorCode.invalidDecisionBranch:
        return 4008;
      case CompilerErrorCode.missingReturnPath:
        return 4009;
      case CompilerErrorCode.cyclicDependency:
        return 4010;

      // Code generation errors
      case CompilerErrorCode.unsupportedConstruct:
        return 5001;
      case CompilerErrorCode.codeGenerationFailed:
        return 5002;
      case CompilerErrorCode.templateError:
        return 5003;

      case CompilerErrorCode.unknown:
        return 9999;
    }
  }

  String get description {
    switch (this) {
      case CompilerErrorCode.unexpectedCharacter:
        return tr('Carácter inesperado encontrado');
      case CompilerErrorCode.unterminatedString:
        return tr('Cadena de texto no terminada');
      case CompilerErrorCode.unterminatedComment:
        return tr('Comentario no terminado');
      case CompilerErrorCode.invalidNumber:
        return tr('Número inválido');
      case CompilerErrorCode.invalidIdentifier:
        return tr('Identificador inválido');
      case CompilerErrorCode.invalidEscapeSequence:
        return tr('Secuencia de escape inválida');
      case CompilerErrorCode.numberOverflow:
        return tr('Número demasiado grande');
      case CompilerErrorCode.emptyCharLiteral:
        return tr('Literal de carácter vacío');
      case CompilerErrorCode.multiCharacterLiteral:
        return tr('Literal de carácter con múltiples caracteres');
      case CompilerErrorCode.invalidFormatSpecifier:
        return tr('Especificador de formato inválido');
      case CompilerErrorCode.unexpectedToken:
        return tr('Token inesperado');
      case CompilerErrorCode.missingToken:
        return tr('Token faltante');
      case CompilerErrorCode.unbalancedParentheses:
        return tr('Paréntesis desbalanceados');
      case CompilerErrorCode.unbalancedBraces:
        return tr('Llaves desbalanceadas');
      case CompilerErrorCode.unbalancedBrackets:
        return tr('Corchetes desbalanceados');
      case CompilerErrorCode.invalidExpression:
        return tr('Expresión inválida');
      case CompilerErrorCode.missingSemicolon:
        return tr('Punto y coma faltante');
      case CompilerErrorCode.invalidAssignment:
        return tr('Asignación inválida');
      case CompilerErrorCode.invalidDeclaration:
        return tr('Declaración inválida');
      case CompilerErrorCode.invalidStatement:
        return tr('Sentencia inválida');
      case CompilerErrorCode.undeclaredVariable:
        return tr('Variable no declarada');
      case CompilerErrorCode.duplicateDeclaration:
        return tr('Declaración duplicada');
      case CompilerErrorCode.typeMismatch:
        return tr('Tipos incompatibles');
      case CompilerErrorCode.invalidOperation:
        return tr('Operación inválida');
      case CompilerErrorCode.uninitializedVariable:
        return tr('Variable no inicializada');
      case CompilerErrorCode.unusedVariable:
        return tr('Variable no utilizada');
      case CompilerErrorCode.invalidTypeConversion:
        return tr('Conversión de tipo inválida');
      case CompilerErrorCode.divisionByZero:
        return tr('División por cero');
      case CompilerErrorCode.invalidArrayIndex:
        return tr('Índice de arreglo inválido');
      case CompilerErrorCode.outOfScope:
        return tr('Variable fuera de alcance');
      case CompilerErrorCode.unknownFunction:
        return tr('Función no reconocida');
      case CompilerErrorCode.missingStartNode:
        return tr('Falta nodo de inicio');
      case CompilerErrorCode.missingEndNode:
        return tr('Falta nodo de fin');
      case CompilerErrorCode.multipleStartNodes:
        return tr('Múltiples nodos de inicio');
      case CompilerErrorCode.disconnectedNode:
        return tr('Nodo desconectado');
      case CompilerErrorCode.invalidConnection:
        return tr('Conexión inválida');
      case CompilerErrorCode.infiniteLoop:
        return tr('Posible bucle infinito');
      case CompilerErrorCode.unreachableNode:
        return tr('Nodo inalcanzable');
      case CompilerErrorCode.invalidDecisionBranch:
        return tr('Rama de decisión inválida');
      case CompilerErrorCode.missingReturnPath:
        return tr('Falta ruta de retorno');
      case CompilerErrorCode.cyclicDependency:
        return tr('Dependencia cíclica');
      case CompilerErrorCode.unsupportedConstruct:
        return tr('Construcción no soportada');
      case CompilerErrorCode.codeGenerationFailed:
        return tr('Generación de código fallida');
      case CompilerErrorCode.templateError:
        return tr('Error en plantilla');
      case CompilerErrorCode.unknown:
        return tr('Error desconocido');
    }
  }
}
