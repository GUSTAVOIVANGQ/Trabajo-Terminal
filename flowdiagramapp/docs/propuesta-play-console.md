# Propuesta para Play Console (28 dic 2026)

Nada de esto está guardado en la consola. Requiere tu autorización.

## 1. Descripción completa (es-419)

La descripción corta se queda igual: «Diseña diagramas de flujo ISO 5807 y genera código C automáticamente.»

```text
FlowCode es una herramienta técnica de apoyo para Android: dibuja un
diagrama de flujo, valídalo y genera su código en C.

El diseño, la validación y la generación de código funcionan sin internet.

✦ EDITOR VISUAL
- Símbolos ISO 5807: inicio, fin, proceso, decisión, entrada/salida,
  bucles, conectores y comentarios
- Conexiones que rodean los nodos, con extremos que puedes mover
- Zoom, desplazamiento y botón para ordenar el diagrama
- Deshacer, rehacer y guardado automático

✦ VALIDACIÓN
- Revisión de la estructura del diagrama según ISO 5807
- Análisis de las expresiones en C: variables sin declarar o sin valor,
  tipos y uso de arreglos
- Errores explicados antes de generar el código

✦ GENERACIÓN DE CÓDIGO C
- Variables, arreglos y matrices, estructuras, punteros NULL y funciones
- Condicionales y ciclos
- Código indentado y comentado, listo para compilar

✦ EJECUTAR
- La pestaña «Ejecutar» envía el código a OnlineGDB, un sitio ajeno que
  requiere internet y puede mostrar anuncios

✦ PROYECTOS
- Guardado en el teléfono
- Exportación del diagrama como imagen y del código como archivo .c
- Cuenta opcional para sincronizar tus diagramas; como invitado puedes
  usar el editor y el compilador sin registro
- En español e inglés

Sin compras ni suscripciones.

FlowCode está dirigida a personas que trabajan con algoritmos en lenguaje C.
Desarrollada como Trabajo Terminal en la Escuela Superior de Cómputo
(ESCOM-IPN), Ciudad de México.
```

Cambios frente a la actual: quita «selección múltiple» (no existe), el número
«14 validaciones (E-SYN)» (no lo pude verificar en el código) y «en tiempo real»;
aclara que ejecutar requiere internet.

## 2. Declaraciones en «App content»

| Declaración | Hoy | Propuesta | Cuándo |
|---|---|---|---|
| Política de privacidad | flycricket | `.../Trabajo-Terminal/privacidad.html` | Al publicar GitHub Pages |
| URL para eliminar cuenta y datos | flycricket | `.../Trabajo-Terminal/eliminar-cuenta.html` | Al publicar GitHub Pages |
| Anuncios | No | **Sí** | Antes o junto con la siguiente versión, que ya no los oculta |
| ID de publicidad | Sí | **No** | Al subir la versión sin el permiso `AD_ID` |

## 3. Seguridad de los datos

| Punto | Hoy | Propuesta |
|---|---|---|
| Diagramas sincronizados | No declarado | Añadir «Otro contenido generado por el usuario», opcional, funcionamiento |
| Nombre y correo | Obligatorios; incluye análisis y personalización | Opcionales (hay modo invitado); funcionamiento y gestión de la cuenta |
| Interacciones e identificadores | Sin marcar como opcionales | Opcionales (la telemetría empieza apagada); análisis |
| Datos compartidos | Ninguno | Se puede mantener: el envío a OnlineGDB lo inicia la persona. Lo que OnlineGDB recoge con sus anuncios es zona gris |

## 4. Decisión pendiente: edad del público

Declaraste 13-15, 16-17 y 18+. Con anuncios, y habiendo menores, la política de
Familias pide anuncios aptos y de redes certificadas, y no controlas los de
OnlineGDB. Declarar solo 18+ evita ese requisito.
