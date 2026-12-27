/// Semantic Analyzer for FlowCode Diagram Compiler
/// Performs semantic analysis: type checking, scope analysis, and validation
///
/// This is part of Phase 3 of the source-to-source compiler that transforms
/// flowchart diagrams into C code through proper compilation phases.

import '../models/diagram_node.dart';
import '../models/flow_keywords.dart';
import '../models/terminal_info.dart';
import 'token.dart';
import 'symbol_table.dart';
import 'ast_nodes.dart';
import 'compiler_errors.dart';
import 'lexical_analyzer.dart';
import 'program_flow.dart';
import 'source_text.dart';
import '../l10n/app_text.dart';

part 'semantic/semantic_errors.dart';
part 'semantic/semantic_results.dart';
part 'semantic/declaration_gathering.dart';
part 'semantic/node_analysis.dart';
part 'semantic/type_checking.dart';

// ============================================
// MAIN SEMANTIC ANALYZER
// ============================================

/// Semantic analyzer for flowchart diagrams
///
/// Performs:
/// - Type checking
/// - Scope analysis
/// - Undeclared variable detection
/// - Operation compatibility verification
/// - Initialization checking
/// - Usage analysis
class DiagramSemanticAnalyzer {
  /// The symbol table
  late SymbolTable _symbolTable;

  /// The lexer for tokenizing node text
  late DiagramLexicalAnalyzer _lexer;

  /// The type environment (mutable maps)
  late Map<String, DataType> _variableTypes;
  late Map<String, DataType> _expressionTypes;
  late Map<String, DataType> _functionReturnTypes;
  late Map<String, DataType> _arrayElementTypes;

  /// Errors collected during analysis
  final List<CompilerError> _errors = [];

  /// Warnings collected during analysis
  final List<CompilerError> _warnings = [];

  /// Node results
  final Map<String, NodeSemanticResult> _nodeResults = {};

  /// Scope tracking
  final Map<String, int> _nodeScopeLevels = {};
  final Map<String, Set<String>> _accessibleVariables = {};
  final Map<String, String?> _scopeParents = {};

  /// Tipo elegido por el usuario para la variable de cada nodo de entrada
  final Map<String, DataType> _inputTypes = {};

  /// Standard library function return types
  static const Map<String, DataType> _standardFunctions = {
    // C Standard Library
    'printf': DataType.integer,
    'scanf': DataType.integer,
    'sqrt': DataType.double_,
    'pow': DataType.double_,
    'abs': DataType.integer,
    'fabs': DataType.double_,
    'sin': DataType.double_,
    'cos': DataType.double_,
    'tan': DataType.double_,
    'log': DataType.double_,
    'log10': DataType.double_,
    'exp': DataType.double_,
    'floor': DataType.double_,
    'ceil': DataType.double_,
    'round': DataType.double_,
    'strlen': DataType.integer,
    'strcmp': DataType.integer,
    'strcpy': DataType.string,
    'strcat': DataType.string,
    'atoi': DataType.integer,
    'atof': DataType.double_,
    'rand': DataType.integer,
    'srand': DataType.void_,
    // Spanish aliases
    'Leer': DataType.void_,
    'Mostrar': DataType.void_,
    'Escribir': DataType.void_,
    'Imprimir': DataType.void_,
    'Ingresar': DataType.void_,
  };

  /// Initialize the analyzer
  DiagramSemanticAnalyzer() {
    _reset();
  }

  /// Reset the analyzer state
  void _reset() {
    _symbolTable = SymbolTable();
    _lexer = DiagramLexicalAnalyzer();
    _variableTypes = {};
    _expressionTypes = {};
    _functionReturnTypes = Map.from(_standardFunctions);
    _arrayElementTypes = {};
    _errors.clear();
    _warnings.clear();
    _nodeResults.clear();
    _nodeScopeLevels.clear();
    _accessibleVariables.clear();
    _scopeParents.clear();
    _inputTypes.clear();
  }

  /// Main entry point: Analyze a diagram
  ///
  /// [knownFunctions] son las funciones definidas en otros flujos del diagrama.
  SemanticAnalysisResult analyzeDiagram(
    List<DiagramNode> nodes,
    List<Connection> connections, {
    SymbolTable? existingSymbolTable,
    ProgramNode? ast,
    Map<String, DataType> knownFunctions = const {},
  }) {
    _reset();
    _functionReturnTypes.addAll(knownFunctions);
    for (final node in nodes) {
      final inputType = dataTypeFromName('${node.metadata['inputType']}');
      if (inputType != null) _inputTypes[node.id] = inputType;
    }

    // Use existing symbol table if provided
    if (existingSymbolTable != null) {
      _symbolTable = existingSymbolTable;
      // Copy variable types from existing symbol table
      for (final symbol in _symbolTable.allSymbols) {
        _variableTypes[symbol.name] = symbol.dataType;
      }
    }

    // If AST is provided, use it instead of raw nodes
    if (ast != null) {
      return _analyzeProgram(ast);
    }

    // Phase 1: Gather all declarations (first pass)
    _gatherDeclarationsFromNodes(nodes);

    // Phase 2: Analyze each node semantically
    for (final node in nodes) {
      _analyzeNode(node);
    }

    // Phase 3: Post-analysis checks
    _checkUnusedVariables();

    // Build result
    final typeEnv = TypeEnvironment(
      variableTypes: Map.from(_variableTypes),
      expressionTypes: Map.from(_expressionTypes),
      functionReturnTypes: Map.from(_functionReturnTypes),
      arrayElementTypes: Map.from(_arrayElementTypes),
    );

    final scopeResult = ScopeAnalysisResult(
      nodeScopeLevels: Map.from(_nodeScopeLevels),
      accessibleVariables: Map.from(_accessibleVariables),
      scopeParents: Map.from(_scopeParents),
    );

    return SemanticAnalysisResult(
      isValid: _errors.isEmpty,
      errors: List.from(_errors),
      warnings: List.from(_warnings),
      nodeResults: Map.from(_nodeResults),
      symbolTable: _symbolTable,
      typeEnvironment: typeEnv,
      scopeAnalysis: scopeResult,
    );
  }

  /// Analyze from an AST (alternative entry point)
  SemanticAnalysisResult analyzeAST(ProgramNode ast) {
    _reset();
    return _analyzeProgram(ast);
  }

  SemanticAnalysisResult _analyzeProgram(ProgramNode ast) {
    // El AST aporta sus propias declaraciones.
    _symbolTable = SymbolTable();
    _variableTypes = {};

    // Gather declarations from AST
    _gatherDeclarationsFromAST(ast);

    // Analyze each diagram node in AST
    for (final node in ast.diagramNodes) {
      _analyzeASTNode(node);
    }

    // Post-analysis checks
    _checkUnusedVariables();

    final typeEnv = TypeEnvironment(
      variableTypes: Map.from(_variableTypes),
      expressionTypes: Map.from(_expressionTypes),
      functionReturnTypes: Map.from(_functionReturnTypes),
      arrayElementTypes: Map.from(_arrayElementTypes),
    );

    final scopeResult = ScopeAnalysisResult(
      nodeScopeLevels: Map.from(_nodeScopeLevels),
      accessibleVariables: Map.from(_accessibleVariables),
      scopeParents: Map.from(_scopeParents),
    );

    return SemanticAnalysisResult(
      isValid: _errors.isEmpty,
      errors: List.from(_errors),
      warnings: List.from(_warnings),
      nodeResults: Map.from(_nodeResults),
      symbolTable: _symbolTable,
      typeEnvironment: typeEnv,
      scopeAnalysis: scopeResult,
    );
  }

  // ============================================
  // REPORT GENERATION
  // ============================================

  /// Generate a human-readable report
  String generateReport(SemanticAnalysisResult result) {
    final buffer = StringBuffer();

    buffer.writeln('═══════════════════════════════════════════════════════');
    buffer.writeln(tr('           REPORTE DE ANÁLISIS SEMÁNTICO'));
    buffer.writeln('═══════════════════════════════════════════════════════');
    buffer.writeln();

    // Summary
    buffer.writeln(tr('📊 RESUMEN:'));
    buffer.writeln(tr('   Estado: {0}',
        [result.isValid ? tr('✅ VÁLIDO') : tr('❌ CON ERRORES')]));
    buffer.writeln(tr('   Errores: {0}', [result.errorCount]));
    buffer.writeln(tr('   Advertencias: {0}', [result.warningCount]));
    buffer.writeln(
        tr('   Variables declaradas: {0}', [result.symbolTable.symbolCount]));
    buffer.writeln();

    // Errors
    if (result.errors.isNotEmpty) {
      buffer.writeln(tr('❌ ERRORES:'));
      for (final error in result.errors) {
        buffer.writeln('   • [${error.code.name}] ${error.message}');
        if (error.location?.nodeId != null) {
          buffer.writeln(tr('     En nodo: {0}', [error.location!.nodeId]));
        }
      }
      buffer.writeln();
    }

    // Warnings
    if (result.warnings.isNotEmpty) {
      buffer.writeln(tr('⚠️ ADVERTENCIAS:'));
      for (final warning in result.warnings) {
        buffer.writeln('   • [${warning.code.name}] ${warning.message}');
        if (warning.location?.nodeId != null) {
          buffer.writeln(tr('     En nodo: {0}', [warning.location!.nodeId]));
        }
      }
      buffer.writeln();
    }

    // Symbol table
    buffer.writeln(tr('📋 TABLA DE SÍMBOLOS:'));
    for (final symbol in result.symbolTable.allSymbols) {
      buffer.writeln('   • ${symbol.name}: ${symbol.dataType.cRepresentation}');
      buffer.writeln(tr('     Inicializado: {0}',
          [symbol.isInitialized ? tr('Sí') : tr('No')]));
      buffer.writeln(
          tr('     Usado: {0}', [symbol.isUsed ? tr('Sí') : tr('No')]));
    }
    buffer.writeln();

    // Type environment
    if (result.typeEnvironment.variableTypes.isNotEmpty) {
      buffer.writeln(tr('🔤 TIPOS DE VARIABLES:'));
      for (final entry in result.typeEnvironment.variableTypes.entries) {
        buffer.writeln('   ${entry.key}: ${entry.value.cRepresentation}');
      }
      buffer.writeln();
    }

    buffer.writeln('═══════════════════════════════════════════════════════');

    return buffer.toString();
  }
}
