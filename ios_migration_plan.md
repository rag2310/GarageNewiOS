# Plan de Migración a iOS: Proyecto GarageNew (Swift, SwiftUI, MVVM + Clean Architecture)

Este documento es un prompt/guía maestro diseñado para que Gemini pueda construir la versión nativa de iOS de la aplicación "GarageNew" (Inspección de Vehículos) desde cero.

El objetivo es replicar la funcionalidad actual de Android (dibujo en Canvas, anotaciones de texto, zoom/pan restringido, base de datos local y listado) usando las mejores prácticas y el ecosistema moderno de Apple, manteniendo una arquitectura limpia y principios **SOLID**.

---

## 🛠️ Stack Tecnológico Propuesto para iOS
- **Interfaz de Usuario:** `SwiftUI` (Equivalente a Jetpack Compose).
- **Lenguaje:** `Swift 5.9+`.
- **Arquitectura:** `Clean Architecture + MVVM`.
- **Persistencia Local:** `SwiftData` (Equivalente a Room, moderno y nativo para SwiftUI) o `CoreData` como alternativa.
- **Inyección de Dependencias (DI):** `Factory` de hmlongco (ligero y seguro en tiempo de compilación) o `Swinject` (Equivalente a Hilt). Recomendado: **Factory**.
- **Gestión de Estados y Asincronía:** `Combine` (Equivalente a Coroutines/Flow) o la nueva concurrencia de Swift (`async/await`). Se recomienda `async/await` + `@Observable` (iOS 17+).
- **Serialización:** `Codable` nativo de Swift (Equivalente a Kotlinx Serialization).

---

## 🚀 Hitos de Desarrollo (Paso a Paso)

A continuación se detalla el roadmap para la construcción de la app en Xcode. Cuando se inicie el desarrollo en iOS, se debe seguir estrictamente este orden, validando cada hito antes de pasar al siguiente.

### Hito 1: Setup del Proyecto Xcode y Capa de Dominio (Clean Architecture)
*   **Objetivo:** Crear el proyecto base en Xcode y definir los modelos puros y protocolos que no dependan de ningún framework de UI o de persistencia.
*   **Acciones:**
    1. Crear un nuevo proyecto iOS en Xcode usando SwiftUI.
    2. Configurar la estructura de carpetas: `Domain/`, `Data/`, `Presentation/`, `DI/`.
    3. **Modelos de Dominio (`Domain/Model/`):** Crear los struct de Swift equivalentes:
        - `Point` (x: CGFloat, y: CGFloat).
        - `Stroke` (points: [Point], color: Int, strokeWidth: CGFloat).
        - `Annotation` (text: String, x: CGFloat, y: CGFloat).
        - `Inspection` (id: UUID/Int, date: Date, strokes: [Stroke], annotations: [Annotation], totalNotes: Int).
        - Todos deben conformar al protocolo `Codable` y `Equatable`.
    4. **Repositorio y Casos de Uso (`Domain/Repository/`, `Domain/UseCase/`):**
        - Definir el `InspectionRepositoryProtocol` (equivalente a la interfaz de Kotlin).
        - Implementar los Use Cases: `SaveInspectionUseCase`, `GetInspectionsUseCase`, `GetInspectionDetailsUseCase`. Deben inyectar el protocolo del repositorio.

### Hito 2: Capa de Datos (SwiftData) e Inyección de Dependencias
*   **Objetivo:** Implementar el almacenamiento local de las inspecciones y configurar el contenedor de dependencias.
*   **Acciones:**
    1. **Entidades de SwiftData (`Data/Local/Entity/`):** Crear el modelo `@Model class InspectionEntity`.
        - SwiftData no maneja bien arrays complejos nativamente, por lo que usaremos `Codable` para convertir `[Stroke]` y `[Annotation]` a `Data` o `String` JSON antes de guardarlos en SwiftData, igual que se hizo en Room con Gson/Kotlinx.
    2. **Implementación del Repositorio (`Data/Repository/`):** Crear `InspectionRepositoryImpl` que conforme al protocolo definido en el dominio. Usará el `ModelContext` de SwiftData para guardar y recuperar entidades, aplicando un Mapper para devolver modelos de dominio (`Inspection`).
    3. **Inyección de Dependencias (`DI/`):** Configurar la librería elegida (ej. `Factory`). Registrar las dependencias:
        - El contenedor de SwiftData.
        - `InspectionRepositoryProtocol` -> `InspectionRepositoryImpl`.
        - Los UseCases.

### Hito 3: Capa de Presentación (ViewModels) - Lógica de Estado
*   **Objetivo:** Crear los ViewModels usando `@Observable` (iOS 17+) o `ObservableObject` para manejar el estado de la UI y la interacción con los Use Cases.
*   **Acciones:**
    1. **Estado:** Crear estructuras para el estado de la inspección: `VehicleInspectionState` (herramienta seleccionada, trazos, anotaciones, trazo actual, offset temporal). Herramientas: `Pencil`, `Text`, `Move`.
    2. **VehicleInspectionViewModel:** 
        - Inyectar `SaveInspectionUseCase`.
        - Implementar funciones para manejar eventos: `selectTool`, `startDrawing`, `draw`, `finishDrawing`, `addAnnotation`, `undo`, `clearAll`, `save`.
    3. **InspectionListViewModel:** Inyectar `GetInspectionsUseCase` y exponer un array de `Inspection` para la lista.

### Hito 4: Motor de Dibujo y Gestos (SwiftUI Canvas)
*   **Objetivo:** Replicar la pantalla interactiva principal, controlando estrictamente los conflictos entre gestos (Zoom/Pan vs Dibujo).
*   **Acciones (`Presentation/Inspection/VehicleInspectionScreen.swift`):**
    1. **Lienzo (Canvas):** Usar la vista `Canvas` de SwiftUI para dibujar los `Stroke` (iterando sobre los puntos y usando `Path`).
    2. **Zoom y Pan:** Envolver la imagen base y el Canvas en vistas que apliquen `scaleEffect` y `offset`. Usar `@GestureState` o variables de estado con `MagnificationGesture` y `DragGesture`.
    3. **Control de Gestos Exclusivo:** 
        - Igual que en Android, si la herramienta es `Move`, habilitar `MagnificationGesture` y `DragGesture` para toda la vista.
        - Si es `Pencil` o `Text`, deshabilitar zoom/pan y habilitar un `DragGesture` (dibujo) o `TapGesture` (nota) sobre el Canvas. En SwiftUI es más fácil usar `simultaneousGesture` o aislar los gestos por condiciones.
    4. **Mapeo de Coordenadas:** Crear la función `screenToCanvas` en Swift. Cuando el usuario dibuja o toca, las coordenadas que da SwiftUI (que son relativas a la pantalla/vista) deben restarle el `offset` y dividirse por el `scale` actual para anclar los dibujos al sistema de coordenadas de la imagen (tamaño real).
    5. **Anotaciones Flotantes:** Usar un `ZStack` para colocar vistas `Text` sobre el Canvas. Su modificador `.offset()` debe calcularse multiplicando sus coordenadas por la escala y sumando el offset general de la imagen.

### Hito 5: UI General, Navegación y Pulido (Material 3 feeling)
*   **Objetivo:** Construir la navegación entre pantallas y replicar los menús modernos.
*   **Acciones:**
    1. **Navegación:** Usar `NavigationStack` (iOS 16+) para ir de la lista (`InspectionListScreen`) a la pantalla de detalle/dibujo.
    2. **Picker de Herramientas:** Reemplazar el "SegmentedButton" de M3 por el equivalente nativo de iOS: `Picker` con estilo `.pickerStyle(.segmented)` colocado en la parte superior.
    3. **Menú de Acciones (Speed Dial FAB):** SwiftUI no tiene un FAB Speed Dial nativo, pero se puede construir fácilmente con un `ZStack` en la esquina inferior derecha (`.bottomTrailing` alignment). Al tocar el botón principal (icono de '+'), se despliegan verticalmente botones secundarios con animación `.spring()` para las acciones: Guardar, Deshacer, Limpiar, Resetear Vista.
    4. **Listado:** Usar `List` en `InspectionListScreen` para mostrar celdas (`VStack` o `HStack`) con la fecha y detalles de cada inspección recuperada de SwiftData.

---

## 🛑 Consideraciones Críticas para el Agente (Gemini) al ejecutar este plan:
1. **SOLID Estricto:** La capa de UI (`SwiftUI`) no debe importar `SwiftData`. Los `ViewModels` no deben conocer `InspectionEntity`. Los `Mappers` son obligatorios.
2. **Matemáticas de Gestos:** En iOS, el origen de coordenadas `(0,0)` es la esquina superior izquierda. Al calcular el `screenToCanvas`, hay que tener especial cuidado con el anclaje (`anchor`) del `scaleEffect`, que por defecto suele ser el centro de la vista. Se recomienda forzar el `.scaleEffect(..., anchor: .center)`.
3. **Imágenes de Fondo:** En lugar de XML VectorDrawables, Xcode usa PDFs vectoriales o SVGs en sus Asset Catalogs. Asegúrate de pedirle al usuario que importe las imágenes base (Sedan, Hatchback, Suburban) a `Assets.xcassets`.
4. **Testabilidad:** Diseña el código pensando en Inyección de Dependencias para que sea fácil escribir `XCTest` para los UseCases y ViewModels.