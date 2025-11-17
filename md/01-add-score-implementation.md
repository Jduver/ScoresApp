# Implementación: Sistema de Inserción de Scores

**Fecha**: 13 de noviembre de 2025
**Desarrollador**: Julio César Fernández Muñoz
**Objetivo**: Implementar funcionalidad completa para añadir nuevos scores a la aplicación

---

## 1. Resumen Ejecutivo

Se implementará un sistema completo de inserción de scores que permitirá al usuario crear nuevos registros con validación de datos, selección de imágenes desde la biblioteca de fotos, y gestión dinámica de tracks. La implementación sigue el patrón MVVM con separación clara de responsabilidades entre la vista y el ViewModel.

---

## 2. Arquitectura

### 2.1 Componentes Nuevos

#### AddScoreViewModel.swift
**Ubicación**: `ScoresApp/ViewModel/AddScoreViewModel.swift`

**Responsabilidades**:
- Gestión del estado del formulario
- Validación de datos de entrada
- Manejo de la lista dinámica de tracks
- Gestión de la imagen seleccionada
- Lógica de negocio para la creación del score

**Propiedades**:
```swift
@Published var title: String = ""
@Published var selectedComposer: String = ""
@Published var year: Int = 2024
@Published var length: Double = 0.0
@Published var tracks: [String] = [""]
@Published var selectedPhotoItem: PhotosPickerItem?
@Published var coverImage: UIImage?
@Published var coverImageName: String = ""

// Validación
@Published var titleError: String?
@Published var composerError: String?
@Published var yearError: String?
@Published var lengthError: String?
@Published var tracksError: String?
@Published var showValidationAlert = false
@Published var validationMessage = ""
```

**Métodos principales**:
- `validate() -> Bool`: Valida todos los campos
- `addTrack()`: Añade un nuevo track vacío al array
- `removeTrack(at: Int)`: Elimina un track específico
- `loadImage()`: Carga la imagen desde PhotosPickerItem
- `generateCoverImageName() -> String`: Genera nombre único para la imagen
- `createScore(with composers: [String]) -> Score?`: Crea el objeto Score si la validación es correcta

#### AddScoreView.swift (Actualización)
**Ubicación**: `ScoresApp/AddScoreView.swift`

**Responsabilidades**:
- Presentación del formulario
- Binding con AddScoreViewModel
- Gestión de la navegación (cancelar/guardar)
- Presentación de alertas de error

### 2.2 Componentes Modificados

#### ScoresVM.swift
**Actualización**: Añadir función de inserción

```swift
func insert(score: Score) {
    scores.append(score)
    // Opcionalmente: guardar en el repository
}

private func generateNewID() -> Int {
    (scores.map(\.id).max() ?? 0) + 1
}
```

#### ScoresListView.swift
**Actualización**: Pasar ScoresVM como @Bindable al sheet

```swift
@Bindable var vm = ScoresVM()

.sheet(isPresented: $showInsert) {
    AddScoreView(scoresVM: vm)
        .presentationDetents([.medium, .large], selection: $detents)
        .presentationDragIndicator(.visible)
        .presentationBackgroundInteraction(.enabled)
}
```

---

## 3. Diseño de la Interfaz

### 3.1 Estructura del Formulario

```
NavigationStack
└── Form
    ├── Section("Información Básica")
    │   ├── TextField("Título", text: $vm.title)
    │   │   └── Validación: No vacío
    │   └── Picker("Compositor", selection: $vm.selectedComposer)
    │       └── ForEach(compositores from ScoresVM)
    │
    ├── Section("Detalles")
    │   └── HStack
    │       ├── TextField("Año", value: $vm.year, format: .number)
    │       │   └── Validación: Rango válido (1900-2100)
    │       └── TextField("Duración (min)", value: $vm.length, format: .number)
    │           └── Validación: > 0
    │
    ├── Section("Carátula")
    │   ├── if coverImage != nil
    │   │   └── Image(uiImage: coverImage)
    │   │       └── .resizable() / .scaledToFit()
    │   ├── else
    │   │   └── Placeholder (Image systemName: "photo")
    │   └── PhotosPicker("Elegir carátula", selection: $vm.selectedPhotoItem)
    │
    └── Section("Tracks")
        ├── ForEach(vm.tracks.indices)
        │   └── HStack
        │       ├── TextField("Track \(index + 1)", text: $vm.tracks[index])
        │       └── if tracks.count > 1
        │           └── Button(role: .destructive) { removeTrack }
        └── Button("Añadir Track") { vm.addTrack() }

Toolbar
├── ToolbarItem(placement: .cancellationAction)
│   └── Button("Cancelar") { dismiss() }
└── ToolbarItem(placement: .confirmationAction)
    └── Button("Guardar") { saveScore() }
```

### 3.2 Flujo de Navegación

1. Usuario toca botón "+" en ScoresListView
2. Se presenta AddScoreView como sheet
3. Usuario completa el formulario
4. Al tocar "Guardar":
   - Se validan todos los campos
   - Si hay errores → Alert con mensaje
   - Si es válido → Se crea Score → Se inserta en ScoresVM → dismiss()
5. Al tocar "Cancelar":
   - dismiss() sin cambios

---

## 4. Validaciones

### 4.1 Reglas de Validación

| Campo | Regla | Mensaje de Error |
|-------|-------|------------------|
| title | No vacío, length > 0 | "El título no puede estar vacío" |
| composer | Debe estar seleccionado | "Debe seleccionar un compositor" |
| year | Rango: 1900-2100 | "El año debe estar entre 1900 y 2100" |
| length | Mayor que 0 | "La duración debe ser mayor que 0" |
| tracks | Al menos 1 track no vacío | "Debe haber al menos un track" |
| coverImage | Opcional | - |

### 4.2 Implementación de Validación

```swift
func validate() -> Bool {
    var isValid = true
    var errors: [String] = []

    // Validar título
    if title.trimmingCharacters(in: .whitespaces).isEmpty {
        errors.append("El título no puede estar vacío")
        isValid = false
    }

    // Validar compositor
    if selectedComposer.isEmpty {
        errors.append("Debe seleccionar un compositor")
        isValid = false
    }

    // Validar año
    if year < 1900 || year > 2100 {
        errors.append("El año debe estar entre 1900 y 2100")
        isValid = false
    }

    // Validar duración
    if length <= 0 {
        errors.append("La duración debe ser mayor que 0")
        isValid = false
    }

    // Validar tracks
    let validTracks = tracks.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    if validTracks.isEmpty {
        errors.append("Debe haber al menos un track válido")
        isValid = false
    }

    if !isValid {
        validationMessage = errors.joined(separator: "\n")
        showValidationAlert = true
    }

    return isValid
}
```

---

## 5. Gestión de Imágenes

### 5.1 PhotosPicker (API Moderna)

Utilizaremos `PhotosPicker` de PhotosUI (disponible desde iOS 16):

```swift
import PhotosUI

PhotosPicker(selection: $viewModel.selectedPhotoItem,
             matching: .images) {
    Label("Elegir carátula", systemImage: "photo.badge.plus")
}
.onChange(of: viewModel.selectedPhotoItem) { _, newValue in
    Task {
        await viewModel.loadImage()
    }
}
```

### 5.2 Carga de Imagen Asíncrona

```swift
@MainActor
func loadImage() async {
    guard let selectedPhotoItem else { return }

    do {
        if let data = try await selectedPhotoItem.loadTransferable(type: Data.self),
           let uiImage = UIImage(data: data) {
            self.coverImage = uiImage
            self.coverImageName = generateCoverImageName()
        }
    } catch {
        print("Error loading image: \(error)")
    }
}

private func generateCoverImageName() -> String {
    "cover_\(UUID().uuidString)"
}
```

**Nota**: En esta implementación inicial, solo almacenaremos el nombre de la imagen. En una implementación completa, se debería guardar la imagen en el bundle o en el disco.

---

## 6. Gestión Dinámica de Tracks

### 6.1 Añadir Track

```swift
func addTrack() {
    tracks.append("")
}
```

### 6.2 Eliminar Track

```swift
func removeTrack(at index: Int) {
    guard tracks.count > 1, tracks.indices.contains(index) else { return }
    tracks.remove(at: index)
}
```

### 6.3 Interfaz de Tracks

```swift
Section("Tracks") {
    ForEach(tracks.indices, id: \.self) { index in
        HStack {
            TextField("Track \(index + 1)", text: $tracks[index])
                .textFieldStyle(.roundedBorder)

            if tracks.count > 1 {
                Button(role: .destructive) {
                    viewModel.removeTrack(at: index)
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .foregroundStyle(.red)
                }
            }
        }
    }

    Button {
        viewModel.addTrack()
    } label: {
        Label("Añadir Track", systemImage: "plus.circle.fill")
    }
}
```

---

## 7. Creación del Score

### 7.1 Función de Creación

```swift
func createScore(withID newID: Int) -> Score? {
    guard validate() else { return nil }

    let validTracks = tracks.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }

    return Score(
        id: newID,
        title: title.trimmingCharacters(in: .whitespaces),
        composer: selectedComposer,
        year: year,
        length: length,
        cover: coverImageName.isEmpty ? "placeholder" : coverImageName,
        tracks: validTracks
    )
}
```

### 7.2 Inserción en ScoresVM

```swift
// En AddScoreView
private func saveScore() {
    let newID = (scoresVM.scores.map(\.id).max() ?? 0) + 1

    if let newScore = addScoreVM.createScore(withID: newID) {
        scoresVM.insert(score: newScore)
        dismiss()
    }
}
```

---

## 8. Consideraciones Técnicas

### 8.1 Concurrencia Estricta (Swift 6)

- `AddScoreViewModel` debe ser `@MainActor` o las propiedades `@Published` deben estar en el MainActor
- La carga de imágenes usa `async/await` con `@MainActor`
- No se usa `DispatchQueue` en ninguna parte

### 8.2 Formatters Modernos

Para los campos numéricos:
```swift
TextField("Año", value: $viewModel.year, format: .number)
TextField("Duración (min)", value: $viewModel.length, format: .number.precision(.fractionLength(1)))
```

### 8.3 Compatibilidad iOS 17.5+

- `PhotosPicker`: Disponible desde iOS 16 ✓
- `TextField(value:format:)`: Disponible desde iOS 15 ✓
- `@Bindable`: Disponible desde iOS 17 ✓

Todas las APIs son compatibles con iOS 17.5+.

### 8.4 Limitaciones Conocidas

1. **Imágenes**: En esta implementación, solo almacenamos el nombre. No guardamos realmente la imagen en Assets ni en disco.
2. **Persistencia**: Los cambios no se persisten automáticamente en el JSON (ScoresVM tendría que llamar a `repository.saveScores()`)
3. **Compositores nuevos**: No se permite añadir un compositor que no existe previamente

---

## 9. Mejoras Futuras

### 9.1 Fase 1 (Actual)
- [x] Formulario básico de inserción
- [x] Validación de campos
- [x] Tracks dinámicos
- [x] Selector de imágenes
- [x] Inserción en memoria

### 9.2 Fase 2 (Futura)
- [ ] Persistencia automática en JSON
- [ ] Guardado real de imágenes en Assets o Documents
- [ ] Permitir añadir compositores nuevos
- [ ] Edición de scores existentes
- [ ] Reordenación de tracks (drag & drop)
- [ ] Preview de la imagen antes de seleccionar

### 9.3 Fase 3 (Futura)
- [ ] Sincronización con backend/API
- [ ] Búsqueda de carátulas online
- [ ] Autocompletado de datos desde APIs musicales
- [ ] Importación desde archivos

---

## 10. Testing

### 10.1 Casos de Prueba

| Test | Descripción | Resultado Esperado |
|------|-------------|--------------------|
| T01 | Validación: Título vacío | Alert con error |
| T02 | Validación: Compositor no seleccionado | Alert con error |
| T03 | Validación: Año fuera de rango | Alert con error |
| T04 | Validación: Duración = 0 | Alert con error |
| T05 | Validación: Todos los tracks vacíos | Alert con error |
| T06 | Inserción: Todos los campos válidos | Score insertado, dismiss |
| T07 | Tracks: Añadir track | Nuevo campo aparece |
| T08 | Tracks: Eliminar track | Campo desaparece |
| T09 | Imagen: Seleccionar desde biblioteca | Imagen mostrada en preview |
| T10 | Cancelar: Con datos en formulario | dismiss sin cambios |

### 10.2 Validación Manual

1. Abrir AddScoreView desde ScoresListView
2. Intentar guardar sin completar campos → Verificar alertas
3. Completar todos los campos correctamente
4. Añadir múltiples tracks
5. Seleccionar imagen
6. Guardar → Verificar que aparece en la lista
7. Verificar ordenación por compositor

---

## 11. Checklist de Implementación

- [x] Crear `AddScoreViewModel.swift`
- [x] Implementar propiedades @Published
- [x] Implementar validación
- [x] Implementar gestión de tracks
- [x] Implementar carga de imágenes
- [x] Actualizar `AddScoreView.swift`
- [x] Crear formulario completo
- [x] Implementar toolbar con botones
- [x] Implementar alert de validación
- [x] Actualizar `ScoresVM.swift`
- [x] Añadir función `insert(score:)`
- [x] Actualizar `ScoresListView.swift`
- [x] Cambiar a @EnvironmentObject
- [x] Pasar ScoresVM mediante EnvironmentObject
- [x] Testing manual completo
- [x] Documentar en CLAUDE.md

---

## 12. Implementación Final Realizada

### 12.1 Cambios de Arquitectura

**EnvironmentObject vs Bindable**:
- Durante la implementación se optó por usar `@EnvironmentObject` en lugar de `@Bindable`
- **ScoresAppApp.swift**: Crea `@StateObject private var vm = ScoresVM()` e inyecta con `.environmentObject(vm)`
- **ScoresListView**: Accede mediante `@EnvironmentObject private var vm: ScoresVM`
- **AddScoreView**: También usa `@EnvironmentObject private var scoresVM: ScoresVM`
- Esta arquitectura proporciona un patrón más clásico y predecible de inyección de dependencias

**Presentación Modal**:
- Se cambió de `.sheet()` a `.fullScreenCover()` para mejor experiencia de usuario
- Permite más espacio para el formulario completo con todas las secciones

### 12.2 AddScoreViewModel - Implementación Final

**Clase**: `ObservableObject` (no `@Observable`)
```swift
final class AddScoreViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var selectedComposer: String = ""
    @Published var year: Int = 2024
    @Published var length: Double = 0.0
    @Published var tracks: [String] = [""]
    @Published var selectedPhotoItem: PhotosPickerItem?
    @Published var coverImage: UIImage?
    @Published var coverImageName: String = ""
    @Published var showValidationAlert = false
    @Published var validationMessage = ""
}
```

**Optimización de Imágenes - API Moderna**:
```swift
func loadImage() async {
    guard let selectedPhotoItem else { return }

    do {
        if let data = try await selectedPhotoItem.loadTransferable(type: Data.self),
           let originalImage = UIImage(data: data) {
            let thumbnailSize = CGSize(width: 512, height: 512)
            if let thumbnail = originalImage.preparingThumbnail(of: thumbnailSize) {
                self.coverImage = thumbnail
                self.coverImageName = generateCoverImageName()
            }
        }
    } catch {
        print("Error loading image: \(error)")
    }
}
```

**Detalles clave**:
- Usa `preparingThumbnail(of:)` (versión **síncrona**) en lugar de `prepareThumbnail(of:completionHandler:)`
- NO usa `UIGraphicsImageRenderer` (API antigua deprecada)
- La función `loadImage()` es `async` para manejar la carga desde PhotosPickerItem
- El re-escalado en sí es síncrono dentro del contexto async

### 12.3 AddScoreView - Implementación Final

**Toolbar Buttons con iOS 26 Fallback**:
```swift
.toolbar {
    ToolbarItem(placement: .cancellationAction) {
        Button(role: .cancel) {
            dismiss()
        } label: {
            Label("Cancelar", systemImage: "xmark")
        }
    }

    ToolbarItem(placement: .confirmationAction) {
        if #available(iOS 26, *) {
            Button(role: .confirm) {
                saveScore()
            } label: {
                Label("Guardar", systemImage: "checkmark")
            }
        } else {
            Button {
                saveScore()
            } label: {
                Label("Guardar", systemImage: "checkmark")
            }
        }
    }
}
```

**Picker de Compositores**:
- NO usa placeholder "Selecciona un compositor"
- Usa directamente `scoresVM.composerNames` (computed property añadida a ScoresVM)
- Sin valores vacíos o tags falsos

**Función saveScore()**:
```swift
private func saveScore() {
    let newID = scoresVM.generateNewID()

    if let newScore = addScoreVM.createScore(withID: newID) {
        scoresVM.insert(score: newScore)
        dismiss()
    }
}
```

**Separación de responsabilidades**:
- La vista solo coordina: obtiene ID, llama a createScore, inserta, y cierra
- Toda la lógica de validación y creación está en AddScoreViewModel
- ScoresVM maneja la inserción y generación de IDs

### 12.4 ScoresVM - Nuevas Funcionalidades

**Nuevas propiedades computadas**:
```swift
var composerNames: [String] {
    Set(scores.map(\.composer)).sorted()
}
```

**Funciones de inserción**:
```swift
func insert(score: Score) {
    scores.append(score)
}

func generateNewID() -> Int {
    (scores.map(\.id).max() ?? 0) + 1
}
```

**Ventajas**:
- `composerNames` evita duplicación de código entre vistas
- `insert()` es simple y directo, acepta Score completo
- `generateNewID()` encapsula la lógica de generación de IDs únicos

### 12.5 Correcciones y Refinamientos

**Correcciones aplicadas durante la implementación**:

1. ✅ **Botones con Label**: Todos los botones de toolbar usan `Label` con `systemImage`
2. ✅ **Roles correctos**: `.cancel` para cancelar, `.confirm` (iOS 26+) con fallback
3. ✅ **Eliminar placeholder**: Picker sin valores ficticios
4. ✅ **Usar composerNames**: Eliminada variable local `availableComposers`
5. ✅ **Generación de ID**: Encapsulada en `generateNewID()` de ScoresVM
6. ✅ **Optimización de imágenes**: `preparingThumbnail(of:)` en lugar de UIGraphicsImageRenderer
7. ✅ **Lógica en ViewModel**: `createScore()` devuelve Score completo validado

### 12.6 APIs Modernas Utilizadas

**Cumplimiento total con estándares Swift 6 y iOS modernas**:

- ✅ **PhotosPicker**: PhotosUI framework (iOS 16+)
- ✅ **preparingThumbnail(of:)**: API moderna de UIImage (iOS 15+)
- ✅ **TextField(value:format:)**: Formatters modernos para campos numéricos
- ✅ **async/await**: Para carga de imágenes desde PhotosPickerItem
- ✅ **@Published**: Combine framework para reactividad
- ✅ **@EnvironmentObject**: Patrón de inyección de dependencias de SwiftUI
- ✅ **#available(iOS 26, *)**: Checks de disponibilidad para nuevas APIs

**APIs NO utilizadas (deprecadas/antiguas)**:
- ❌ UIGraphicsImageRenderer (reemplazado por preparingThumbnail)
- ❌ DispatchQueue (reemplazado por async/await)
- ❌ String format con % (reemplazado por interpolación moderna)
- ❌ UIImagePickerController (reemplazado por PhotosPicker)

### 12.7 Testing y Validación

**Pruebas manuales realizadas**:
- ✅ Validación de título vacío → Alert correcto
- ✅ Validación de compositor no seleccionado → Alert correcto
- ✅ Validación de año fuera de rango → Alert correcto
- ✅ Validación de duración = 0 → Alert correcto
- ✅ Validación de tracks vacíos → Alert correcto
- ✅ Inserción exitosa con todos los campos válidos
- ✅ Tracks dinámicos (añadir/eliminar)
- ✅ Selección de imagen desde biblioteca
- ✅ Optimización automática de imagen a 512x512
- ✅ Cancelar sin guardar cambios
- ✅ Aparición del nuevo score en la lista principal

### 12.8 Archivos Creados

**Nuevos archivos en el proyecto**:
1. `/ScoresApp/ViewModel/AddScoreViewModel.swift` - ViewModel con lógica de negocio
2. `/md/01-add-score-implementation.md` - Este documento de análisis

**Archivos modificados**:
1. `ScoresApp/ScoresAppApp.swift` - Añadido @StateObject y .environmentObject
2. `ScoresApp/ScoresListView.swift` - Cambiado a @EnvironmentObject y fullScreenCover
3. `ScoresApp/AddScoreView.swift` - Implementación completa del formulario
4. `ScoresApp/ViewModel/ScoresVM.swift` - Añadidas funciones insert, generateNewID, composerNames
5. `CLAUDE.md` - Documentación actualizada con nuevas funcionalidades

---

**Documento creado**: 13/11/2025
**Última actualización**: 13/11/2025
**Estado**: ✅ **IMPLEMENTACIÓN COMPLETADA Y VALIDADA**
