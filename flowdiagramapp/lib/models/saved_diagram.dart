import 'dart:convert';
import '../compiler/source_text.dart';
import '../l10n/app_text.dart';
import '../models/diagram_node.dart';
import '../models/flow_keywords.dart';
import 'dart:ui';

class SavedDiagram {
  final int? id;
  final String name;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<DiagramNode> nodes;
  final List<Connection> connections;
  final bool isTemplate;
  final String? userId; // ID del usuario propietario del diagrama

  SavedDiagram({
    this.id,
    required this.name,
    this.description = '',
    required this.createdAt,
    required this.updatedAt,
    required this.nodes,
    required this.connections,
    this.isTemplate = false,
    this.userId,
  });

  /// Indica si el nombre contiene todas las palabras de [query], sin importar
  /// mayúsculas, acentos ni orden.
  bool matchesSearch(String query) {
    final foldedName = FlowKeywords.fold(name);
    return FlowKeywords.fold(query)
        .split(RegExp(r'\s+'))
        .every(foldedName.contains);
  }

  // Crear una copia del diagrama con un nuevo ID u otros campos modificados
  SavedDiagram copyWith({
    int? id,
    String? name,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<DiagramNode>? nodes,
    List<Connection>? connections,
    bool? isTemplate,
    String? userId,
  }) {
    return SavedDiagram(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      nodes: nodes ?? this.nodes,
      connections: connections ?? this.connections,
      isTemplate: isTemplate ?? this.isTemplate,
      userId: userId ?? this.userId,
    );
  }

  static final RegExp _copySuffix = RegExp(r' \((copia|copy)( \d+)?\)$');

  /// Nombre para una copia de [name] que no esté en [taken]: "X (copia)",
  /// "X (copia 2)"… Una copia de "X (copia)" también sigue esa cuenta.
  static String copyName(String name, Iterable<String> taken) {
    final base = name.replaceFirst(_copySuffix, '');
    final used = taken.toSet();
    var copy = tr('{0} (copia)', [base]);
    for (var i = 2; used.contains(copy); i++) {
      copy = tr('{0} (copia {1})', [base, i]);
    }
    return copy;
  }

  /// Diagrama nuevo, aún sin guardar, con el contenido de una plantilla.
  ///
  /// Al guardarlo se crea un diagrama propio y la plantilla no cambia.
  SavedDiagram copyFromTemplate() {
    final now = DateTime.now();
    return SavedDiagram(
      name: name,
      description: description,
      createdAt: now,
      updatedAt: now,
      nodes: nodes,
      connections: connections,
    );
  }

  /// El mismo diagrama con el trazado automático en todas sus flechas.
  ///
  /// Para los que no se pueden acomodar: con flechas cuadradas, los retornos de
  /// bucle pasarían por encima de los nodos.
  SavedDiagram withAutomaticArrows() => copyWith(
        connections: [
          for (final connection in connections)
            Connection(
              source: connection.source,
              target: connection.target,
              label: connection.label,
            ),
        ],
      );

  /// Si tiene los mismos nodos, con el mismo texto, unidos de la misma forma.
  bool hasSameFlowAs(SavedDiagram other) {
    List<String> flow(SavedDiagram diagram) {
      final index = {
        for (final (i, node) in diagram.nodes.indexed) node.id: i,
      };
      return [
        for (final node in diagram.nodes) '${node.type.name} ${node.text}',
        for (final c in diagram.connections)
          '${index[c.source.id]} ${index[c.target.id]} ${c.label}',
      ];
    }

    final own = flow(this);
    final others = flow(other);
    return own.length == others.length &&
        own.indexed.every((entry) => others[entry.$1] == entry.$2);
  }

  /// Indica si ya existe en la base de datos.
  bool get isStored => id != null;

  // Convertir el diagrama a un mapa para guardarlo en la base de datos
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'nodes_data': jsonEncode(_serializeNodes()),
      'connections_data': jsonEncode([
        for (final connection in connections) connection.toMap(),
      ]),
      'is_template': isTemplate ? 1 : 0,
      'user_id': userId,
    };
  }

  // Crear un diagrama desde un mapa (registro de la base de datos)
  factory SavedDiagram.fromMap(Map<String, dynamic> map) {
    final List<Map<String, dynamic>> nodesData =
        List<Map<String, dynamic>>.from(jsonDecode(map['nodes_data']));

    final List<DiagramNode> nodes = nodesData.map((nodeData) {
      final type = migrateNodeType(nodeData['type']);
      return DiagramNode(
        id: nodeData['id'],
        type: type,
        position: Offset(nodeData['x'], nodeData['y']),
        text: migrateNodeText(type, nodeData['text']),
        metadata: nodeData['metadata'] != null
            ? Map<String, dynamic>.from(nodeData['metadata'])
            : {}, // Cargar metadata o usar diccionario vacío
      );
    }).toList();

    final List<Map<String, dynamic>> connectionsData =
        List<Map<String, dynamic>>.from(jsonDecode(map['connections_data']));

    final List<Connection> connections = connectionsData.map((connData) {
      final sourceNode = nodes.firstWhere(
        (node) => node.id == connData['source_id'],
      );
      final targetNode = nodes.firstWhere(
        (node) => node.id == connData['target_id'],
      );

      return Connection.fromMap(
        connData,
        source: sourceNode,
        target: targetNode,
      );
    }).toList();

    return SavedDiagram(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
      nodes: nodes,
      connections: connections,
      isTemplate: map['is_template'] == 1,
      userId: map['user_id'],
    );
  }

  // Serializar los nodos para su almacenamiento
  List<Map<String, dynamic>> _serializeNodes() {
    return nodes.map((node) {
      return {
        'id': node.id,
        'type': node.type.name,
        'x': node.position.dx,
        'y': node.position.dy,
        'text': node.text,
        'metadata': node.metadata, // Incluir metadata en la serialización
      };
    }).toList();
  }

  /// Texto de un nodo guardado, como lo escribe esta versión: las decisiones
  /// antiguas tenían signos de interrogación.
  static String migrateNodeText(NodeType type, String text) =>
      type == NodeType.decision ? conditionText(text) : text;

  // Migrar tipos de nodos antiguos a los nuevos (compatibilidad hacia atrás)
  static NodeType migrateNodeType(String typeString) {
    // Mapa de tipos antiguos a nuevos
    const Map<String, String> migrationMap = {
      'start': 'terminal', // start fue renombrado a terminal
      'end': 'terminal', // end fue renombrado a terminal
      'loop': 'preparation', // loop fue renombrado a preparation
      'subprocess':
          'predefinedProcess', // subprocess fue renombrado a predefinedProcess
    };

    // Si el tipo está en el mapa de migración, usar el nuevo nombre
    final migratedType = migrationMap[typeString] ?? typeString;

    try {
      return NodeType.values.byName(migratedType);
    } catch (e) {
      // Si aún así falla, usar terminal como valor por defecto
      print(
          'Warning: Unknown node type "$typeString", using terminal as default');
      return NodeType.terminal;
    }
  }
}
