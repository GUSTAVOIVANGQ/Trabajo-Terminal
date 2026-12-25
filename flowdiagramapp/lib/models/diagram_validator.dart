import 'diagram_node.dart';
import 'terminal_info.dart';
import '../l10n/app_text.dart';

part 'validation/iso5807_connection_rules.dart';
part 'validation/iso_symbol_validation.dart';
part 'validation/terminal_and_connection_validation.dart';
part 'validation/structural_flow_validation.dart';

class DiagramValidator {
  /// Validación principal del diagrama
  static ValidationResult validateDiagram(
    List<DiagramNode> nodes,
    List<Connection> connections,
  ) {
    // Resultado inicial válido
    ValidationResult result = ValidationResult();

    // Validar que exista al menos un nodo
    if (nodes.isEmpty) {
      return ValidationResult.withError(
        tr("El diagrama está vacío. Agrega al menos un nodo de inicio."),
      );
    }

    // Validar presencia de nodo de inicio y fin
    final startNodeValidation = _validateStartNode(nodes);
    final endNodeValidation = _validateEndNode(nodes);

    // Combinar resultados
    result = result.merge(startNodeValidation);
    result = result.merge(endNodeValidation);

    // Validar conexiones
    final connectionValidation = _validateConnections(nodes, connections);
    result = result.merge(connectionValidation);

    // Validar que no haya nodos sueltos (excepto el nodo final)
    final disconnectedValidation = _validateNoDisconnectedNodes(
      nodes,
      connections,
    );
    result = result.merge(disconnectedValidation);

    // Validar símbolos ISO 5807 específicos
    final iso5807Validation = _validateISO5807Symbols(nodes, connections);
    result = result.merge(iso5807Validation);

    // Validar flujo estructural
    result = result.merge(_validateStructuralFlowTypeA(nodes, connections));
    result = result.merge(_validateStructuralFlowTypeB(nodes, connections));

    return result;
  }
}
