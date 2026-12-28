import 'package:flowdiagramapp/compiler/compiler_pipeline.dart';
import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/diagram_validator.dart';
import 'package:flowdiagramapp/models/flow_keywords.dart';
import 'package:flowdiagramapp/services/diagram_language_service.dart';
import 'package:flowdiagramapp/services/template_definitions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _types = {
  't': NodeType.terminal,
  'p': NodeType.process,
  'd': NodeType.data,
  'q': NodeType.decision,
  'h': NodeType.preparation,
  's': NodeType.predefinedProcess,
};

/// Diagrama escrito de forma compacta: la primera letra del ID indica el tipo
/// de nodo y cada conexión es "origen>destino" o "origen>destino:etiqueta".
class _Diagram {
  final Map<String, DiagramNode> _byId;
  final List<Connection> connections;

  _Diagram._(this._byId, this.connections);

  factory _Diagram(Map<String, String> texts, String flow,
      {Map<String, Map<String, dynamic>> metadata = const {}}) {
    final nodes = {
      for (final entry in texts.entries)
        entry.key: DiagramNode(
          id: entry.key,
          type: _types[entry.key[0]]!,
          position: Offset.zero,
          text: entry.value,
          metadata: {...?metadata[entry.key]},
        ),
    };
    return _Diagram._(nodes, [
      for (final edge in flow.split(' '))
        Connection(
          source: nodes[edge.split('>')[0]]!,
          target: nodes[edge.split('>')[1].split(':')[0]]!,
          label: edge.contains(':') ? edge.split(':')[1] : '',
        ),
    ]);
  }

  List<DiagramNode> get nodes => _byId.values.toList();

  CompilationResult compile() => nodes.compile(connections);

  /// Cuerpo del programa en una línea por sentencia, sin comentarios.
  String code() {
    final result = compile();
    expect(result.errors.all.where((e) => e.severity.name == 'error').toList(),
        isEmpty);
    expect(result.success, isTrue);
    return _plain(result.generatedCode!);
  }
}

String _plain(String code) => code
    .split('\n')
    .map((line) => line.trim())
    .where((line) =>
        line.isNotEmpty && !line.startsWith('//') && !line.startsWith('#'))
    .join('\n');

/// Diagrama sin decisiones: cada texto de [steps] va después del anterior, con
/// la letra de su tipo de nodo delante ("p:x = 1").
_Diagram _sequence(List<String> steps) {
  final texts = {
    't0': 'Inicio',
    for (final (i, step) in steps.indexed) '${step[0]}$i': step.substring(2),
    't1': 'Fin',
  };
  final ids = texts.keys.toList();
  return _Diagram(
    texts,
    [for (var i = 1; i < ids.length; i++) '${ids[i - 1]}>${ids[i]}'].join(' '),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Decisiones', () {
    for (final labels in [
      ['Sí', 'No'],
      ['Verdadero', 'Falso'],
      ['Yes', 'No'],
      ['', ''],
    ]) {
      test('ramas con dos nodos, etiquetas $labels', () {
        final code = _Diagram(
                {
              't0': 'Inicio', 'p0': 'int x = 1, y', 'q': 'x > 0', //
              'p1': 'y = 1', 'p2': 'y = y + 1',
              'p3': 'y = 5', 'p4': 'y = y - 1',
              'd': 'Mostrar y', 't1': 'Fin',
            },
                't0>p0 p0>q q>p1:${labels[0]} p1>p2 p2>d '
                'q>p3:${labels[1]} p3>p4 p4>d d>t1')
            .code();
        expect(
            code,
            contains('if (x > 0) {\ny = 1;\ny = y + 1;\n}\n'
                'else {\ny = 5;\ny = y - 1;\n}\n'
                'printf("%d\\n", y);'));
      });
    }

    test('rama verdadera vacía invierte la condición', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'int x = 1', 'q': 'x > 0', 'p1': 'x = 0', //
        't1': 'Fin',
      }, 't0>p0 p0>q q>t1:Sí q>p1:No p1>t1')
          .code();
      expect(code, contains('if (!(x > 0)) {\nx = 0;\n}'));
    });

    test('"y" y "o" son operadores o variables según su posición', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'int y = 1, o = 2', 'q': 'y > 0 y o > 1', //
        'd': 'Mostrar y, o', 't1': 'Fin',
      }, 't0>p0 p0>q q>d:Sí d>t1 q>t1:No')
          .code();
      expect(code, contains('if (y > 0 && o > 1) {'));
      expect(code, contains('printf("%d %d\\n", y, o);'));
    });
  });

  group('Switch', () {
    const texts = {
      't0': 'Inicio', 'p0': 'int op', 'd0': 'Leer op', 'p': 'switch(op)', //
      'd1': 'Mostrar "uno"', 'd2': 'Mostrar "dos"', 'd3': 'Mostrar "otro"',
      't1': 'Fin',
    };
    const expected = 'switch (op) {\ncase 1:\nprintf("uno\\n");\nbreak;\n'
        'case 2:\nprintf("dos\\n");\nbreak;\n'
        'default:\nprintf("otro\\n");\nbreak;\n}';

    test('como cadena de comparaciones', () {
      final code = _Diagram(
        {...texts, 'q1': 'op == 1', 'q2': 'op == 2'},
        't0>p0 p0>d0 d0>p p>q1 q1>d1:Sí q1>q2:No q2>d2:Sí q2>d3:No '
        'd1>t1 d2>t1 d3>t1',
      ).code();
      expect(code, contains(expected));
    });

    test('como una flecha por caso', () {
      final code = _Diagram(
        {...texts, 'q1': 'case 1', 'q2': 'case 2', 'q3': 'default'},
        't0>p0 p0>d0 d0>p p>q1 p>q2 p>q3 q1>d1 q2>d2 q3>d3 '
        'd1>t1 d2>t1 d3>t1',
      ).code();
      expect(code, contains(expected));
    });

    test('dentro de un ciclo no usa break para salir del ciclo', () {
      final code = _Diagram(
        {...texts, 'q1': 'op == 1', 'q2': 'op == 0'},
        't0>p0 p0>d0 d0>p p>q1 q1>d1:Sí d1>d0 q1>q2:No q2>d2:Sí d2>t1 '
        'q2>d3:No d3>d0',
      ).code();
      expect(code, isNot(contains('switch')));
      expect(code, contains('else if (op == 0) {\nbreak;\n}'));
    });
  });

  group('Ciclos', () {
    test('la rama que repite puede ser "No"', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'int i = 0', 'q': 'i == 3', 'p1': 'i++', //
        't1': 'Fin',
      }, 't0>p0 p0>q q>t1:Sí q>p1:No p1>q')
          .code();
      expect(code, contains('while (!(i == 3)) {\ni++;\n}'));
    });

    test('salida anticipada con break', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'int i = 0', 'q1': 'i < 9', 'q2': 'i == 5', //
        'p1': 'i++', 'd': 'Mostrar i', 't1': 'Fin',
      }, 't0>p0 p0>q1 q1>q2:Sí q1>d:No q2>d:Sí q2>p1:No p1>q1 d>t1')
          .code();
      expect(code, contains('if (i == 5) {\nbreak;\n}'));
      expect('printf'.allMatches(code).length, 1);
    });

    test('do-while con mensaje de error', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'int n', 'd0': 'Leer n', 'q': 'n > 0', //
        'd1': 'Mostrar "Otra vez"', 't1': 'Fin',
      }, 't0>p0 p0>d0 d0>q q>t1:Sí q>d1:No d1>d0')
          .code();
      expect(code, contains('do {\nprintf("Ingrese n: ");\nscanf("%d", &n);'));
      expect(code, contains('} while (!(n > 0));'));
      expect(code, contains('printf("Otra vez\\n");'));
    });

    test('for anidados: solo se declara fuera lo que se usa fuera', () {
      final code = _Diagram(
              {
            't0': 'Inicio', 'h1': 'for (int i = 0; i < 2; i++)', //
            'h2': 'for (int j = 0; j < 2; j++)', 'd1': 'Mostrar i, j',
            'd2': 'Mostrar i', 't1': 'Fin',
          },
              't0>h1 h1>h2:Verdadero h2>d1:Verdadero d1>h2 h2>h1:Falso '
              'h1>d2:Falso d2>t1')
          .code();
      expect(
          code,
          contains('for (i = 0; i < 2; i++) {\nfor (int j = 0; j < 2; j++) {\n'
              'printf("%d %d\\n", i, j);\n}\n}\nprintf("%d\\n", i);'));
    });
  });

  group('Entrada y salida', () {
    test('verbos en inglés', () {
      final diagram = _Diagram({
        't0': 'Start', 'p': 'int age', 'd0': 'Read age', //
        'd1': 'Show "Age", age', 'd2': 'Print age + 1', 't1': 'End',
      }, 't0>p p>d0 d0>d1 d1>d2 d2>t1');
      expect(
          DiagramValidator.validateDiagram(diagram.nodes, diagram.connections)
              .isValid,
          isTrue);
      final code = diagram.code();
      expect(code, contains('scanf("%d", &age);'));
      expect(code, contains('printf("Age %d\\n", age);'));
      expect(code, contains('printf("%d\\n", age + 1);'));
    });

    test('variables que se llaman como un verbo', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'int input = 1, show, output', //
        'p1': 'show = input + 1', 'p2': 'output = show',
        'd': 'Mostrar input, show, output', 't1': 'Fin',
      }, 't0>p0 p0>p1 p1>p2 p2>d d>t1')
          .code();
      expect(code, contains('printf("%d %d %d\\n", input, show, output);'));
    });

    test('los textos y los valores conservan su orden', () {
      final code = _Diagram({
        't0': 'Inicio', 'p': 'int a = 2\nfloat r = 1.5', //
        'd': 'Mostrar a, "x", 3, "=", r, "100%"', 't1': 'Fin',
      }, 't0>p p>d d>t1')
          .code();
      expect(code, contains('printf("%d x %d = %f 100%%\\n", a, 3, r);'));
    });

    test('respeta el tipo elegido en el nodo de entrada', () {
      final code = _Diagram(
          {
            't0': 'Inicio', 'd0': 'Leer nombre', 'd1': 'Mostrar nombre', //
            't1': 'Fin',
          },
          't0>d0 d0>d1 d1>t1',
          metadata: {
            'd0': {'inputType': 'string'},
          }).code();
      expect(code, contains('char nombre[100];'));
      expect(code, contains('scanf("%s", nombre);'));
      expect(code, contains('printf("%s\\n", nombre);'));
    });
  });

  group('Matrices', () {
    /// Programa que ejecuta [steps] uno tras otro; "Mostrar", "Leer" y
    /// "return" son nodos de datos.
    _Diagram program(List<String> steps) {
      final texts = {'t0': 'Inicio'};
      for (final (i, step) in steps.indexed) {
        final isData = RegExp(r'^(Mostrar|Leer|return)').hasMatch(step);
        texts['${isData ? 'd' : 'p'}$i'] = step;
      }
      texts['t1'] = 'Fin';
      final ids = texts.keys.toList();
      return _Diagram(
          texts,
          [
            for (var i = 1; i < ids.length; i++) '${ids[i - 1]}>${ids[i]}',
          ].join(' '));
    }

    test('se declaran, se leen y se muestran', () {
      final code = program([
        'int m[2][3], i = 0, j = 1', 'Leer m[i][j]', //
        'm[1][2] = m[i][j] * 2', 'Mostrar "Valor:", m[1][2]',
      ]).code();
      expect(code, contains('int main() {\nint m[2][3];\nint i, j;'));
      expect(
          code,
          contains('printf("Ingrese m[%d][%d]: ", i, j);\n'
              'scanf("%d", &m[i][j]);\n'
              'm[1][2] = m[i][j] * 2;\n'
              'printf("Valor: %d\\n", m[1][2]);'));
    });

    test('con valores iniciales y más de dos dimensiones', () {
      final code = program([
        'int a = 5, b = 6',
        'int m[2][2] = {{1, 2}, {a, b}}, total = 0',
        'float cubo[2][2][2]',
        'cubo[0][1][0] = 1.5',
        'total = m[1][0] + m[1][1]',
        'Mostrar total, cubo[0][1][0]',
      ]).code();
      expect(code, contains('int m[2][2] = {{1, 2}, {a, b}};'));
      expect(code, contains('float cubo[2][2][2];'));
      expect('int a, b, total;'.allMatches(code).length, 1);
      expect(code, contains('printf("%d %f\\n", total, cubo[0][1][0]);'));
    });

    test('las variables que siguen a un arreglo con valores se declaran', () {
      final code = program([
        'int a = 1, b = 2', 'int v[2] = {a, b}, x, y', 'x = v[0]', //
        'y = v[1]', 'Mostrar x, y',
      ]).code();
      expect(code, contains('int a, b, x, y;'));
      expect(code, contains('int v[2] = {a, b};'));
    });

    test('el tipo sale de los elementos', () {
      final code = program([
        'int v[2], i = 0', 'float f[2][2]', 'v[0] = 1', 'f[0][1] = 2.5', //
        'Mostrar v[0] + f[0][1], f[v[i]][0], v[0]',
      ]).code();
      expect(code,
          contains('printf("%f %f %d\\n", v[0] + f[0][1], f[v[i]][0], v[0]);'));
    });

    test('una matriz de char es una lista de textos', () {
      final code = program([
        'char nombres[3][20], letra', 'Leer nombres[0]', //
        'nombres[1] = "Ana"', "nombres[2][0] = 'Z'", 'letra = nombres[0][0]',
        'Mostrar nombres[0], nombres[1], nombres[2][0], letra',
      ]).code();
      expect(code, contains('char nombres[3][20];'));
      expect(code, contains('scanf("%s", nombres[0]);'));
      expect(code, contains('strcpy(nombres[1], "Ana");'));
      expect(code, contains("nombres[2][0] = 'Z';"));
      expect(
          code,
          contains('printf("%s %s %c %c\\n", nombres[0], nombres[1], '
              'nombres[2][0], letra);'));
    });

    test('una lista de cadenas reserva memoria para cada texto', () {
      final code = program([
        'cadena dias[2]', 'Leer dias[0]', 'dias[1] = "Lunes"', //
        'Mostrar dias[0], dias[1]',
      ]).code();
      expect(code, contains('char dias[2][100];'));
      expect(code, contains('scanf("%s", dias[0]);'));
      expect(code, contains('strcpy(dias[1], "Lunes");'));
      expect(code, contains('printf("%s %s\\n", dias[0], dias[1]);'));
    });

    test('se pueden enviar a una función', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'int m[2][2] = {{1, 2}, {3, 4}}, s', //
        'p1': 's = Traza(m)', 'd0': 'Mostrar s', 't1': 'Fin',
        't2': 'Inicio Traza(int m[2][2])', 'p2': 'int t',
        'p3': 't = m[0][0] + m[1][1]', 'd1': 'return t', 't3': 'Fin Traza',
      }, 't0>p0 p0>p1 p1>d0 d0>t1 t2>p2 p2>p3 p3>d1 d1>t3')
          .code();
      expect(code, contains('int Traza(int m[2][2]) {'));
      expect(code, contains('s = Traza(m);'));
    });

    test('un corchete sin cerrar sigue siendo un error', () {
      final result = program(['int m[2][2', 'Mostrar 1']).compile();
      expect(result.success, isFalse);
    });
  });

  group('Arreglos con tamaño variable', () {
    test('se declaran cuando ya se conoce el tamaño', () {
      final code = _sequence([
        'd:Leer n', 'p:int m[n][n], s = 1', 'p:float v[2 * n + 1]', //
        'p:m[0][1] = s', 'p:v[n] = 1.5', 'd:Mostrar m[0][1], v[n]',
      ]).code();
      expect(
          code,
          contains('int n, s;\n'
              'printf("Ingrese n: ");\n'
              'scanf("%d", &n);\n'
              'int m[n][n];\ns = 1;\n'
              'float v[2 * n + 1];\n'
              'm[0][1] = s;\nv[n] = 1.5;\n'
              r'printf("%d %f\n", m[0][1], v[n]);'));
    });

    test('de textos, estructuras y punteros', () {
      final code = _sequence([
        'p:struct Punto { int x; }', 'p:int n = 2, x = 5', //
        'p:cadena dias[n]', 'p:struct Punto ps[n]', 'p:int *p[n]',
        'p:dias[0] = "Lunes"', 'p:ps[1].x = 3', 'p:p[0] = &x',
        'd:Mostrar dias[0], ps[1].x',
      ]).code();
      expect(
          code,
          contains('char dias[n][100];\nstruct Punto ps[n];\nint *p[n];\n'
              'strcpy(dias[0], "Lunes");\nps[1].x = 3;\n'));
      expect(code, contains(r'printf("%s %d\n", dias[0], ps[1].x);'));
    });

    test('el tamaño puede salir de otro arreglo o de una función', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'int a[2]', 'p1': 'a[0] = 3', //
        'p2': 'int v[a[0]], w[Doble(a[0])][2]', 'p3': 'w[v[0]][1] = 1',
        't1': 'Fin',
        't2': 'Inicio Doble(int k)', 'd1': 'Retornar 2 * k', 't3': 'Fin Doble',
      }, 't0>p0 p0>p1 p1>p2 p2>p3 p3>t1 t2>d1 d1>t3')
          .code();
      expect(code, contains('int a[2];\na[0] = 3;'));
      expect(code, contains('int v[a[0]];\nint w[Doble(a[0])][2];'));
    });

    test('se recorren con un for y en un nodo de preparación', () {
      final code = _Diagram({
        't0': 'Inicio', 'h0': 'int n = 3; int v[n];', //
        'h1': 'int i = 0; i < n; i++', 'p1': 'v[i] = i', 'd0': 'Mostrar v[2]',
        't1': 'Fin',
      }, 't0>h0 h0>h1 h1>p1:Sí p1>h1 h1>d0:No d0>t1')
          .code();
      expect(
          code,
          contains('int n;\nn = 3;\nint v[n];\n'
              'for (int i = 0; i < n; i++) {\nv[i] = i;\n}\n'));
    });

    test('se envían a una función con su tamaño', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'int n = 2, s', 'p1': 'int m[n][n]', //
        'p2': 's = Ultimo(n, m)', 't1': 'Fin',
        't2': 'Inicio Ultimo(int k, int a[k][k])', 'p3': 'int copia[k]',
        'p4': 'copia[0] = a[k - 1][k - 1]', 'd1': 'Retornar copia[0]',
        't3': 'Fin Ultimo',
      }, 't0>p0 p0>p1 p1>p2 p2>t1 t2>p3 p3>p4 p4>d1 d1>t3')
          .code();
      expect(code, contains('int Ultimo(int k, int a[k][k]) {\nint copia[k];'));
    });

    test('el mismo nombre en cada rama de una decisión', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'int n = 3', 'q': 'n > 2', //
        'p1': 'int v[n]\nv[0] = 5', 'p2': 'int v[2]\nv[1] = 6', 't1': 'Fin',
      }, 't0>p0 p0>q q>p1:Sí q>p2:No p1>t1 p2>t1')
          .code();
      expect(
          code,
          contains('int n;\nn = 3;\nif (n > 2) {\nint v[n];\nv[0] = 5;\n}\n'
              'else {\nint v[2];\nv[1] = 6;\n}'));
    });

    List<String> errors(_Diagram diagram) => [
          for (final error in diagram.compile().errors.all)
            if (error.severity.name == 'error') error.message,
        ];

    for (final MapEntry(key: steps, value: message) in {
      ['p:int v[n]']: 'Variable no declarada: n',
      ['p:int n', 'p:int v[n]']: '"n" todavía no tiene un valor',
      ['p:int v[n]', 'p:int n = 3']: '"n" todavía no tiene un valor',
      ['p:int v[n]', 'd:Leer n']: '"n" todavía no tiene un valor',
      ['p:float n = 3', 'p:int v[n]']: 'debe ser un número entero, pero es "n"',
      ['p:int v[2.5]']: 'debe ser un número entero, pero es "2.5"',
      ['p:int a[2]', 'p:int v[a]']: 'debe ser un número entero, pero es "a"',
      ['p:int n = 2', 'p:int v[n] = {1, 2}']: 'Con valores iniciales',
      ['p:int v[0]']: 'por ejemplo: int v[5].',
      ['p:int v[]']: 'por ejemplo: int v[5].',
      ['p:int m[][] = {{1, 2}}']: 'por ejemplo: int m[][5].',
      ['p:int n = 2', 'p:int m[n][n]', 'p:m[0] = 1']: 'usa m[fila][columna]',
      ['p:int n = 2', 'p:int v[n]', 'p:int v[n]']: 'ya ha sido declarada',
      ['p:int n = 2', 'p:v[0] = 1', 'p:int v[n]']: 'se usa antes de declararse',
    }.entries) {
      test('avisa en ${steps.map((s) => s.substring(2)).join(' → ')}', () {
        expect(errors(_sequence(steps)), [contains(message)]);
      });
    }

    test('avisa si se usa fuera de la decisión donde se declara', () {
      for (final declaration in ['int v[n]', 'int v[2] = {1, 2}']) {
        final diagram = _Diagram({
          't0': 'Inicio', 'p0': 'int n = 3', 'q': 'n > 2', //
          'p1': declaration, 'p2': 'n = 1', 'd0': 'Mostrar v[0]', 't1': 'Fin',
        }, 't0>p0 p0>q q>p1:Sí q>p2:No p1>d0 p2>d0 d0>t1');
        expect(errors(diagram), [contains('solo existe dentro de la decisión')],
            reason: declaration);
      }
    });

    test('avisa si a un parámetro le falta su tamaño', () {
      _Diagram function(String parameters) => _Diagram({
            't0': 'Inicio', 't1': 'Fin', //
            't2': 'Inicio Uno($parameters)', 'd1': 'Retornar a[0][0]',
            't3': 'Fin Uno',
          }, 't0>t1 t2>d1 d1>t3');
      expect(errors(function('int a[k][k], int k')),
          [contains('Escribe "k" como parámetro antes de "a"')]);
      expect(errors(function('int a[][]')),
          [contains('por ejemplo: int a[][5].')]);
      expect(errors(function('int k, int a[][k]')), isEmpty);
    });
  });

  group('Índices de los arreglos', () {
    const declare = 'int v[5], m[2][2], c[2][2][2], x = 1, i = 0\n'
        'char texto[20], nombres[3][20]\ncadena dias[2]\nint *p = v';

    List<String> errors(String text) {
      final type = RegExp(r'^(Leer|Mostrar)').hasMatch(text)
          ? 'd'
          : text.endsWith('?')
              ? 'q'
              : 'p';
      final result = _Diagram({
        't0': 'Inicio', 'p0': declare, '${type}1': text, 't1': 'Fin', //
      }, 't0>p0 p0>${type}1 ${type}1>t1')
          .compile();
      return [
        for (final error in result.errors.all)
          if (error.severity.name == 'error') error.message,
      ];
    }

    const wrong = {
      'm[0] = 3': 'usa m[fila][columna]',
      'm = 3': 'usa m[fila][columna]',
      'x = x + m[i]': 'usa m[fila][columna]',
      'int suma = m[0] * 2': 'usa m[fila][columna]',
      'm[0]++': 'usa m[fila][columna]',
      'm[0][1][1] = 2': 'usa m[fila][columna]',
      'Leer m[0]': 'usa m[fila][columna]',
      'Mostrar m[0][0][0]': 'usa m[fila][columna]',
      '¿m[i] > 3?': 'usa m[fila][columna]',
      'v = 3': 'usa v[posición]',
      'v += 3': 'usa v[posición]',
      'x = v[m[0]]': 'usa m[fila][columna]',
      'Leer x, v': 'usa v[posición]',
      'v[0][1] = 2': 'usa v[posición]',
      'c[0][1] = 2': 'usa 3 índices',
      'Leer nombres': 'usa nombres[posición]',
      'dias = "Lunes"': 'usa dias[posición]',
      'x[0] = 2': '"x" no es un arreglo',
      'Mostrar x[i]': '"x" no es un arreglo',
    };
    wrong.forEach((text, message) {
      test('avisa en $text', () {
        expect(errors(text), [contains(message)]);
      });
    });

    for (final text in [
      'm[0][1] = m[i][x] + v[m[0][0]]',
      'v[x + 1] = c[0][1][i]',
      'p = m[0]',
      'p = v',
      'p[2] = 4',
      'x = *(v + i)',
      'x = *v + 2',
      'x = p == v',
      'x = sizeof(m) / sizeof(m[0])',
      'x = strlen(nombres[0])',
      'nombres[0] = "Ana"',
      'nombres[0][1] = \'a\'',
      'texto = "m[0]"',
      'Leer texto, nombres[0], dias[1], m[0][0]',
      'Mostrar "v[0][0]", v, m[0], nombres[1], texto',
      '¿m[0][1] > v[0] && x < 3?',
    ]) {
      test('acepta $text', () => expect(errors(text), isEmpty));
    }
  });

  group('Mensajes que piden los datos', () {
    String read(String data, {String declare = 'int x, y', String? before}) =>
        _Diagram({
          't0': 'Inicio', 'p': declare, //
          if (before != null) 'd0': before,
          'd1': data, 't1': 'Fin',
        }, before == null ? 't0>p p>d1 d1>t1' : 't0>p p>d0 d0>d1 d1>t1')
            .code();

    test('cada variable se pide justo antes de leerla', () {
      expect(
          read('Leer x, y'),
          contains('printf("Ingrese x: ");\nscanf("%d", &x);\n'
              'printf("Ingrese y: ");\nscanf("%d", &y);'));
    });

    test('también con scanf escrito a mano', () {
      expect(read('scanf("%d %d", &x, &y)'),
          contains('printf("Ingrese x, y: ");\nscanf("%d %d", &x, &y);'));
      expect('Ingrese'.allMatches(read(r'printf("X: "); scanf("%d", &x);')),
          isEmpty);
    });

    for (final message in [
      'Mostrar "Ingrese un número"',
      'Escribir "Edad:"',
      'Mostrar "¿Cuántos años tienes?"',
      'Escribir("Dame x")',
      'Print "Enter a number"',
      r'printf("Edad: \n")',
      'Mostrar "Ingrese el dato", y',
    ]) {
      test('no se repite después de $message', () {
        expect(read('Leer x', before: message), isNot(contains('"Ingrese x')));
      });
    }

    for (final message in [
      'Mostrar "Bienvenido"',
      'Mostrar "Total:", y',
      'Mostrar "Total:" y',
      'Mostrar "No ingresó un valor válido"',
      r'printf("Total: %d:", y)',
      'Mostrar y',
    ]) {
      test('se agrega después de $message', () {
        expect(read('Leer x', before: message),
            contains('printf("Ingrese x: ");\nscanf("%d", &x);'));
      });
    }

    test('no se agrega si el propio nodo trae su mensaje', () {
      final code = read('Leer "Dame x:", x');
      expect(code, contains('printf("Dame x:");\nscanf("%d", &x);'));
      expect(code, isNot(contains('Ingrese')));
    });

    test('se agrega si algún camino llega sin haber pedido el dato', () {
      final code = _Diagram({
        't0': 'Inicio', 'p': 'int x', 'd0': 'Mostrar "Edad:"', //
        'd1': 'Leer x', 'q': 'x > 0', 't1': 'Fin',
      }, 't0>p p>d0 d0>d1 d1>q q>t1:Sí q>d1:No')
          .code();
      expect(code, contains('do {\nprintf("Ingrese x: ");\nscanf("%d", &x);'));
    });

    test('en un arreglo muestra la posición', () {
      const declare = 'int v[5], i = 1';
      expect(read('Leer v[i]', declare: declare),
          contains('printf("Ingrese v[%d]: ", i);\nscanf("%d", &v[i]);'));
      expect(read('Leer v[i % 2]', declare: declare),
          contains('printf("Ingrese v[%d]: ", i % 2);'));
      expect(read('Leer v[0]', declare: declare),
          contains('printf("Ingrese v[0]: ");'));
      // "i++" no debe evaluarse dos veces.
      expect(read('Leer v[i++]', declare: declare),
          contains('printf("Ingrese v[i++]: ");'));
    });

    test('siguen el idioma de la app', () async {
      SharedPreferences.setMockInitialValues({});
      final service = DiagramLanguageService();
      await service.setLanguage(FlowLanguage.en);
      addTearDown(() => service.setLanguage(FlowLanguage.es));
      expect(read('Read x'), contains('printf("Enter x: ");'));
    });
  });

  group('Funciones', () {
    test('variables propias, tipo de retorno y orden', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'int x = 3\nfloat r', 'p1': 'r = Mitad(x)', //
        's': 'Saluda(x)', 'd': 'Mostrar r', 't1': 'Fin',
        'tf': 'Inicio Mitad(int n)', 'pf': 'float x = n / 2.0',
        'df': 'Retornar x', 'tg': 'Fin Mitad',
        'th': 'Start Saluda(n)', 'dh': 'Print n', 'ti': 'End Saluda',
      }, 't0>p0 p0>p1 p1>s s>d d>t1 tf>pf pf>df df>tg th>dh dh>ti')
          .code();
      expect(code, startsWith('float Mitad(int n);\nvoid Saluda(int n);\n'));
      expect(
          code,
          contains('float Mitad(int n) {\nfloat x;\nx = n / 2.0;\n'
              'return x;\n}'));
      expect(code, contains('int x;\nfloat r;\nx = 3;\nr = Mitad(x);'));
      expect(code.indexOf('int main()'),
          greaterThan(code.indexOf('printf("%d\\n", n);')));
    });

    group('con firma elegida', () {
      _Diagram program(String signature, String body, String call) => _Diagram({
            't0': 'Inicio', 'p0': 'int a = 7, b = 2', 'p1': call,
            't1': 'Fin', //
            'ta': signature, 'da': body, 'tb': 'Fin F',
          }, 't0>p0 p0>p1 p1>t1 ta>da da>tb');

      String errors(_Diagram diagram) {
        final result = diagram.compile();
        expect(result.success, isFalse);
        return result.errors.all.map((e) => e.message).join('\n');
      }

      test('el tipo elegido manda sobre el deducido', () {
        final code = program('Inicio float F(int x, int y)', 'Retornar x / y',
                'float r = F(a, b)')
            .code();
        expect(code, contains('float F(int x, int y) {\nreturn x / y;\n}'));
        expect(code, contains('r = F(a, b);'));
      });

      test('funciones en minúsculas, sin parámetros y en inglés', () {
        final code =
            program('Start double f()', 'Return 2.5', 'float r = f()').code();
        expect(code, contains('double f() {'));
      });

      test('una palabra que no es un tipo no crea una función', () {
        final diagram = _Diagram({
          't0': 'Inicio del F(x)', 'p': 'int x = 1', 't1': 'Fin', //
        }, 't0>p p>t1');
        expect(diagram.code(), isNot(contains('F(')));
      });

      test('avisa si falta el retorno o sobra', () {
        expect(errors(program('Inicio int F(int x)', 'Mostrar x', 'F(a)')),
            contains('debe devolver un valor'));
        expect(errors(program('Inicio void F(int x)', 'Retornar x', 'F(a)')),
            contains('no devuelve nada, pero'));
      });

      test('avisa si la llamada no coincide con la función', () {
        expect(
            errors(program(
                'Inicio int F(int x, int y)', 'Retornar x', 'a = F(b)')),
            contains('recibe 2 datos, pero "a = F(b)" le envía 1 dato'));
        expect(errors(program('Inicio void F(int x)', 'Mostrar x', 'a = F(b)')),
            contains('no se puede usar su resultado'));
      });

      test('cuenta bien los datos de llamadas anidadas y textos', () {
        final code = program('Inicio int F(int x, int y)', 'Retornar x + y',
                'a = F(F(a, b), (a + b) * 2)')
            .code();
        expect(code, contains('a = F(F(a, b), (a + b) * 2);'));
        final text = _Diagram({
          't0': 'Inicio', 'd': 'Mostrar "F(1, 2, 3)"', 't1': 'Fin', //
          'ta': 'Inicio int F(int x)', 'da': 'Retornar x', 'tb': 'Fin F',
        }, 't0>d d>t1 ta>da da>tb');
        expect(text.code(), contains('printf("F(1, 2, 3)\\n");'));
      });

      test('un texto leído dentro de la función se puede devolver', () {
        final code = _Diagram(
            {
              't0': 'Inicio', 'd0': 'Mostrar F()', 't1': 'Fin', //
              'ta': 'Inicio string F()', 'da': 'Leer s', 'db': 'Retornar s',
              'tb': 'Fin F',
            },
            't0>d0 d0>t1 ta>da da>db db>tb',
            metadata: {
              'da': {'inputType': 'string'},
            }).code();
        expect(code, contains('char* F() {\nstatic char s[100];'));
        expect(code, contains('printf("%s\\n", F());'));
      });
    });

    test('"Inicio definir datos" sigue siendo el programa principal', () {
      final code = _Diagram({
        't0': 'Inicio definir datos', 'p': 'int x = 1', 't1': 'Fin', //
      }, 't0>p p>t1')
          .code();
      expect(code, contains('int main() {\nint x;\nx = 1;'));
    });

    test('avisa de dos funciones con el mismo nombre', () {
      final result = _Diagram({
        't0': 'Inicio', 't1': 'Fin', 'ta': 'Inicio F(x)', 'tb': 'Fin F', //
        'tc': 'Inicio F(y)', 'td': 'Fin F',
      }, 't0>t1 ta>tb tc>td')
          .compile();
      expect(result.success, isFalse);
      expect(result.errors.all.map((e) => e.message).join(),
          contains('dos funciones'));
    });
  });

  group('Conceptos de la paleta', () {
    test('switch con un nodo por caso y un ciclo dentro', () {
      final code = _Diagram(
        {
          't0': 'Inicio', 'p0': 'int op = 1', 'q': 'switch(op)', //
          'q1': 'case 1', 'h': 'for(int i = 0; i < 3; i++)',
          'p1': 'printf("%d", i);', 'q2': 'case 2',
          'p2': 'printf("Opcion 2");', 't1': 'Fin',
        },
        't0>p0 p0>q q>q1 q1>h h>p1 p1>h h>t1 q>q2 q2>p2 p2>t1',
        metadata: const {
          'q': {'structureType': 'switch', 'role': 'switch-header'},
          'q1': {'structureType': 'switch', 'role': 'switch-case'},
          'q2': {'structureType': 'switch', 'role': 'switch-case'},
        },
      ).code();
      expect(
          code,
          contains('switch (op) {\ncase 1:\n'
              'for (int i = 0; i < 3; i++) {\nprintf("%d", i);\n}\nbreak;\n'
              'case 2:\nprintf("Opcion 2");\nbreak;\n}'));
    });

    test('while en un nodo de preparación', () {
      final code = _Diagram(
        {
          't0': 'Inicio', 'p0': 'int c = 0;', 'h': 'while(c < 3)', //
          'p1': 'c++;', 't1': 'Fin',
        },
        't0>p0 p0>h h>p1 p1>h:repetir h>t1:salir',
        metadata: const {
          'h': {'structureType': 'loop', 'loopType': 'while'},
        },
      ).code();
      expect(code, contains('while (c < 3) {\nc++;\n}'));
    });

    test('varias variables en una declaración', () {
      final code = _Diagram({
        't0': 'Inicio', 'p1': 'int a, b, c', //
        'p2': 'float x = 0.0, y = 1.5, z', 't1': 'Fin',
      }, 't0>p1 p1>p2 p2>t1')
          .code();
      expect(code, contains('int a, b, c;\nfloat x, y, z;'));
      expect(code, contains('x = 0.0;\ny = 1.5;'));
    });

    test('scanf, printf y llamada a una función', () {
      final code = _Diagram({
        't0': 'Inicio', 'p': 'int x', 'd0': 'scanf("%d", &x)', //
        'd1': r'printf("Resultado: %d\n", x)', 's': 'miFuncion()', 't1': 'Fin',
      }, 't0>p p>d0 d0>d1 d1>s s>t1')
          .code();
      expect(
          code,
          contains('scanf("%d", &x);\n'
              r'printf("Resultado: %d\n", x);'
              '\nmiFuncion();'));
    });

    test('un puntero a una variable', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'int x = 1', 'p1': 'int *ptr = &x', //
        'p2': '*ptr = 5', 't1': 'Fin',
      }, 't0>p0 p0>p1 p1>p2 p2>t1')
          .code();
      expect(code, contains('int *ptr;\nx = 1;\nptr = &x;\n*ptr = 5;'));
    });
  });

  group('Punteros', () {
    test('el de la paleta empieza en NULL', () {
      final code = _sequence([
        'p:int *ptr = NULL', 'p:int x = 1', 'p:ptr = &x', //
        'd:Mostrar *ptr', 'p:float *f = NULL',
      ]);
      expect(
          code.code(), contains('int *ptr;\nfloat *f;\nptr = NULL;\nx = 1;'));
      expect(code.code(), contains(r'printf("%d\n", *ptr);'));
      expect(code.compile().errors.all.where((e) => '$e'.contains('NULL')),
          isEmpty);
    });

    test('se puede comparar con NULL', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'int *ptr = NULL', 'q': 'ptr == NULL', //
        'd': 'Mostrar "vacío"', 't1': 'Fin',
      }, 't0>p0 p0>q q>d:Sí q>t1:No d>t1')
          .code();
      expect(code, contains('if (ptr == NULL) {'));
    });
  });

  group('Estructuras', () {
    const point = 'p:struct Punto { int x; int y; }';
    const declared = 'struct Punto {\nint x;\nint y;\n};\n';

    test('la de la paleta se declara fuera de main', () {
      expect(_sequence([point]).code(), startsWith('${declared}int main() {'));
    });

    test('se declara igual en un nodo de preparación o en varios renglones',
        () {
      for (final text in [
        'h:struct Punto { int x; int y; }',
        'p:struct Punto {\n  int x;\n  int y;\n};',
        'p:Struct Punto { int x, y; }',
      ]) {
        final code = _sequence([text, 'p:struct Punto a', 'p:a.x = 1']).code();
        expect(code, startsWith(declared), reason: text);
        expect(code, contains('{\nstruct Punto a;\na.x = 1;'), reason: text);
      }
    });

    test('campos, copias y valores iniciales', () {
      final code = _sequence([
        point, 'p:struct Punto a = {1, 2}, b', 'p:a.y = a.x + 2', //
        'p:b = a', 'p:b = {3, 4}', 'd:Mostrar "x:", b.x',
      ]).code();
      expect(
          code,
          contains('struct Punto a;\nstruct Punto b;\n'
              'a = (struct Punto){1, 2};\na.y = a.x + 2;\nb = a;\n'
              'b = (struct Punto){3, 4};\n'
              r'printf("x: %d\n", b.x);'));
    });

    test('cada campo se lee y se muestra según su tipo', () {
      final code = _sequence([
        'p:struct Alumno { cadena nombre; float prom; char letra; }', //
        'p:struct Alumno a', 'd:Leer a.nombre, a.prom, a.letra',
        'd:Mostrar a.nombre, a.prom * 2, a.letra', 'p:a.nombre = "Ana"',
      ]).code();
      expect(code, contains('char nombre[100];'));
      expect(code, contains('printf("Ingrese a.nombre: ");'));
      expect(code, contains('scanf("%s", a.nombre);'));
      expect(code, contains('scanf("%f", &a.prom);'));
      expect(code, contains('scanf(" %c", &a.letra);'));
      expect(code,
          contains(r'printf("%s %f %c\n", a.nombre, a.prom * 2, a.letra);'));
      expect(code, contains('strcpy(a.nombre, "Ana");'));
    });

    test('el tipo de un campo no se confunde con el de una variable', () {
      final code = _sequence([
        point, 'p:struct Punto a', 'p:float x = 1.5', 'p:a.x = 2', //
        'd:Mostrar x, a.x, a.x + 1, x + a.x, "a.b -> c"',
      ]).code();
      expect(
          code,
          contains(r'printf("%f %d %d %f a.b -> c\n", '
              'x, a.x, a.x + 1, x + a.x);'));
    });

    test('arreglos de estructuras y arreglos dentro de ellas', () {
      final code = _sequence([
        'p:struct Alumno { int notas[3]; int n; }', 'p:int i = 0', //
        'p:struct Alumno grupo[2]', 'd:Leer grupo[i].notas[0]',
        'p:grupo[1] = grupo[0]', 'p:grupo[1].n++', 'd:Mostrar grupo[i + 1].n',
      ]).code();
      expect(code, contains('struct Alumno grupo[2];'));
      expect(code, contains('printf("Ingrese grupo[%d].notas[0]: ", i);'));
      expect(code, contains('scanf("%d", &grupo[i].notas[0]);'));
      expect(code, contains('grupo[1] = grupo[0];\ngrupo[1].n++;'));
    });

    test('anidadas, aunque se declaren en desorden', () {
      final code = _sequence([
        'p:struct Circulo { struct Punto centro; float radio; }', point, //
        'p:struct Circulo c = {{1, 2}, 3.5}', 'd:Mostrar c.centro.x, c.radio',
      ]).code();
      expect(code, startsWith('${declared}struct Circulo {'));
      expect(code, contains(r'printf("%d %f\n", c.centro.x, c.radio);'));
    });

    test('punteros a estructuras', () {
      final code = _sequence([
        'p:struct Nodo { float v; struct Nodo *sig; }', //
        'p:struct Nodo a, b, *p = &a', 'p:p->sig = &b', 'p:b.sig = NULL',
        'p:(*p).v = 1.5', 'd:Leer p->v', 'd:Mostrar a.sig->v, (*p).v',
      ]).code();
      expect(code, contains('struct Nodo *p;'));
      expect(code, contains('scanf("%f", &p->v);'));
      expect(code, contains(r'printf("%f %f\n", a.sig->v, (*p).v);'));
    });

    test('en decisiones y ciclos', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'struct Punto { int x; int y; } a = {0, 3}', //
        'q': 'a.x < a.y y a.x != 9', 'p1': 'a.x++', 't1': 'Fin',
      }, 't0>p0 p0>q q>p1:Sí p1>q q>t1:No')
          .code();
      expect(code, contains('while (a.x < a.y && a.x != 9) {\na.x++;\n}'));
    });

    test('se envían a una función y se devuelven', () {
      final code = _Diagram({
        't0': 'Inicio', 'p0': 'struct Punto { int x; int y; }', //
        'p1': 'struct Punto a, b = {1, 2}', 'p2': 'a = Mueve(b, &b)',
        'd0': 'Mostrar a.x', 't1': 'Fin',
        't2': 'Inicio Mueve(struct Punto p, struct Punto *q)',
        'p3': 'p.x = p.x + q->y', 'd1': 'Retornar p', 't3': 'Fin Mueve',
      }, 't0>p0 p0>p1 p1>p2 p2>d0 d0>t1 t2>p3 p3>d1 d1>t3')
          .code();
      expect(
          code,
          startsWith('${declared}struct Punto '
              'Mueve(struct Punto p, struct Punto *q) {\n'
              'p.x = p.x + q->y;\nreturn p;\n}'));
      expect(code, contains('a = Mueve(b, &b);'));
    });

    for (final MapEntry(key: steps, value: message) in {
      ['p:struct Linea a']: 'No existe la estructura "Linea"',
      [point, 'p:struct Punto a', 'p:a.z = 1']: 'Sus campos son: x, y.',
      ['p:int a = 1', 'p:a.x = 1']: '"a" no es una estructura',
      [point, 'p:b.x = 1']: 'Variable no declarada: b',
      [point, 'd:Leer b.x']: 'Variable no declarada: b',
      [point, 'p:struct Punto a', 'p:a = 5']: 'por ejemplo a.x.',
      [point, 'p:struct Punto a', 'p:int n = a']: 'por ejemplo a.x.',
      [point, 'p:struct Punto a', 'p:int n = 2 * (a + 1)']: 'por ejemplo a.x.',
      [point, 'p:struct Punto a', 'd:Mostrar "a", a']: 'por ejemplo a.x.',
      [point, 'p:struct Punto a', 'd:Leer a']: 'por ejemplo a.x.',
      [point, 'p:struct Punto a', 'p:a->x = 1']: 'usa a.x.',
      [point, 'p:struct Punto a, *p = &a', 'p:p.x = 1']: 'usa p->x.',
      [point, 'p:struct Punto v[2]', 'p:v.x = 1']: 'usa v[posición].',
      [point, 'p:struct Punto a', 'p:a[0] = 1']: 'struct Punto a[5]',
      [point, 'p:struct Punto a', 'p:a.x[0] = 1']: '"a.x" no es un arreglo',
      ['p:struct A { int n[3]; } a', 'p:int s = a.n + 1']: 'usa a.n[posición].',
      [point, 'p:struct Punto { float x; }']:
          'Hay dos estructuras llamadas "Punto"',
      ['p:struct A { int x; struct A otra; }']:
          'no puede contenerse a sí misma',
      ['p:struct { int x; } a']: 'La estructura necesita un nombre',
      ['p:struct A { int x, int y }']: 'No se reconoce el campo "int x, int y"',
      ['p:struct A { }']: 'La estructura "A" no tiene campos',
      ['p:struct A { int x; } struct A b']: 'Falta ";" después',
      [point, 'p:struct Otro { int z; } b', 'p:struct Punto a', 'p:a = b']:
          'son estructuras distintas',
    }.entries) {
      test('avisa en ${steps.last.substring(2)}', () {
        final errors = _sequence(steps)
            .compile()
            .errors
            .all
            .where((e) => e.severity.name == 'error')
            .map((e) => e.message);
        expect(errors, [contains(message)]);
      });
    }
  });

  test('un flujo que no se puede expresar en C da error, no código erróneo',
      () {
    // Desde el ciclo interior se salta a la cabecera del exterior.
    final result = _Diagram(
            {
          't0': 'Inicio', 'p0': 'int i = 0, j = 0', 'q1': 'i < 3', //
          'p1': 'i++', 'q2': 'j < 3', 'p2': 'j++', 'q3': 'j == 2',
          'd': 'Mostrar j', 't1': 'Fin',
        },
            't0>p0 p0>q1 q1>p1:Sí q1>t1:No p1>q2 q2>p2:Sí q2>d:No p2>q3 '
            'q3>q1:Sí q3>q2:No d>q1')
        .compile();
    expect(result.success, isFalse);
    expect(result.errors.all.map((e) => e.message).join(),
        contains('cruza varios ciclos'));
  });

  test('todas las plantillas generan código', () async {
    final templates = await TemplateDefinitions.getAllTemplates();
    expect(templates.length, 25);
    for (final template in templates) {
      final result = template.nodes.compile(template.connections);
      expect(result.success, isTrue, reason: template.name);
      final code = result.generatedCode!;
      expect('{'.allMatches(code).length, '}'.allMatches(code).length,
          reason: template.name);
    }
  });
}
