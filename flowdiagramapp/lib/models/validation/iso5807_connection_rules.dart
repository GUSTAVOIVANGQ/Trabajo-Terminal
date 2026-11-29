part of '../diagram_validator.dart';

// Reglas de conexión por símbolo ISO 5807 y resultado de la validación.

/// ISO 5807 Symbol Connection Rules
/// Defines the structural validation rules for each symbol type
class ISO5807ConnectionRules {
  /// Returns the minimum number of input connections required for a node type
  static int minInputs(NodeType type) {
    switch (type) {
      // Terminal start: no inputs needed
      case NodeType.terminal:
        return 0; // Handled specially - start has 0, end has 1+
      // Connectors: inputs depend on usage
      case NodeType.connector:
      case NodeType.offPageConnector:
        return 0; // Can be entry or exit point
      // Annotations don't participate in flow
      case NodeType.annotation:
      case NodeType.comment:
        return 0;
      // Collate and Summing Junction: need at least 1 input OR output
      case NodeType.collate:
      case NodeType.summingJunction:
        return 0; // Validated separately - needs 1 connection (in or out)
      // All other symbols need at least one input
      default:
        return 1;
    }
  }

  /// Returns the minimum number of output connections required for a node type
  static int minOutputs(NodeType type) {
    switch (type) {
      // Decision needs at least 2 outputs (true/false)
      case NodeType.decision:
        return 2;
      // Parallel mode needs at least 2 outputs
      case NodeType.parallelMode:
        return 2;
      // Loop limit has 2 paths: continue loop or exit
      case NodeType.loopLimit:
        return 2;
      // Terminal end: no outputs
      case NodeType.terminal:
        return 0; // Handled specially - start has 1+, end has 0
      // Connectors: outputs depend on usage
      case NodeType.connector:
      case NodeType.offPageConnector:
        return 0; // Can be entry or exit point
      // Annotations don't participate in flow
      case NodeType.annotation:
      case NodeType.comment:
        return 0;
      // Collate and Summing Junction: need at least 1 input OR output
      case NodeType.collate:
      case NodeType.summingJunction:
        return 0; // Validated separately - needs 1 connection (in or out)
      // All other symbols need at least one output
      default:
        return 1;
    }
  }

  /// Returns true if the node type participates in the main program flow
  static bool participatesInFlow(NodeType type) {
    switch (type) {
      case NodeType.annotation:
      case NodeType.comment:
        return false;
      default:
        return true;
    }
  }

  /// Returns true if the node type can be a standalone element
  static bool canBeStandalone(NodeType type) {
    switch (type) {
      case NodeType.annotation:
      case NodeType.comment:
        return true;
      default:
        return false;
    }
  }

  /// Returns true if the node type is a data storage symbol
  static bool isDataStorageSymbol(NodeType type) {
    switch (type) {
      case NodeType.data:
      case NodeType.storedData:
      case NodeType.internalStorage:
      case NodeType.sequentialStorage:
      case NodeType.directStorage:
      case NodeType.document:
      case NodeType.card:
      case NodeType.punchedTape:
        return true;
      default:
        return false;
    }
  }

  /// Returns true if the node type is an I/O symbol
  static bool isIOSymbol(NodeType type) {
    switch (type) {
      case NodeType.data:
      case NodeType.manualInput:
      case NodeType.display:
        return true;
      default:
        return false;
    }
  }

  /// Returns true if the node type requires at least one connection (input OR output)
  /// These symbols are junction/merge points that need at least one connection
  static bool requiresAtLeastOneConnection(NodeType type) {
    switch (type) {
      case NodeType.collate:
      case NodeType.summingJunction:
        return true;
      default:
        return false;
    }
  }
}

class ValidationResult {
  final bool isValid;
  final List<String> errors;
  final List<String> warnings;

  ValidationResult({
    this.isValid = true,
    List<String>? errors,
    List<String>? warnings,
  })  : errors = errors ?? [],
        warnings = warnings ?? [];

  ValidationResult.withError(String error)
      : isValid = false,
        errors = [error],
        warnings = [];

  ValidationResult.withWarning(String warning)
      : isValid = true,
        errors = [],
        warnings = [warning];

  ValidationResult merge(ValidationResult other) {
    return ValidationResult(
      isValid: isValid && other.isValid,
      errors: [...errors, ...other.errors],
      warnings: [...warnings, ...other.warnings],
    );
  }
}
